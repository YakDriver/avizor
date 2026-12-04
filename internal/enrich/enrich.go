// Package enrich relates an SDK item to a target provider: which service package owns it, whether the provider's
// go.mod already includes the item's module version and which commit brought it in, and what kind of work the change
// suggests. Observations (go.mod contents, git history, code search) are evidence; work kinds are inferences.
package enrich

import (
	"bytes"
	"cmp"
	"context"
	"fmt"
	"os/exec"
	"path/filepath"
	"regexp"
	"slices"
	"strconv"
	"strings"
	"time"

	"github.com/YakDriver/avizor/internal/awssdk"
	"github.com/YakDriver/avizor/internal/gitcmd"
	"github.com/YakDriver/avizor/internal/services"
	"github.com/YakDriver/avizor/internal/smithy"
	"github.com/YakDriver/avizor/internal/whatsnew"
)

// Service statuses.
const (
	// ServiceImplemented means the provider has a service package for the module.
	ServiceImplemented = "implemented"
	// ServiceNotImplemented means the provider lists the service but marks it not implemented.
	ServiceNotImplemented = "not_implemented"
	// ServiceUnknown means the provider doesn't list the module.
	ServiceUnknown = "unknown"
)

// Availability statuses.
const (
	// Available means the provider's go.mod requires the item's module version or later.
	Available = "available"
	// Pending means the provider's go.mod requires an earlier version.
	Pending = "pending"
	// NotADependency means the provider's go.mod doesn't require the module.
	NotADependency = "not_a_dependency"
	// AvailabilityUnknown means there's no checkout or no version to compare.
	AvailabilityUnknown = "unknown"
)

// Work kinds, inferred from the model change.
const (
	WorkNewResource   = "new_resource"
	WorkNewDataSource = "new_data_source"
	// WorkNewEphemeral is an ephemeral resource: an operation that returns a token or credentials, with no read,
	// update, or delete, so the value shouldn't be in state.
	WorkNewEphemeral = "new_ephemeral_resource"
	WorkNewOperation = "new_operation"
	WorkNewArgument  = "new_argument"
	WorkNewAttribute = "new_attribute"
	WorkNewEnumValue = "new_enum_value"
	WorkTypeChange   = "type_change"
	WorkRemoval      = "removal"
	WorkTagging      = "tagging"
)

// Result is an item's enrichment for one target.
type Result struct {
	Target       string        `json:"target"`
	Service      ServiceMatch  `json:"service"`
	Availability *Availability `json:"availability,omitempty"`
	// Work lists inferred kinds of provider work, one per operation group or changed shape member.
	Work []Work `json:"work"`
	// Announcement is the What's New post the item most likely belongs to, by text similarity. It's an inference.
	// AnnouncementsMatched is whether announcements were available to match against.
	Announcement *whatsnew.Match `json:"announcement,omitempty"`
	// NewMembers are member names the change introduces: new members of existing shapes and members of new
	// structures, without names another existing shape already has. Issues naming them are likely about the change.
	NewMembers           []string `json:"new_members,omitempty"`
	AnnouncementsMatched bool     `json:"announcements_matched"`
	// CodeSearched is true when the model loaded and the code search ran without error, so work with no UsedBy is
	// known not to touch the target's code. It's false when either was skipped or failed.
	CodeSearched bool `json:"code_searched"`
	// Limits are the hardcoded value validators in the files that use a new enum value's SDK type.
	Limits   []Limit  `json:"limits,omitempty"`
	Warnings []string `json:"warnings,omitempty"`
}

// ServiceMatch is the provider service package for the item's module. It's evidence from names_data.hcl.
type ServiceMatch struct {
	Status  string `json:"status"`
	Package string `json:"package,omitempty"`
	Label   string `json:"label,omitempty"`
	Basis   string `json:"basis"`
}

// Availability compares the item's module version with the provider's go.mod.
type Availability struct {
	Status          string `json:"status"`
	ModulePath      string `json:"module_path"`
	ItemVersion     string `json:"item_version,omitempty"`
	ProviderVersion string `json:"provider_version,omitempty"`
	// Source is where go.mod was read: "<checkout>@<commit> (<commit time>)".
	Source string `json:"source"`
	// Bump is the first-parent commit that first required the item's version or later, when Status is available.
	Bump *Bump `json:"bump,omitempty"`
}

// Bump is the commit that brought a module version into the provider.
type Bump struct {
	Commit  string    `json:"commit"`
	Time    time.Time `json:"time"`
	Subject string    `json:"subject"`
	// PR is the pull request number from the commit subject ("Merge pull request #N" or "(#N)"), or 0.
	PR      int    `json:"pr,omitempty"`
	Version string `json:"version"`
}

// Work is one inferred kind of provider work.
type Work struct {
	Kind string `json:"kind"`
	// Subject is what the work is about: a resource noun for operation groups, "Shape.Member" for members.
	Subject string `json:"subject"`
	// Operations are the new operations in the group, or the operations whose input or output reaches the shape.
	Operations []string `json:"operations,omitempty"`
	// Returns are, for a new argument whose shape is in both inputs and outputs, the operations whose output reaches it.
	Returns []string `json:"returns,omitempty"`
	Basis   string   `json:"basis"`
	// UsedBy are provider files that call one of Operations, from a code search. It's evidence.
	UsedBy []string `json:"used_by,omitempty"`
	// Member is the likely Terraform name of a new argument of a write operation, and FoundIn the UsedBy files that
	// already use it. A name found for another field matches too, so FoundIn suggests, not proves, the argument exists.
	// For a member of a nested structure, FoundIn counts only uses inside the parent's block (Parent), and files that
	// use the name only elsewhere are in OutsideBlock.
	Member  string   `json:"member,omitempty"`
	FoundIn []string `json:"found_in,omitempty"`
	// Resources are the Terraform resource and data source types registered in the UsedBy files, for a new argument:
	// the types the argument likely belongs to.
	Resources    []string `json:"resources,omitempty"`
	Parent       []string `json:"parent,omitempty"`
	OutsideBlock []string `json:"outside_block,omitempty"`
	// SharedName is set for a new member when another shape already had a member of that name, as when an update
	// request gains a member its create request has. Text naming it is likely about the existing member.
	SharedName bool `json:"shared_name,omitempty"`
	// Spec is what the model says about a new resource or data source.
	Spec *Spec `json:"spec,omitempty"`
	// Field is what the model says about a new argument's or attribute's member: its type and constraints.
	Field *Field `json:"field,omitempty"`
	// Values are a new enum value work's new values.
	Values []string `json:"values,omitempty"`
	// Schema is where a new nested member's parent block is defined in the files that call its operations.
	Schema []SchemaPlace `json:"schema,omitempty"`
	// EnumUses are the provider package's uses of a new enum value's SDK type.
	EnumUses []EnumUse `json:"enum_uses,omitempty"`
	// EnumSearched is set when the package was searched for EnumUses, so none means unused.
	EnumSearched bool `json:"enum_searched,omitempty"`
	// EnumAccepted is, for new enum values the provider validates with the SDK type, whether it accepts them now
	// (EnumAcceptedNow) or only once it requires the item's SDK version (EnumAcceptedAfterBump).
	EnumAccepted string `json:"enum_accepted,omitempty"`
}

// Enricher enriches items for one target.
type Enricher struct {
	Target   string
	Services *services.Map
	// LabelPrefix is the target's service label prefix, e.g. "service/".
	LabelPrefix string
	// Checkout is the provider clone. Without it, availability and code use are unknown.
	Checkout string
	// Ref is the checkout ref whose go.mod and history are read. Empty means HEAD.
	Ref string
	// Models loads the item's model at its head commit, to find which operations reach changed shapes. Nil skips that.
	Models *awssdk.ModelsRepo
	// NoCode skips searching the checkout for operation calls.
	NoCode bool
	// Announcements matches the item to a What's New announcement. Nil skips that.
	Announcements *whatsnew.Matcher
	// Git runs git in the checkout. Share one across a run's enrichers so the checkout's go.mod and history are read
	// once. Nil runs every command.
	Git *gitcmd.Cache

	rgPath string
}

// Enrich relates it to the target.
func (e *Enricher) Enrich(ctx context.Context, it *awssdk.Item) *Result {
	res := &Result{Target: e.Target, Work: []Work{}}
	warnf := func(format string, args ...any) { res.Warnings = append(res.Warnings, fmt.Sprintf(format, args...)) }

	res.Service = e.service(it)
	if e.Checkout != "" {
		av, err := e.availability(ctx, it)
		if err != nil {
			warnf("availability: %v", err)
		} else {
			res.Availability = av
		}
	}

	var usages map[string]*smithy.Usage
	var model *smithy.Model
	modelOK := it.Diff == nil
	switch {
	case it.Diff == nil:
	case e.Models != nil && it.Provenance.ModelPath != "" && it.Provenance.Head.SHA != "":
		m, err := e.model(ctx, it)
		if err != nil {
			warnf("loading model: %v", err)
		} else {
			usages, model, modelOK = m.Usages(), m, true
		}
	default:
		warnf("no model to find which operations changed members reach; run `avizor pull` to clone the models")
	}
	res.Work = work(it.Diff, usages)
	buildSpecs(res.Work, model, it.Diff)
	markNotSettable(res.Work, model)
	memberFields(res.Work, model)
	markSharedNames(res.Work, it.Diff, model)
	res.NewMembers = newMembers(res.Work, it.Diff, model)
	if e.Announcements != nil {
		res.AnnouncementsMatched = true
		res.Announcement = e.Announcements.Match(itemText(it), cmp.Or(it.Service.SDKID, it.Service.Module), it.Release.PublishedAt)
	}

	if !e.NoCode && e.Checkout != "" && res.Service.Status == ServiceImplemented {
		if err := e.usedBy(ctx, res.Service.Package, res.Work); err != nil {
			warnf("code search: %v", err)
		} else {
			res.CodeSearched = modelOK
			e.findMembers(res.Work, model)
			e.schemaPlaces(res.Work, model)
		}
		if err := e.enumUses(ctx, res.Service.Package, it.Service.ModulePath, res.Work); err != nil {
			warnf("enum search: %v", err)
		} else {
			res.Limits = e.schemaFacts(res.Work)
			enumAcceptance(res.Work, res.Availability)
		}
	}
	return res
}

func (e *Enricher) service(it *awssdk.Item) ServiceMatch {
	if e.Services == nil {
		return ServiceMatch{Status: ServiceUnknown, Basis: "no service map (names_data.hcl) for the target"}
	}
	svc := e.Services.ByModule(it.Service.Module)
	if svc == nil {
		return ServiceMatch{Status: ServiceUnknown, Basis: fmt.Sprintf("no service in names_data.hcl uses module %s", it.Service.Module)}
	}
	m := ServiceMatch{Status: ServiceImplemented, Package: svc.Package, Label: e.LabelPrefix + svc.Package,
		Basis: fmt.Sprintf("names_data.hcl service %q uses module %s", svc.Package, it.Service.Module)}
	if svc.NotImplemented {
		m.Status, m.Label = ServiceNotImplemented, ""
		m.Basis += " and is marked not_implemented"
	}
	return m
}

func (e *Enricher) ref() string {
	if e.Ref == "" {
		return "HEAD"
	}
	return e.Ref
}

func (e *Enricher) availability(ctx context.Context, it *awssdk.Item) (*Availability, error) {
	commit, err := e.Git.Output(ctx, e.Checkout, "log", "-1", "--format=%H %cI", e.ref(), "--")
	if err != nil {
		return nil, err
	}
	sha, when, _ := strings.Cut(strings.TrimSpace(commit), " ")
	gomod, err := e.Git.Output(ctx, e.Checkout, "show", sha+":go.mod")
	if err != nil {
		return nil, err
	}
	av := &Availability{
		Status:      AvailabilityUnknown,
		ModulePath:  it.Service.ModulePath,
		ItemVersion: it.Service.ModuleVersion,
		Source:      fmt.Sprintf("%s go.mod at %s (%s)", e.Checkout, sha, when),
	}
	av.ProviderVersion = requiredVersion(gomod, it.Service.ModulePath)
	switch {
	case av.ProviderVersion == "":
		av.Status = NotADependency
		return av, nil
	case av.ItemVersion == "":
		return av, nil
	}
	cmp, ok := compareVersions(av.ProviderVersion, av.ItemVersion)
	if !ok {
		return av, nil
	}
	if cmp < 0 {
		av.Status = Pending
		return av, nil
	}
	av.Status = Available
	bump, err := e.bump(ctx, sha, it)
	if err != nil {
		return nil, err
	}
	av.Bump = bump
	return av, nil
}

var prNumberRE = regexp.MustCompile(`(?:Merge pull request #|\(#)(\d+)`)

// bump finds the first first-parent commit at or after the item's release whose go.mod requires the item's version
// or later.
func (e *Enricher) bump(ctx context.Context, head string, it *awssdk.Item) (*Bump, error) {
	args := []string{"log", "--first-parent", "--reverse", "--format=%H%x09%cI%x09%s", "-G", regexp.QuoteMeta(it.Service.ModulePath) + " v"}
	if !it.Release.PublishedAt.IsZero() {
		args = append(args, "--since="+it.Release.PublishedAt.Add(-24*time.Hour).UTC().Format(time.RFC3339))
	}
	args = append(args, head, "--", "go.mod")
	out, err := e.Git.Output(ctx, e.Checkout, args...)
	if err != nil {
		return nil, err
	}
	for line := range strings.Lines(out) {
		f := strings.SplitN(strings.TrimSpace(line), "\t", 3)
		if len(f) != 3 {
			continue
		}
		gomod, err := e.Git.Output(ctx, e.Checkout, "show", f[0]+":go.mod")
		if err != nil {
			return nil, err
		}
		v := requiredVersion(gomod, it.Service.ModulePath)
		if c, ok := compareVersions(v, it.Service.ModuleVersion); !ok || c < 0 {
			continue
		}
		b := &Bump{Commit: f[0], Subject: f[2], Version: v}
		b.Time, _ = time.Parse(time.RFC3339, f[1])
		if m := prNumberRE.FindStringSubmatch(f[2]); m != nil {
			b.PR, _ = strconv.Atoi(m[1])
		}
		return b, nil
	}
	return nil, nil
}

// requiredVersion returns the version a require directive in go.mod gives path, or "". Lines in exclude, replace, and
// retract directives are ignored.
func requiredVersion(gomod, path string) string {
	block := "" // the directive of the enclosing ( ... ) block
	for line := range strings.Lines(gomod) {
		line, _, _ = strings.Cut(line, "//")
		f := strings.Fields(line)
		switch {
		case len(f) == 0:
			continue
		case block != "":
			if f[0] == ")" {
				block = ""
				continue
			}
		case len(f) == 2 && f[1] == "(":
			block = f[0]
			continue
		default:
			// A single-line directive: "require path version".
			if f[0] != "require" {
				continue
			}
			f = f[1:]
			block = ""
			if len(f) >= 2 && f[0] == path {
				return f[1]
			}
			continue
		}
		if block == "require" && len(f) >= 2 && f[0] == path {
			return f[1]
		}
	}
	return ""
}

// compareVersions compares vMAJOR.MINOR.PATCH versions. Pre-release and build suffixes aren't supported; ok is false
// for them.
func compareVersions(a, b string) (int, bool) {
	pa, ok1 := parseVersion(a)
	pb, ok2 := parseVersion(b)
	if !ok1 || !ok2 {
		return 0, false
	}
	return slices.Compare(pa, pb), true
}

func parseVersion(v string) ([]int, bool) {
	parts := strings.Split(strings.TrimPrefix(v, "v"), ".")
	if len(parts) != 3 || !strings.HasPrefix(v, "v") {
		return nil, false
	}
	out := make([]int, 3)
	for i, p := range parts {
		n, err := strconv.Atoi(p)
		if err != nil {
			return nil, false
		}
		out[i] = n
	}
	return out, true
}

func (e *Enricher) model(ctx context.Context, it *awssdk.Item) (*smithy.Model, error) {
	id, err := e.Models.BlobID(ctx, it.Provenance.Head.SHA, it.Provenance.ModelPath)
	if err != nil {
		return nil, err
	}
	b, err := e.Models.Blob(ctx, id)
	if err != nil {
		return nil, err
	}
	return smithy.Parse(b)
}

// usedBy records, for each work entry, the provider files in the service package that call one of its operations.
func (e *Enricher) usedBy(ctx context.Context, pkg string, ws []Work) error {
	var ops []string
	for _, w := range ws {
		ops = append(ops, w.Operations...)
	}
	slices.Sort(ops)
	ops = slices.Compact(ops)
	if len(ops) == 0 {
		return nil
	}
	if e.rgPath == "" {
		p, err := exec.LookPath("rg")
		if err != nil {
			return fmt.Errorf("ripgrep (rg) not found")
		}
		e.rgPath = p
	}
	dir := filepath.Join(e.Checkout, "internal", "service", pkg)
	// Matches SDK calls such as conn.CreateWidget(ctx, ...) and paginator constructors, in non-test files.
	pattern := `\.(` + strings.Join(ops, "|") + `)\(|New(` + strings.Join(ops, "|") + `)Paginator\(`
	cmd := exec.CommandContext(ctx, e.rgPath, "--no-heading", "--with-filename", "--no-line-number", "--only-matching", "--glob", "*.go", "--glob", "!*_test.go", "-e", pattern, dir)
	var stderr bytes.Buffer
	cmd.Stderr = &stderr
	out, err := cmd.Output()
	if err != nil {
		if ee, ok := err.(*exec.ExitError); ok && ee.ExitCode() == 1 {
			return nil
		}
		return fmt.Errorf("rg: %w: %s", err, strings.TrimSpace(stderr.String()))
	}
	files := map[string][]string{} // op -> files
	for line := range strings.Lines(string(out)) {
		// "<path>:<match>"
		path, match, ok := strings.Cut(strings.TrimSpace(line), ":")
		if !ok {
			continue
		}
		op := strings.TrimSuffix(strings.TrimPrefix(strings.TrimSuffix(match, "("), "."), "Paginator")
		op = strings.TrimPrefix(op, "New")
		if !slices.Contains(ops, op) {
			continue
		}
		rel, err := filepath.Rel(e.Checkout, path)
		if err != nil {
			rel = path
		}
		if !slices.Contains(files[op], rel) {
			files[op] = append(files[op], rel)
		}
	}
	for i := range ws {
		for _, op := range ws[i].Operations {
			for _, f := range files[op] {
				if !slices.Contains(ws[i].UsedBy, f) {
					ws[i].UsedBy = append(ws[i].UsedBy, f)
				}
			}
		}
		slices.Sort(ws[i].UsedBy)
	}
	return nil
}

// itemText is the item's release notes, without the new-module marker.
// AnnouncementQuery is what an item's announcement is matched on: its release notes and its service's name.
func AnnouncementQuery(it *awssdk.Item) (text, service string) {
	return itemText(it), cmp.Or(it.Service.SDKID, it.Service.Module)
}

func itemText(it *awssdk.Item) string {
	var notes []string
	for _, n := range it.Notes {
		if n.Text != awssdk.NewModuleNote {
			notes = append(notes, n.Text)
		}
	}
	return strings.Join(notes, " ")
}
