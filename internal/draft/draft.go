// Package draft renders a new issue for an SDK item from its evidence, enrichment, and reconciliation. The issue body
// holds what the item shows: the release notes, the SDK release, and a scope rendered from the model's spec and the
// provider's facts. Judgment calls the model can't settle are marked in the body with <!-- decide: ... --> and listed
// in Decide. Inferred values (title, Terraform names, labels) and possible related issues are listed separately, with
// their basis, for the reviewer to confirm.
package draft

import (
	"bytes"
	_ "embed"
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"slices"
	"strings"
	"text/template"

	"github.com/YakDriver/avizor/internal/awssdk"
	"github.com/YakDriver/avizor/internal/enrich"
	"github.com/YakDriver/avizor/internal/reconcile"
	"github.com/YakDriver/avizor/internal/whatsnew"
)

//go:embed default.md.tmpl
var defaultTemplate string

// Draft is a new issue to file, and what the reviewer should check.
type Draft struct {
	Item   string   `json:"item"`
	Repo   string   `json:"repo"`
	Title  string   `json:"title"`
	Labels []string `json:"labels"`
	Body   string   `json:"body"`
	// GHArgs are `gh` arguments that create the issue, reading the body from standard input.
	GHArgs []string `json:"gh_args"`
	// Inferred lists every value in the draft that Avizor guessed, with why.
	Inferred []Inferred `json:"inferred"`
	// Relates are related candidates the reviewer may want to link. They aren't in the body: they're weak matches.
	Relates []Relate `json:"relates"`
	// Warnings are reasons not to file the draft as is, such as existing work that may already cover the item.
	Warnings []string `json:"warnings"`
	// Decide lists the judgment calls marked in the body, as "where: choice".
	Decide []string `json:"decide"`
}

// Inferred is one guessed value.
type Inferred struct {
	Field string `json:"field"`
	Value string `json:"value"`
	Basis string `json:"basis"`
}

// Relate is a candidate the reviewer may link with "Relates".
type Relate struct {
	Number int    `json:"number"`
	Kind   string `json:"kind"`
	URL    string `json:"url"`
	Title  string `json:"title"`
	Basis  string `json:"basis"`
}

// Data is what the body template sees.
type Data struct {
	Item *awssdk.Item
	// Notes are the item's release notes, in full, without the "New AWS service client module" marker, and without
	// boilerplate notes the SDK adds to many services at once unless every note is one.
	Notes []string
	// Headline is the matched announcement's headline, or else the first sentence of the first note. Titles use it.
	Headline string
	// Announcement is the matched What's New post, set only when Options.Announcement accepts the match.
	Announcement *whatsnew.Announcement
	// BlogPosts are the blog posts to link, in order.
	BlogPosts []BlogLink
	// Release is the release name, such as "Release 2025-12-02".
	Release    string
	ReleaseURL string
	// Module and Version are the SDK module, without the SDK's path prefix ("service/dsql"), and its version in the
	// release.
	Module  string
	Version string
	// BumpPRURL is the target PR that brought the SDK version in, if it's merged. The default template says only that
	// the provider has the version.
	BumpPRURL string
	Service   enrich.ServiceMatch
	// Work is the work the draft covers: for a partial item, only the uncovered work.
	Work []enrich.Work
	// Resources are the new resources and data sources, rendered from their specs.
	Resources []Resource
	// Changes are new arguments, attributes, and enum values of existing resources, as Markdown list lines, and
	// ChangeNotes the provider facts about them.
	Changes     []string
	ChangeNotes []string
	// Relates are the issues and PRs that cover the rest of a partial item.
	Relates []int
}

// Options configure rendering.
type Options struct {
	// Repo is the target repository, "owner/name".
	Repo string
	// Checkout is the target clone, read for resource annotations. Optional.
	Checkout string
	// Prefix is the Terraform type prefix, such as "aws_".
	Prefix string
	// LabelPrefix is the target's service label prefix, such as "service/".
	LabelPrefix string
	// Template is a body template file. Empty uses the built-in one.
	Template string
	// RelatesLimit caps suggested related candidates.
	RelatesLimit int
	// Announcement puts the matched announcement in the body. The match is an inference, so the reviewer opts in.
	Announcement bool
	// BlogPosts are blog posts to link in the body, in order: those the reviewer chose, then those that match the
	// accepted announcement.
	BlogPosts []BlogPost
	// Partial is set for a partial item: the work passed to New is only the uncovered work, and Covered are the labels
	// of that work, as queue reports them.
	Partial *Partial
}

// BlogPost is a blog post to link, and why. Basis is empty for a post the reviewer chose, and otherwise says why the
// post is linked, as an inference.
type BlogPost struct {
	Post  whatsnew.Post
	Basis string
}

// BlogLink is a blog post link in the body.
type BlogLink struct {
	Title string
	URL   string
}

// blogTitle is a post's title, or "Blog post" for a post that isn't stored, which is titled with its URL.
func blogTitle(p whatsnew.Post) string {
	if p.Title == "" || p.Title == p.URL {
		return "Blog post"
	}
	return p.Title
}

// Partial describes a partial item's draft: the work it covers, and the candidates that cover the rest.
type Partial struct {
	Uncovered []string
	Covering  []reconcile.Candidate
}

// New renders a draft.
func New(it *awssdk.Item, en *enrich.Result, rec *reconcile.Result, opts Options) (*Draft, error) {
	tmplText := defaultTemplate
	if opts.Template != "" {
		b, err := os.ReadFile(opts.Template)
		if err != nil {
			return nil, fmt.Errorf("reading draft template: %w", err)
		}
		tmplText = string(b)
	}
	tmpl, err := template.New("draft").Option("missingkey=error").Parse(tmplText)
	if err != nil {
		return nil, fmt.Errorf("parsing draft template: %w", err)
	}

	d := &Draft{Item: it.ID, Repo: opts.Repo, Inferred: []Inferred{}, Relates: []Relate{}, Warnings: []string{}, Decide: []string{}}
	infer := func(field, value, basis string) { d.Inferred = append(d.Inferred, Inferred{field, value, basis}) }

	if it.Status != "new" {
		d.Warnings = append(d.Warnings, fmt.Sprintf("the item is %s: %s", it.Status, it.SkipReason))
	}

	// The commit URL is the release's citation: reconciliation takes an issue citing it as tracking the whole release.
	// A partial draft cites the tag, since it tracks only part of the release.
	data := Data{Item: it, Release: releaseName(it.Release.Tag), ReleaseURL: cmp(it.Release.CommitURL, it.Release.URL),
		Module: strings.TrimPrefix(it.Service.ModulePath, sdkPath), Version: it.Service.ModuleVersion, Service: en.Service, Work: en.Work}
	if opts.Partial != nil {
		data.ReleaseURL = cmp(it.Release.URL, it.Release.CommitURL)
	}
	data.Notes = notes(it)
	switch m := en.Announcement; {
	case m != nil:
		data.Headline = m.Announcement.Headline
		hint := "; draft with --announcement to put it in the body"
		if opts.Announcement {
			data.Announcement, hint = &m.Announcement, "; in the body"
		}
		infer("announcement", m.Announcement.Headline+" "+m.Announcement.URL, m.Basis+hint)
		infer("headline", data.Headline, "the matched announcement's headline, used in the title")
	case len(data.Notes) > 0:
		data.Headline = firstSentence(data.Notes[0])
		infer("headline", data.Headline, "first sentence of the release notes, used in the title; no announcement matched")
	}
	for _, p := range opts.BlogPosts {
		if slices.ContainsFunc(data.BlogPosts, func(l BlogLink) bool { return l.URL == p.Post.URL }) {
			continue
		}
		data.BlogPosts = append(data.BlogPosts, BlogLink{Title: blogTitle(p.Post), URL: p.Post.URL})
		if p.Basis != "" {
			infer("blog_post", p.Post.Title+" "+p.Post.URL, p.Basis+"; in the body")
		}
	}
	if opts.Announcement && en.Announcement == nil {
		d.Warnings = append(d.Warnings, "--announcement: no announcement matched, so the body has the release notes instead")
	}

	if av := en.Availability; av != nil {
		switch {
		case av.Status == enrich.Available && av.Bump != nil && av.Bump.PR != 0:
			data.BumpPRURL = fmt.Sprintf("https://github.com/%s/pull/%d", opts.Repo, av.Bump.PR)
		case av.Status == enrich.Pending:
			d.Warnings = append(d.Warnings, fmt.Sprintf("%s requires %s %s, before the item's %s; the change isn't available yet", opts.Repo, av.ModulePath, av.ProviderVersion, av.ItemVersion))
		}
	}

	en = listOnlyLeftOut(en, infer)
	decide := d.decider()
	pkg := en.Service.Package
	if en.Service.Status != enrich.ServiceImplemented {
		pkg = it.Service.Module
	}
	data.Resources = resources(en, pkg, opts.Prefix, decide)
	var targets, names []string
	mentions := slices.Concat(data.Notes, []string{data.Headline})
	for _, p := range data.BlogPosts {
		mentions = append(mentions, p.Title)
	}
	var newTypes []string
	for _, r := range data.Resources {
		if r.NoRead {
			newTypes = append(newTypes, r.Name)
		}
	}
	sc := changes(scopeInput{en: en, checkout: opts.Checkout, prefix: opts.Prefix, releaseNotes: data.Notes, mentions: strings.Join(mentions, "\n"),
		newTypes: newTypes}, decide)
	for i, r := range data.Resources {
		data.Resources[i].Notes = append(data.Resources[i].Notes, sc.typeNotes[r.Name]...)
		if r.NoRead && r.Kind == "resource" && len(sc.typeNotes[r.Name]) == 0 {
			// Without a read, the provider can't refresh it or detect changes made outside Terraform.
			data.Resources[i].Notes = append(data.Resources[i].Notes, "No read operation, so changes outside Terraform aren't detected."+
				decide(r.Name, "resource without a read, or none"))
		}
	}
	data.Changes, data.ChangeNotes, targets, names = sc.lines, sc.notes, sc.targets, sc.names

	for _, in := range sc.leftOut {
		if !slices.Contains(d.Inferred, in) {
			d.Inferred = append(d.Inferred, in)
		}
	}
	d.Title, d.Labels = titleAndLabels(it, en, data.Headline, opts, targets, names, sc.values, infer)
	if p := opts.Partial; p != nil {
		for _, c := range p.Covering {
			if c.Number != 0 && !slices.Contains(data.Relates, c.Number) {
				data.Relates = append(data.Relates, c.Number)
			}
		}
		slices.Sort(data.Relates)
		var refs []string
		for _, n := range data.Relates {
			refs = append(refs, fmt.Sprintf("#%d", n))
		}
		w := "partial: the draft covers only " + strings.Join(p.Uncovered, ", ")
		switch len(refs) {
		case 0:
		case 1:
			w += "; " + refs[0] + " covers the rest and is related in the body"
		default:
			w += "; " + strings.Join(refs, ", ") + " cover the rest and are related in the body"
		}
		d.Warnings = append(d.Warnings, w)
	}

	var body bytes.Buffer
	if err := tmpl.Execute(&body, data); err != nil {
		return nil, fmt.Errorf("rendering draft: %w", err)
	}
	d.Body = strings.TrimSpace(collapseBlank(body.String())) + "\n"

	for _, in := range d.Inferred {
		if in.Field == "terraform_name" {
			if p := docsPage(opts.Checkout, opts.Prefix, in.Value); p != "" {
				d.Warnings = append(d.Warnings, fmt.Sprintf("%s already exists: %s", in.Value, p))
			}
		}
	}
	if rec != nil {
		if opts.Partial == nil {
			existingWork(rec, d)
		}
		relates(rec, en, d, opts.RelatesLimit)
	}

	d.GHArgs = []string{"issue", "create", "--repo", opts.Repo, "--title", d.Title}
	for _, l := range d.Labels {
		d.GHArgs = append(d.GHArgs, "--label", l)
	}
	d.GHArgs = append(d.GHArgs, "--body-file", "-")
	return d, nil
}

const NewModuleNote = awssdk.NewModuleNote

// listOnlyLeftOut returns en without new data sources whose operations only list or search, such as
// ListHealthChecksBySource: a list of findings or URLs is rarely a data source the provider adds. Each is reported
// as left out. Unlike the members changes leaves out, this depends only on the API, so it doesn't need the code
// search.
func listOnlyLeftOut(en *enrich.Result, infer func(field, value, basis string)) *enrich.Result {
	listOnly := func(w enrich.Work) bool {
		return w.Kind == enrich.WorkNewDataSource && allVerbs(w.Operations, "List", "Search")
	}
	if !slices.ContainsFunc(en.Work, listOnly) {
		return en
	}
	out := *en
	out.Work = nil
	for _, w := range en.Work {
		if listOnly(w) {
			infer("left_out", w.Subject, "a data source for "+joinAnd(quoted(w.Operations))+", which only list")
			continue
		}
		out.Work = append(out.Work, w)
	}
	return &out
}

// notes are the release notes the body quotes, and the title's headline comes from: without the new-module marker, and
// without boilerplate notes unless every note is one.
func notes(it *awssdk.Item) []string {
	var all, own []string
	for _, n := range it.Notes {
		if n.Text == NewModuleNote {
			continue
		}
		all = append(all, n.Text)
		if !awssdk.Boilerplate(n.Text) {
			own = append(own, n.Text)
		}
	}
	if len(own) == 0 {
		return all
	}
	return own
}

// titleAndLabels infers the title and labels from the work.
// targets are the existing resources that changes are in, and names the changes' Terraform names.
//
// values are set when the only work is new enum values used by names in the one resource targets: the title says the
// resource supports them.
func titleAndLabels(it *awssdk.Item, en *enrich.Result, headline string, opts Options, targets, names, values []string, infer func(field, value, basis string)) (string, []string) {
	labels := []string{"enhancement"}
	addLabel := func(l, basis string) {
		if !slices.Contains(labels, l) {
			labels = append(labels, l)
			infer("label", l, basis)
		}
	}
	if slices.ContainsFunc(it.Notes, func(n awssdk.Note) bool { return n.Text == NewModuleNote }) {
		addLabel("new-service", "the release notes say \""+NewModuleNote+"\"")
	}
	pkg := en.Service.Package
	switch en.Service.Status {
	case enrich.ServiceImplemented:
		addLabel(en.Service.Label, en.Service.Basis)
	default:
		// A service the provider doesn't implement yet; its package would most likely be named after the module.
		pkg = it.Service.Module
		addLabel("new-service", "the target has no implemented service for module "+it.Service.Module)
		addLabel(cmp(opts.LabelPrefix, "service/")+pkg, "the new service's package would most likely be named after its SDK module")
	}

	var newTypes, newDataSources, newEphemeral []string
	for _, w := range en.Work {
		switch w.Kind {
		case enrich.WorkNewResource:
			addLabel("new-resource", w.Basis)
			newTypes = append(newTypes, opts.Prefix+pkg+"_"+enrich.Snake(w.Subject))
		case enrich.WorkNewEphemeral:
			addLabel("new-ephemeral-resource", w.Basis)
			newEphemeral = append(newEphemeral, opts.Prefix+pkg+"_"+enrich.Snake(w.Subject))
		case enrich.WorkNewDataSource:
			// Not labeled: new read operations are usually statuses or sub-resource listings, not data sources.
			newDataSources = append(newDataSources, opts.Prefix+pkg+"_"+enrich.Snake(w.Subject))
		}
	}

	subject := strings.TrimSuffix(headline, ".")
	service := cmp(it.Service.SDKID, en.Service.Package, it.Service.Module)
	switch {
	case len(newEphemeral) == 1 && len(newTypes) == 0:
		title := fmt.Sprintf("New ephemeral resource: `%s`", newEphemeral[0])
		infer("title", title, "one new ephemeral resource: an operation returning a sensitive value, with no read, update, or delete")
		infer("terraform_name", newEphemeral[0], "provider prefix, service package, and the operation's noun in snake case")
		return title, labels
	case len(newEphemeral) > 1 && len(newTypes) == 0 && len(newDataSources) == 0:
		title := "New ephemeral resources: " + addNames(newEphemeral)
		infer("title", title, "new ephemeral resources: operations returning sensitive values, with no read, update, or delete")
		return title, labels
	case len(newTypes) == 1:
		title := fmt.Sprintf("New resource: `%s`", newTypes[0])
		infer("title", title, "one new resource inferred from the new operations")
		infer("terraform_name", newTypes[0], "provider prefix, service package, and the new operations' noun in snake case")
		return title, labels
	case len(newTypes) > 1:
		for _, n := range newTypes {
			infer("terraform_name", n, "provider prefix, service package, and the new operations' noun in snake case")
		}
		if len(newDataSources) == 0 {
			title := "New resources: " + addNames(newTypes)
			infer("title", title, "new resources inferred from the new operations")
			return title, labels
		}
	case len(newDataSources) == 1:
		title := fmt.Sprintf("New data source: `%s`", newDataSources[0])
		infer("title", title, "one new data source inferred from new read-only operations")
		infer("terraform_name", newDataSources[0], "provider prefix, service package, and the new operations' noun in snake case")
		return title, labels
	case len(values) > 0 && len(targets) == 1 && len(names) > 0:
		title := fmt.Sprintf("r/`%s`: Support %s %s", targets[0], addNames(names), valuesTitle(values))
		infer("title", title, "only new enum values, used by "+addNames(names)+" in "+targets[0])
		return title, labels
	case len(newTypes) == 0 && len(newDataSources) == 0 && len(names) > 0 && (len(targets) == 1 || twoResources(targets) && en.Announcement == nil):
		var heads []string
		for _, t := range targets {
			if name, ok := strings.CutSuffix(t, dataSourceMark); ok {
				heads = append(heads, "d/`"+name+"`")
				continue
			}
			heads = append(heads, "r/`"+t+"`")
		}
		title := strings.Join(heads, ", ") + ": Add " + addNames(names)
		infer("title", title, "new members of operations called only by "+strings.Join(targets, " and "))
		return title, labels
	}
	title := subject
	switch {
	case en.Announcement != nil:
		// Announcement headlines name the product, often not by its SDK name ("AWS Cloud WAN" for EC2).
		infer("title", title, "the matched announcement's headline; no single resource is affected")
		return title, labels
	case title == "":
		title = fmt.Sprintf("%s changes in %s", it.Service.SDKID, releaseName(it.Release.Tag))
	case !strings.Contains(strings.ToLower(title), strings.ToLower(service)):
		title = service + ": " + title
	}
	infer("title", title, "release notes; no single resource is affected")
	return title, labels
}

// twoResources reports whether targets are two resources, not data sources. Their title names both, unless an
// announcement's headline says what the launch is.
func twoResources(targets []string) bool {
	return len(targets) == 2 && !slices.ContainsFunc(targets, func(t string) bool { return strings.HasSuffix(t, dataSourceMark) })
}

// valuesTitle is "value `A`", "values `A` and `B`", or "values `A`, `B`, and 2 more".
func valuesTitle(values []string) string {
	if len(slices.Compact(slices.Sorted(slices.Values(values)))) == 1 {
		return "value " + addNames(values)
	}
	return "values " + addNames(values)
}

// addNames is "`a`", "`a` and `b`", or "`a`, `b`, and 2 more", without repeats.
func addNames(names []string) string {
	names = slices.Compact(slices.Clone(names))
	var qs []string
	for _, n := range names {
		if !slices.Contains(qs, "`"+n+"`") {
			qs = append(qs, "`"+n+"`")
		}
	}
	if len(qs) > 3 {
		return strings.Join(qs[:2], ", ") + fmt.Sprintf(", and %d more", len(qs)-2)
	}
	return joinAnd(qs)
}

func cmp(ss ...string) string {
	for _, s := range ss {
		if s != "" {
			return s
		}
	}
	return ""
}

var annotationRE = regexp.MustCompile(`^// @(?:SDK|Framework)(Resource|DataSource)\("([a-z0-9_]+)"`)

// typeName is a Terraform resource or data source type registered in a file.
type typeName struct {
	Name       string
	DataSource bool
}

// resourceNames returns the Terraform resource and data source types registered in files of the checkout, sorted.
// Annotations on consecutive lines register one implementation under several names, as elbv2's aws_alb_listener and
// aws_lb_listener; the last is kept, since the provider lists the current name after the old one.
func resourceNames(checkout string, files []string) []typeName {
	var out []typeName
	if checkout == "" {
		return out
	}
	for _, f := range files {
		b, err := os.ReadFile(filepath.Join(checkout, f))
		if err != nil {
			continue
		}
		prev := -1 // the index of the type the previous annotation line registered
		for line := range strings.Lines(string(b)) {
			m := annotationRE.FindStringSubmatch(strings.TrimRight(line, "\r\n"))
			if m == nil {
				if !strings.HasPrefix(line, "// @") {
					prev = -1
				}
				continue
			}
			t := typeName{Name: m[2], DataSource: m[1] == "DataSource"}
			switch {
			case prev >= 0 && out[prev].DataSource == t.DataSource:
				out[prev] = t
			case !slices.Contains(out, t):
				out = append(out, t)
				prev = len(out) - 1
			}
		}
	}
	slices.SortFunc(out, func(a, b typeName) int { return strings.Compare(a.Name, b.Name) })
	return slices.Compact(out)
}

// docsPage returns the checkout's docs page for a Terraform type, relative to the checkout, or "".
func docsPage(checkout, prefix, name string) string {
	if checkout == "" {
		return ""
	}
	short := strings.TrimPrefix(name, prefix)
	for _, dir := range []string{"r", "d"} {
		rel := filepath.Join("website", "docs", dir, short+".html.markdown")
		if _, err := os.Stat(filepath.Join(checkout, rel)); err == nil {
			return rel
		}
	}
	return ""
}

// existingWork warns about confident candidates: work that may already cover the item.
func existingWork(rec *reconcile.Result, d *Draft) {
	for _, c := range rec.Candidates {
		if c.Category == reconcile.CategoryRelated {
			continue
		}
		ref := c.Path
		if c.Number != 0 {
			ref = fmt.Sprintf("#%d %s", c.Number, c.Title)
		}
		d.Warnings = append(d.Warnings, fmt.Sprintf("%s: %s", strings.ReplaceAll(c.Category, "_", " "), ref))
	}
}

// relates suggests related issues and PRs in the item's service that share title keywords. The SDK bump PR is skipped,
// since every item in its release shares it. Bug reports are skipped: they share words like a service's resource
// names without being about a capability.
func relates(rec *reconcile.Result, en *enrich.Result, d *Draft, limit int) {
	if limit <= 0 {
		limit = 3
	}
	for _, c := range rec.Candidates {
		if len(d.Relates) == limit {
			break
		}
		if c.Category != reconcile.CategoryRelated || c.Number == 0 || isBug(c) || isBump(c) {
			continue
		}
		var label bool
		var kws []string
		for _, m := range c.Signals {
			switch m.Type {
			case "label":
				label = label || m.Value == en.Service.Label
			case "keyword":
				kws = append(kws, m.Value)
			}
		}
		if !label || len(kws) < 2 {
			continue
		}
		d.Relates = append(d.Relates, Relate{Number: c.Number, Kind: c.Kind, URL: c.URL, Title: c.Title,
			Basis: fmt.Sprintf("service label and title keywords %s", strings.Join(kws, ", "))})
	}
}

// isBump reports whether c is the SDK bump PR, which every item in a release shares.
func isBump(c reconcile.Candidate) bool {
	return slices.ContainsFunc(c.Signals, func(m reconcile.Match) bool { return m.Type == reconcile.MatchBump })
}

func isBug(c reconcile.Candidate) bool {
	return slices.Contains(c.Labels, "bug") || strings.HasPrefix(strings.ToLower(c.Title), "[bug]")
}

// sdkPath prefixes the SDK's module paths.
const sdkPath = "github.com/aws/aws-sdk-go-v2/"

// releaseName turns "release-2025-12-02" into "Release 2025-12-02".
func releaseName(tag string) string {
	if rest, ok := strings.CutPrefix(tag, "release-"); ok {
		return "Release " + rest
	}
	return tag
}

var sentenceEndRE = regexp.MustCompile(`[.!?](\s|$)`)

// firstSentence returns text up to the end of its first sentence.
func firstSentence(text string) string {
	text = strings.TrimSpace(text)
	if loc := sentenceEndRE.FindStringIndex(text); loc != nil {
		return strings.TrimSpace(text[:loc[0]+1])
	}
	return text
}

var blankRunRE = regexp.MustCompile(`\n{3,}`)

func collapseBlank(s string) string {
	return blankRunRE.ReplaceAllString(s, "\n\n")
}
