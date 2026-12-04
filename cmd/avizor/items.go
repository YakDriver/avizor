package main

import (
	"cmp"
	"context"
	"encoding/json"
	"flag"
	"fmt"
	"io"
	"net/http"
	"os"
	"strconv"
	"strings"
	"sync"
	"text/tabwriter"
	"time"

	"github.com/YakDriver/avizor/internal/aboutamazon"
	"github.com/YakDriver/avizor/internal/awssdk"
	"github.com/YakDriver/avizor/internal/config"
	"github.com/YakDriver/avizor/internal/enrich"
	"github.com/YakDriver/avizor/internal/gitcmd"
	"github.com/YakDriver/avizor/internal/github"
	"github.com/YakDriver/avizor/internal/items"
	"github.com/YakDriver/avizor/internal/services"
	"github.com/YakDriver/avizor/internal/smithy"
	"github.com/YakDriver/avizor/internal/whatsnew"
)

func openItems(dir string) (*items.Store, error) {
	return items.Open(config.ItemsPath(dir))
}

func cmdPull(ctx context.Context, args []string, stdout, stderr io.Writer) error {
	fs := flag.NewFlagSet("pull", flag.ContinueOnError)
	fs.SetOutput(stderr)
	var c common
	c.register(fs)
	sinceFlag := fs.String("since", "", "pull releases or announcements published since a date, RFC 3339 time, or age (30d); doesn't move the checkpoint")
	noFetch := fs.Bool("no-fetch", false, "don't fetch the models clone first")
	quiet := fs.Bool("quiet", false, "suppress progress messages")
	pos, err := parseInterspersed(fs, args)
	if err != nil {
		return fmt.Errorf("%w: %v", errUsage, err)
	}
	if len(pos) > 1 {
		return fmt.Errorf("%w: pull takes at most one source name", errUsage)
	}
	var since time.Time
	if *sinceFlag != "" {
		if since, err = parseSince(*sinceFlag, time.Now()); err != nil {
			return fmt.Errorf("%w: %v", errUsage, err)
		}
	}

	cfg, dir, err := c.load()
	if err != nil {
		return err
	}
	// With no name, pull every source.
	srcs := make([]*config.Source, 0, len(cfg.Sources))
	if len(pos) == 1 {
		src, err := cfg.Source(pos[0])
		if err != nil {
			return err
		}
		srcs = append(srcs, src)
	} else {
		for i := range cfg.Sources {
			srcs = append(srcs, &cfg.Sources[i])
		}
	}
	st, err := openItems(dir)
	if err != nil {
		return err
	}
	defer st.Close()
	logf := func(format string, args ...any) {
		if !*quiet {
			fmt.Fprintf(stderr, format+"\n", args...)
		}
	}

	var results []any
	for _, src := range srcs {
		var res any
		switch src.Type {
		case config.SourceAWSWhatsNew, config.SourceAWSBlogs, config.SourceAboutAmazon:
			res, err = pullDirectory(ctx, src, st, since, logf)
		default:
			res, err = pullSDK(ctx, src, dir, st, since, *noFetch, logf)
		}
		if err != nil {
			return fmt.Errorf("source %s: %w", src.Name, err)
		}
		results = append(results, res)
		if c.format == "text" {
			switch r := res.(type) {
			case *awssdk.PullResult:
				fmt.Fprintf(stdout, "pulled %s since %s: %d release(s), %d new item(s), %d skipped, in %s\n",
					r.Source, r.Since, r.Releases, r.New, r.Skipped, r.Duration)
				for _, w := range r.Warnings {
					fmt.Fprintf(stdout, "warning: %s\n", w)
				}
			case *whatsNewResult:
				if r.Posts != nil {
					fmt.Fprintf(stdout, "pulled %s since %s: %d post(s), in %s\n", r.Source, r.Since, *r.Posts, r.Duration)
				} else {
					fmt.Fprintf(stdout, "pulled %s since %s: %d announcement(s), in %s\n", r.Source, r.Since, *r.Announcements, r.Duration)
				}
			}
		}
	}
	if c.format == "text" {
		return nil
	}
	if len(results) == 1 {
		return writeJSON(stdout, results[0])
	}
	return writeJSON(stdout, results)
}

func pullSDK(ctx context.Context, src *config.Source, dir string, st *items.Store, since time.Time, noFetch bool, logf func(string, ...any)) (*awssdk.PullResult, error) {
	gh, err := github.NewClient(ctx)
	if err != nil {
		return nil, err
	}
	gh.Log = logf
	p := &awssdk.Puller{
		Source:   src,
		Models:   &awssdk.ModelsRepo{Dir: src.ModelsPath(dir), URL: src.ModelsURL, Branch: src.ModelsBranch},
		Releases: gh,
		Tags:     awssdk.GitTags{},
		Store:    st,
		Version:  version,
		Log:      logf,
	}
	res, err := p.Pull(ctx, awssdk.PullOptions{Since: since, NoFetch: noFetch})
	if err != nil && res != nil && res.Releases > 0 {
		logf("partial pull: %d release(s) stored before the error; progress is saved", res.Releases)
	}
	return res, err
}

// whatsNewResult is an aws-whats-new, aws-blogs, or aboutamazon-news pull's result.
type whatsNewResult struct {
	Source string `json:"source"`
	Since  string `json:"since"`
	// Announcements is set for aws-whats-new, Posts for aws-blogs and aboutamazon-news.
	Announcements *int   `json:"announcements,omitempty"`
	Posts         *int   `json:"posts,omitempty"`
	Duration      string `json:"duration"`
}

// whatsNewOverlap is how far before the checkpoint a pull starts again, for posts published late or back-dated.
const whatsNewOverlap = 7 * 24 * time.Hour

// pullDirectory pulls an aws-whats-new, aws-blogs, or aboutamazon-news source from its checkpoint, or since.
func pullDirectory(ctx context.Context, src *config.Source, st *items.Store, since time.Time, logf func(string, ...any)) (*whatsNewResult, error) {
	start := time.Now()
	key := "checkpoint:" + src.Name
	explicit := !since.IsZero()
	if !explicit {
		v, err := st.Meta(ctx, key)
		if err != nil {
			return nil, err
		}
		if v != "" {
			cp, err := time.Parse(time.RFC3339, v)
			if err != nil {
				return nil, fmt.Errorf("invalid checkpoint %q: %w", v, err)
			}
			since = cp.Add(-whatsNewOverlap)
		} else if since, err = config.ParseSince(src.Start, start); err != nil {
			return nil, err
		}
	}
	hc := &http.Client{Timeout: time.Minute}
	ua := "avizor/" + version
	var n int
	var err error
	switch src.Type {
	case config.SourceAWSBlogs:
		c := &whatsnew.Client{URL: src.URL, HTTP: hc, UserAgent: ua}
		n, err = whatsnew.PullPosts(ctx, c, items.PostStore{Store: st, Source: src.Name}, since, logf)
	case config.SourceAboutAmazon:
		c := &aboutamazon.Client{FeedURL: src.URL, HTTP: hc, UserAgent: ua}
		n, err = aboutamazon.Pull(ctx, c, items.PostStore{Store: st, Source: src.Name}, since, logf)
	default:
		c := &whatsnew.Client{URL: src.URL, HTTP: hc, UserAgent: ua}
		n, err = whatsnew.Pull(ctx, c, items.AnnouncementStore{Store: st, Source: src.Name}, since, logf)
	}
	if err != nil {
		return nil, err
	}
	if !explicit {
		if err := st.SetMeta(ctx, key, start.UTC().Format(time.RFC3339)); err != nil {
			return nil, err
		}
	}
	res := &whatsNewResult{Source: src.Name, Since: since.UTC().Format(time.RFC3339), Duration: time.Since(start).Round(time.Millisecond).String()}
	if src.Type != config.SourceAWSWhatsNew {
		res.Posts = &n
	} else {
		res.Announcements = &n
	}
	return res, nil
}

func cmdItems(_ context.Context, args []string, stdout, stderr io.Writer) error {
	fs := flag.NewFlagSet("items", flag.ContinueOnError)
	fs.SetOutput(stderr)
	var c common
	c.register(fs)
	status := fs.String("status", items.StatusNew, "status to list: new, skipped, or all")
	service := fs.String("service", "", "only this SDK service module (e.g. fsx)")
	source := fs.String("source", "", "only this source")
	sinceFlag := fs.String("since", "", "only releases published since a date, RFC 3339 time, or age (30d)")
	limit := fs.Int("limit", 50, "maximum items (0 for no limit)")
	pos, err := parseInterspersed(fs, args)
	if err != nil {
		return fmt.Errorf("%w: %v", errUsage, err)
	}
	if len(pos) > 0 {
		return fmt.Errorf("%w: items takes no arguments", errUsage)
	}
	f := items.Filter{Source: *source, Service: *service, Limit: *limit}
	switch *status {
	case "all":
	case items.StatusNew, items.StatusSkipped:
		f.Status = *status
	default:
		return fmt.Errorf("%w: --status must be new, skipped, or all", errUsage)
	}
	if *sinceFlag != "" {
		if f.Since, err = parseSince(*sinceFlag, time.Now()); err != nil {
			return fmt.Errorf("%w: %v", errUsage, err)
		}
	}

	_, dir, err := c.load()
	if err != nil {
		return err
	}
	st, err := openItems(dir)
	if err != nil {
		return err
	}
	defer st.Close()

	recs, err := st.List(context.Background(), f)
	if err != nil {
		return err
	}
	list := make([]*awssdk.Item, 0, len(recs))
	for _, r := range recs {
		it, err := decodeItem(r)
		if err != nil {
			return err
		}
		list = append(list, it)
	}
	if c.format != "text" {
		return writeJSON(stdout, list)
	}
	tw := tabwriter.NewWriter(stdout, 0, 0, 2, ' ', 0)
	for _, it := range list {
		fmt.Fprintf(tw, "%s\t%s\t%s\n", it.ID, it.Status, it.Summary())
	}
	if err := tw.Flush(); err != nil {
		return err
	}
	fmt.Fprintf(stdout, "%d item(s)\n", len(list))
	return nil
}

func cmdInspect(ctx context.Context, args []string, stdout, stderr io.Writer) error {
	fs := flag.NewFlagSet("inspect", flag.ContinueOnError)
	fs.SetOutput(stderr)
	var c common
	c.register(fs)
	noEnrich := fs.Bool("no-enrich", false, "show only the item, without relating it to the target")
	noCode := fs.Bool("no-code", false, "don't search the target checkout for operation calls")
	pos, err := parseInterspersed(fs, args)
	if err != nil {
		return fmt.Errorf("%w: %v", errUsage, err)
	}
	if len(pos) != 1 {
		return fmt.Errorf("%w: inspect takes one item ID", errUsage)
	}

	cfg, dir, err := c.load()
	if err != nil {
		return err
	}
	st, err := openItems(dir)
	if err != nil {
		return err
	}
	defer st.Close()

	r, err := st.Get(ctx, pos[0])
	if err != nil {
		return err
	}
	if r == nil {
		return fmt.Errorf("no item %q; list items with `avizor items`", pos[0])
	}
	it, err := decodeItem(*r)
	if err != nil {
		return err
	}
	out := inspected{Item: it}
	if !*noEnrich {
		t, err := cfg.Target(c.target)
		if err != nil {
			return err
		}
		out.Enrichment = newEnricher(cfg, dir, t, loadServices(t, stderr), nil, it, *noCode, stderr).Enrich(ctx, it)
	}
	if c.format != "text" {
		return writeJSON(stdout, out)
	}
	if err := writeItemText(stdout, it); err != nil {
		return err
	}
	if out.Enrichment != nil {
		return writeEnrichmentText(stdout, out.Enrichment)
	}
	return nil
}

// inspected is an item and, optionally, its enrichment for a target.
type inspected struct {
	*awssdk.Item
	Enrichment *enrich.Result `json:"enrichment,omitempty"`
}

// newEnricher builds an enricher for t, reading models from the item's source clone if it exists. git may be nil.
func newEnricher(cfg *config.Config, dir string, t *config.Target, svcs *services.Map, git *gitcmd.Cache, it *awssdk.Item, noCode bool, stderr io.Writer) *enrich.Enricher {
	e := &enrich.Enricher{
		Target:      t.Name,
		Services:    svcs,
		LabelPrefix: t.ServiceLabelPrefix,
		Checkout:    t.Checkout,
		Ref:         t.Ref,
		NoCode:      noCode,
		Git:         git,
	}
	if src, err := cfg.Source(it.Source); err == nil {
		if p := src.ModelsPath(dir); dirExists(p) {
			e.Models = &awssdk.ModelsRepo{Dir: p, URL: src.ModelsURL, Branch: src.ModelsBranch}
		}
	}
	e.Announcements = announcements(dir, stderr)
	return e
}

var (
	matchersMu sync.Mutex
	matchers   = map[string]*whatsnew.Matcher{}
)

// announcements returns a matcher over the announcements stored in the state directory, built once per process, or
// nil if there are none.
func announcements(dir string, stderr io.Writer) *whatsnew.Matcher {
	matchersMu.Lock()
	defer matchersMu.Unlock()
	if m, ok := matchers[dir]; ok {
		return m
	}
	var m *whatsnew.Matcher
	st, err := openItems(dir)
	if err == nil {
		var as []whatsnew.Announcement
		if as, err = st.Announcements(context.Background()); err == nil && len(as) > 0 {
			m = whatsnew.NewMatcher(as)
		}
		st.Close()
	}
	if err != nil {
		fmt.Fprintf(stderr, "avizor: warning: announcements unavailable: %v\n", err)
	}
	matchers[dir] = m
	return m
}

var (
	postsMu      sync.Mutex
	postMatchers = map[string]*whatsnew.Matcher{}
)

// blogPosts returns a matcher over the blog posts stored in the state directory, built once per process, or nil if
// there are none.
func blogPosts(dir string, stderr io.Writer) *whatsnew.Matcher {
	postsMu.Lock()
	defer postsMu.Unlock()
	if m, ok := postMatchers[dir]; ok {
		return m
	}
	var m *whatsnew.Matcher
	st, err := openItems(dir)
	if err == nil {
		var ps []whatsnew.Post
		if ps, err = st.Posts(context.Background()); err == nil && len(ps) > 0 {
			m = whatsnew.NewMatcher(whatsnew.PostsAsAnnouncements(ps))
		}
		st.Close()
	}
	if err != nil {
		fmt.Fprintf(stderr, "avizor: warning: blog posts unavailable: %v\n", err)
	}
	postMatchers[dir] = m
	return m
}

func dirExists(p string) bool {
	fi, err := os.Stat(p)
	return err == nil && fi.IsDir()
}

func writeEnrichmentText(w io.Writer, e *enrich.Result) error {
	fmt.Fprintf(w, "\ntarget %s\n", e.Target)
	tw := tabwriter.NewWriter(w, 0, 0, 2, ' ', 0)
	p := func(format string, args ...any) { fmt.Fprintf(tw, "  "+format+"\n", args...) }
	svc := e.Service.Status
	if e.Service.Package != "" {
		svc = fmt.Sprintf("%s %s", e.Service.Package, e.Service.Status)
	}
	p("service:\t%s (%s)", svc, e.Service.Basis)
	if a := e.Availability; a != nil {
		p("availability:\t%s: item %s, provider %s", a.Status, cmp.Or(a.ItemVersion, "?"), cmp.Or(a.ProviderVersion, "none"))
		p("go.mod:\t%s", a.Source)
		if b := a.Bump; b != nil {
			pr := ""
			if b.PR != 0 {
				pr = fmt.Sprintf("#%d ", b.PR)
			}
			p("bumped by:\t%s%s %s (%s, %s)", pr, short(b.Commit), b.Subject, b.Version, b.Time.Format(time.DateOnly))
		}
	}
	switch m := e.Announcement; {
	case m != nil:
		p("announcement:\t%s (inferred: %s)", m.Announcement.Headline, m.Basis)
		p("\t%s", m.Announcement.URL)
		for _, a := range m.Also {
			p("also announced:\t%s (inferred: %s)", a.Announcement.Headline, a.Basis)
			p("\t%s", a.Announcement.URL)
		}
	case e.AnnouncementsMatched:
		p("announcement:\tnone clearly matches")
	}
	if err := tw.Flush(); err != nil {
		return err
	}
	if len(e.Work) > 0 {
		fmt.Fprintf(w, "\n  work (inferred)\n")
		writeWorkText(w, e.Work, e.Limits)
	}
	for _, warn := range e.Warnings {
		fmt.Fprintf(w, "  warning: %s\n", warn)
	}
	return nil
}

func decodeItem(r items.Record) (*awssdk.Item, error) {
	var it awssdk.Item
	if err := json.Unmarshal(r.Data, &it); err != nil {
		return nil, fmt.Errorf("decoding item %s: %w", r.ID, err)
	}
	return &it, nil
}

func writeItemText(w io.Writer, it *awssdk.Item) error {
	tw := tabwriter.NewWriter(w, 0, 0, 2, ' ', 0)
	p := func(format string, args ...any) { fmt.Fprintf(tw, format+"\n", args...) }
	p("item:\t%s", it.ID)
	p("status:\t%s", it.Status)
	if it.SkipReason != "" {
		p("skip reason:\t%s", it.SkipReason)
	}
	svc := it.Service.Module
	if it.Service.SDKID != "" {
		svc = fmt.Sprintf("%s (%s)", it.Service.SDKID, it.Service.Module)
	}
	p("service:\t%s", svc)
	mod := it.Service.ModulePath
	if it.Service.ModuleVersion != "" {
		mod += " " + it.Service.ModuleVersion
	}
	p("module:\t%s", mod)
	p("release:\t%s (%s)", it.Release.Tag, it.Release.PublishedAt.Format(time.RFC3339))
	p("release url:\t%s", it.Release.URL)
	if it.Release.CommitURL != "" {
		p("release commit:\t%s", it.Release.CommitURL)
	}
	for _, n := range it.Notes {
		p("note:\t%s: %s", n.Kind, n.Text)
	}
	pv := it.Provenance
	if pv.ModelPath != "" {
		p("model:\t%s", pv.ModelPath)
	}
	p("models compared:\t%s %s..%s", pv.ModelsRepo, short(pv.Base.SHA), short(pv.Head.SHA))
	p("pulled:\t%s by %s", pv.PulledAt.Format(time.RFC3339), pv.PulledBy)
	if err := tw.Flush(); err != nil {
		return err
	}

	d := it.Diff
	if d == nil {
		return nil
	}
	section := func(title string, lines []string) {
		if len(lines) == 0 {
			return
		}
		fmt.Fprintf(w, "\n%s\n", title)
		for _, l := range lines {
			fmt.Fprintf(w, "  %s\n", l)
		}
	}
	section("new operations", d.AddedOperations)
	section("removed operations", d.RemovedOperations)
	section("new members", members(d.AddedMembers))
	section("removed members", members(d.RemovedMembers))
	section("new enum values", members(d.AddedEnumValues))
	section("removed enum values", members(d.RemovedEnumValues))
	section("changed members (new type)", changes(d.ChangedMembers))
	section("changed enum values", changes(d.ChangedEnumValues))
	section("new shapes", shapes(d.AddedShapes))
	section("removed shapes", shapes(d.RemovedShapes))
	section("retargeted members (same type, not counted as API changes)", changes(d.RetargetedMembers))
	return nil
}

func members(ms []smithy.MemberChange) []string {
	out := make([]string, 0, len(ms))
	for _, m := range ms {
		line := m.Shape + "." + m.Member
		if m.Value != "" && m.Value != m.Member {
			line += " (" + m.Value + ")"
		}
		out = append(out, line)
	}
	return out
}

func changes(ms []smithy.MemberChange) []string {
	out := make([]string, 0, len(ms))
	for _, m := range ms {
		out = append(out, fmt.Sprintf("%s.%s: %s -> %s", m.Shape, m.Member, m.OldValue, m.Value))
	}
	return out
}

func shapes(ss []smithy.ShapeRef) []string {
	out := make([]string, 0, len(ss))
	for _, s := range ss {
		out = append(out, s.Name+" ("+s.Type+")")
	}
	return out
}

func short(sha string) string {
	return sha[:min(len(sha), 10)]
}

// parentList names a member's possible parent blocks: "contextual_grounding_policy_config", or "a or b".
func parentList(ps []string) string {
	return strings.Join(ps, " or ")
}

// writeSpecText prints a resource's spec under its work entry.
func writeSpecText(w io.Writer, s *enrich.Spec) {
	const in = "      "
	ops := []struct {
		role string
		ops  []string
	}{{"create", s.Operations.Create}, {"read", s.Operations.Read}, {"update", s.Operations.Update},
		{"delete", s.Operations.Delete}, {"list", s.Operations.List}, {"other", s.Operations.Other}}
	var parts []string
	for _, o := range ops {
		if len(o.ops) > 0 {
			parts = append(parts, o.role+" "+strings.Join(o.ops, ", "))
		}
	}
	fmt.Fprintf(w, "%soperations: %s\n", in, strings.Join(parts, "; "))
	if len(s.Identifier) > 0 {
		fmt.Fprintf(w, "%sidentifier: %s\n", in, strings.Join(s.Identifier, ", "))
	}
	var fieldLines func(label string, fs []enrich.Field, depth int, argument bool)
	fieldLines = func(label string, fs []enrich.Field, depth int, argument bool) {
		if len(fs) == 0 {
			return
		}
		if label != "" {
			fmt.Fprintf(w, "%s%s:\n", in, label)
		}
		for _, f := range fs {
			fmt.Fprintf(w, "%s  %s%s (%s): %s\n", in, strings.Repeat("  ", depth), f.Name, f.Member, enrich.FieldText(f, argument))
			fieldLines("", f.Fields, depth+1, argument)
		}
	}
	fieldLines("arguments", s.Arguments, 0, true)
	fieldLines("attributes", s.Attributes, 0, false)
	if st := s.Status; st != nil {
		var groups []string
		for _, g := range []struct {
			name string
			vs   []string
		}{{"pending", st.Pending}, {"target", st.Target}, {"failed", st.Failed}, {"delete", st.Delete}, {"other", st.Other}} {
			if len(g.vs) > 0 {
				groups = append(groups, g.name+" "+strings.Join(g.vs, ", "))
			}
		}
		reason := ""
		if st.Reason != "" {
			reason = "; reason in " + st.Reason
		}
		fmt.Fprintf(w, "%sstatus: %s: %s%s\n", in, st.Member, strings.Join(groups, "; "), reason)
	}
	if d := s.Delete; d != nil {
		switch {
		case d.Kind == "none":
			fmt.Fprintf(w, "%sdelete: no delete operation\n", in)
		case d.Plural && d.Max > 0:
			fmt.Fprintf(w, "%sdelete: %s, plural (%s, up to %d)\n", in, d.Operation, d.Member, d.Max)
		case d.Plural:
			fmt.Fprintf(w, "%sdelete: %s, plural (%s)\n", in, d.Operation, d.Member)
		default:
			fmt.Fprintf(w, "%sdelete: %s (%s)\n", in, d.Operation, d.Kind)
		}
	}
	if u := s.Update; u != nil {
		switch u.Kind {
		case "none":
			fmt.Fprintf(w, "%supdate: no update operation\n", in)
		case "put":
			fmt.Fprintf(w, "%supdate: the create operation is a Put, which also updates\n", in)
		case "add_remove":
			fmt.Fprintf(w, "%supdate: add and remove (%s)\n", in, strings.Join(u.Members, ", "))
		default:
			if len(u.Replaces) > 0 {
				fmt.Fprintf(w, "%supdate: fields; the documentation says values replace the current ones (%s)\n", in, strings.Join(u.Replaces, ", "))
			} else {
				fmt.Fprintf(w, "%supdate: fields\n", in)
			}
		}
	}
	if t := s.Tagging; t != nil {
		switch {
		case t.Kind == "tag_specifications" && len(t.ResourceTypes) > 0:
			fmt.Fprintf(w, "%stagging: TagSpecifications, new resource types %s\n", in, strings.Join(t.ResourceTypes, ", "))
		case t.Member != "":
			fmt.Fprintf(w, "%stagging: %s in the create input\n", in, t.Member)
		default:
			fmt.Fprintf(w, "%stagging: %s\n", in, t.Kind)
		}
	}
	if len(s.Notes) > 0 {
		fmt.Fprintf(w, "%snotes:\n", in)
		for _, n := range s.Notes {
			fmt.Fprintf(w, "%s  %s: %q\n", in, n.Source, n.Text)
		}
	}
}

// writeEnumUses prints where the provider package uses a new enum value's SDK type, grouping validated uses by file.
func writeEnumUses(w io.Writer, wk enrich.Work) {
	if !wk.EnumSearched {
		return
	}
	if len(wk.EnumUses) == 0 {
		fmt.Fprintf(w, "      the provider package doesn't use the SDK type %s\n", wk.Subject)
		return
	}
	var validated []string
	byFile := map[string][]string{}
	for _, u := range wk.EnumUses {
		if !u.Validated {
			continue
		}
		if _, ok := byFile[u.File]; !ok {
			validated = append(validated, u.File)
		}
		ref := strconv.Itoa(u.Line)
		if u.Argument != "" {
			ref += " (" + u.Argument + ")"
		}
		byFile[u.File] = append(byFile[u.File], ref)
	}
	if len(validated) > 0 {
		var parts []string
		for _, f := range validated {
			parts = append(parts, f+":"+strings.Join(byFile[f], ","))
		}
		fmt.Fprintf(w, "      validated with the SDK type in %s\n", strings.Join(parts, "; "))
	}
	other := 0
	for _, u := range wk.EnumUses {
		if u.Validated {
			continue
		}
		const max = 5
		if other == max {
			fmt.Fprintf(w, "      ... and %d more uses\n", len(wk.EnumUses)-len(byFileLines(byFile))-max)
			break
		}
		fmt.Fprintf(w, "      other use: %s:%d: %s\n", u.File, u.Line, u.Code)
		other++
	}
}

// writeLimits prints the hardcoded value validators in the files that use new enum values' types.
func writeLimits(w io.Writer, limits []enrich.Limit) {
	if len(limits) == 0 {
		return
	}
	fmt.Fprintf(w, "    hardcoded limits in the files using the new enum values (the values may need to change):\n")
	for _, l := range limits {
		arg := ""
		if l.Argument != "" {
			arg = l.Argument + ": "
		}
		fmt.Fprintf(w, "      %s:%d: %s%s\n", l.File, l.Line, arg, l.Code)
	}
}

func byFileLines(m map[string][]string) []string {
	var out []string
	for _, ls := range m {
		out = append(out, ls...)
	}
	return out
}

// writeWorkText prints work entries: kind, subject, and basis, then the spec, code use, and provider facts, then the
// hardcoded limits in the files that use new enum values' types.
func writeWorkText(w io.Writer, ws []enrich.Work, limits []enrich.Limit) {
	defer writeLimits(w, limits)
	for _, wk := range ws {
		fmt.Fprintf(w, "    %s: %s (%s)\n", wk.Kind, wk.Subject, wk.Basis)
		if wk.Spec != nil {
			writeSpecText(w, wk.Spec)
		}
		for _, sp := range wk.Schema {
			fn := ""
			if sp.ForceNew != "" {
				fn = "; " + sp.ForceNew + " forces replacement"
			}
			if sp.ForceNewIf != "" {
				fn += "; " + sp.ForceNewIf + " forces replacement conditionally"
			}
			fmt.Fprintf(w, "      parent block %s in %s:%d (%s, %s%s)\n", sp.Path, sp.File, sp.Line, sp.Kind, sp.Framework, fn)
		}
		writeEnumUses(w, wk)
		if len(wk.UsedBy) > 0 {
			fmt.Fprintf(w, "      provider calls these operations in: %s\n", strings.Join(wk.UsedBy, ", "))
		}
		switch {
		case wk.Member != "" && len(wk.FoundIn) > 0 && len(wk.Parent) > 0:
			fmt.Fprintf(w, "      %s is used in %s in: %s\n", wk.Member, parentList(wk.Parent), strings.Join(wk.FoundIn, ", "))
		case wk.Member != "" && len(wk.FoundIn) > 0:
			fmt.Fprintf(w, "      %s is used in: %s\n", wk.Member, strings.Join(wk.FoundIn, ", "))
		case wk.Member != "" && len(wk.OutsideBlock) > 0 && len(wk.Parent) > 0:
			fmt.Fprintf(w, "      %s is used in %s, but not inside a %s block\n", wk.Member, strings.Join(wk.OutsideBlock, ", "), parentList(wk.Parent))
		case wk.Member != "" && len(wk.OutsideBlock) > 0:
			fmt.Fprintf(w, "      %s is used in %s, but its parent block wasn't found there\n", wk.Member, strings.Join(wk.OutsideBlock, ", "))
		case wk.Member != "":
			fmt.Fprintf(w, "      %s isn't used in those files\n", wk.Member)
		}
	}
}
