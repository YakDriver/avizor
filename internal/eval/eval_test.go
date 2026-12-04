package eval

import (
	"context"
	"os"
	"path/filepath"
	"reflect"
	"slices"
	"strings"
	"testing"
	"time"

	"github.com/YakDriver/avizor/internal/config"
	"github.com/YakDriver/avizor/internal/index"
	"github.com/YakDriver/avizor/internal/reconcile"
)

const repo = "o/r"

func writeCorpus(t *testing.T, body string) string {
	t.Helper()
	p := filepath.Join(t.TempDir(), "corpus.hcl")
	if err := os.WriteFile(p, []byte(body), 0o600); err != nil {
		t.Fatal(err)
	}
	return p
}

func TestLoadErrors(t *testing.T) {
	t.Parallel()

	for name, tc := range map[string]struct{ body, want string }{
		"no cases":     {`target = "t"`, "no cases"},
		"both inputs":  {`target = "t"` + "\n" + `case "a" {` + "\n" + `input = "1"` + "\n" + `text = "x"` + "\n" + `kind = "k"` + "\n" + `unmatched = true` + "\n}", "exactly one of input, text, item, and post"},
		"no labels":    {`target = "t"` + "\n" + `case "a" {` + "\n" + `input = "1"` + "\n" + `kind = "k"` + "\n}", "at least one of"},
		"bad category": {`target = "t"` + "\n" + `case "a" {` + "\n" + `input = "1"` + "\n" + `kind = "k"` + "\n" + `expect {` + "\n" + `number = 2` + "\n" + `category = "dup"` + "\n}\n}", "unknown category"},
		"path no code": {`target = "t"` + "\n" + `case "a" {` + "\n" + `input = "1"` + "\n" + `kind = "k"` + "\n" + `expect {` + "\n" + `path = "x.go"` + "\n}\n}", "needs code = true"},
		"bad name":     {`target = "t"` + "\n" + `case "A b" {` + "\n" + `input = "1"` + "\n" + `kind = "k"` + "\n" + `unmatched = true` + "\n}", "name must be"},
	} {
		t.Run(name, func(t *testing.T) {
			t.Parallel()
			_, err := Load(writeCorpus(t, tc.body))
			if err == nil || !strings.Contains(err.Error(), tc.want) {
				t.Errorf("err = %v, want containing %q", err, tc.want)
			}
		})
	}
}

func TestBind(t *testing.T) {
	t.Parallel()

	c, err := Load(writeCorpus(t, `
target = "t"
case "issue" {
  input     = "12"
  kind      = "duplicate"
  unmatched = false
}
case "text" {
  text      = "widgets"
  kind      = "no-work"
  unmatched = true
}
case "dated" {
  input     = "12"
  as_of     = "2026-01-02"
  kind      = "duplicate"
  unmatched = false
}
case "comment-url" {
  input     = "https://github.com/o/r/issues/12#issuecomment-99"
  kind      = "duplicate"
  unmatched = false
}
case "other-repo" {
  input     = "https://github.com/x/y/issues/12"
  kind      = "duplicate"
  unmatched = false
}
`))
	if err != nil {
		t.Fatal(err)
	}
	if err := c.Bind(repo); err != nil {
		t.Fatal(err)
	}
	for i, want := range []struct {
		asOf  string
		issue int
	}{{AsOfFiled, 12}, {AsOfNow, 0}, {"2026-01-02", 12}, {AsOfFiled, 12}, {AsOfNow, 0}} {
		if cs := c.Cases[i]; cs.AsOf != want.asOf || cs.issue != want.issue {
			t.Errorf("%s: as_of %q, issue %d; want %q, %d", cs.Name, cs.AsOf, cs.issue, want.asOf, want.issue)
		}
	}

	if got, want := c.Cases[2].AsOfTime(), time.Date(2026, 1, 2, 23, 59, 59, 0, time.UTC); !got.Equal(want) {
		t.Errorf("dated as_of = %s, want %s", got, want)
	}

	// "filed" needs an input that is an issue in the bound repo.
	c, err = Load(writeCorpus(t, `
target = "t"
case "filed-other-repo" {
  input     = "https://github.com/x/y/issues/12"
  as_of     = "filed"
  kind      = "duplicate"
  unmatched = false
}
case "filed-text" {
  text      = "x"
  as_of     = "filed"
  kind      = "duplicate"
  unmatched = false
}
`))
	if err != nil {
		t.Fatal(err)
	}
	err = c.Bind(repo)
	if err == nil || !strings.Contains(err.Error(), "filed-other-repo") || !strings.Contains(err.Error(), "filed-text") {
		t.Errorf("Bind err = %v, want both cases rejected", err)
	}
}

func seed(t *testing.T) *index.Store {
	t.Helper()
	ctx := context.Background()
	st, err := index.Open(filepath.Join(t.TempDir(), "t.db"))
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { st.Close() })

	day := func(d int) time.Time { return time.Date(2026, 1, d, 0, 0, 0, 0, time.UTC) }
	tx, err := st.Begin(ctx, repo)
	if err != nil {
		t.Fatal(err)
	}
	for _, is := range []*index.Issue{
		// Original request, later closed when the resource shipped.
		{Number: 1, Kind: index.KindIssue, State: "closed", StateReason: "completed", ClosedAt: day(9), CreatedAt: day(1),
			Labels: []string{"service/widget"}, Title: "Support CreateWidget", Body: "AWS added CreateWidget."},
		// Duplicate filed later.
		{Number: 2, Kind: index.KindIssue, State: "closed", StateReason: "duplicate", ClosedAt: day(6), CreatedAt: day(5),
			Labels: []string{"service/widget"}, Title: "Widgets please", Body: "Needs CreateWidget."},
		// PR filed after the duplicate.
		{Number: 3, Kind: index.KindPR, State: "closed", Merged: true, MergedAt: day(9), ClosedAt: day(9), CreatedAt: day(8),
			Labels: []string{"service/widget"}, Title: "New resource: widget", Body: "Closes #1. Calls CreateWidget."},
		// Same service, unrelated.
		{Number: 4, Kind: index.KindIssue, State: "open", CreatedAt: day(2),
			Labels: []string{"service/widget"}, Title: "Widget gizmo crash", Body: "panic"},
	} {
		is.UpdatedAt = day(10)
		if err := tx.UpsertIssue(ctx, is, 1); err != nil {
			t.Fatal(err)
		}
	}
	if err := tx.Commit(); err != nil {
		t.Fatal(err)
	}
	return st
}

func TestRun(t *testing.T) {
	t.Parallel()

	path := writeCorpus(t, `
target = "t"

case "dup-as-filed" {
  input = "2"
  kind  = "duplicate"
  expect {
    number   = 1
    category = "already_tracked"
  }
  different    = [4]
  unmatched    = false
}

case "dup-now" {
  input = "2"
  as_of = "now"
  kind  = "duplicate"
  expect {
    number   = 1
    category = "already_tracked"
  }
}

case "missing" {
  input = "99"
  kind  = "duplicate"
  expect {
    number = 1
  }
}

case "nothing" {
  text      = "unrelated gadget"
  kind      = "no-work"
  unmatched = true
}
`)
	c, err := Load(path)
	if err != nil {
		t.Fatal(err)
	}
	r := &Runner{Base: &reconcile.Reconciler{
		Store:  seed(t),
		Target: &config.Target{Name: "t", Repo: repo, ServiceLabelPrefix: "service/"},
	}}
	rep, err := r.Run(context.Background(), c, path)
	if err != nil {
		t.Fatal(err)
	}

	byName := map[string]CaseResult{}
	for _, cr := range rep.Cases {
		byName[cr.Name] = cr
	}

	// As filed on day 5, #1 was open and #3 didn't exist: #1 is "tracked" at rank 1.
	cr := byName["dup-as-filed"]
	if !cr.Pass || !cr.Hit[1] || cr.AsOf != "2026-01-05T00:00:00Z" {
		t.Errorf("dup-as-filed = %+v", cr)
	}
	for _, top := range cr.Top {
		if top.Ref == "#3" {
			t.Error("#3 visible before it was created")
		}
	}

	// Now, #1 is closed, so it's "previously considered" and the category label fails.
	cr = byName["dup-now"]
	if cr.Pass || cr.Expected[0].Got != reconcile.CategoryConsidered || *cr.Expected[0].Category {
		t.Errorf("dup-now = %+v", cr)
	}

	if cr := byName["missing"]; cr.Pass || cr.Error == "" {
		t.Errorf("missing = %+v", cr)
	}
	if cr := byName["nothing"]; !cr.Pass {
		t.Errorf("nothing = %+v", cr)
	}

	m := rep.Overall
	if m.Cases != 4 || m.Passed != 2 || m.Errors != 1 || m.WithExpect != 2 {
		t.Errorf("overall = %+v", m)
	}
	if m.Hit[1] != 0.5 || m.Hit[3] != 1 || m.CategoryLabeled != 2 || m.CategoryAccuracy != 0.5 || m.ConfidentWrong != 0 {
		t.Errorf("overall = %+v", m)
	}
	if rep.ByKind["no-work"].UnmatchedAccuracy != 1 {
		t.Errorf("no-work = %+v", rep.ByKind["no-work"])
	}

	// Concurrent cases give the same results, in corpus order.
	r.Jobs = 3
	par, err := r.Run(context.Background(), c, path)
	if err != nil {
		t.Fatal(err)
	}
	if !reflect.DeepEqual(par.Cases, rep.Cases) || !reflect.DeepEqual(par.Overall, rep.Overall) {
		t.Errorf("with 3 jobs:\ncases = %+v\nwant %+v", par.Cases, rep.Cases)
	}
}

func TestLoadJudgmentErrors(t *testing.T) {
	t.Parallel()

	for name, tc := range map[string]struct{ body, want string }{
		"same and different": {`target = "t"
case "a" {
  input     = "1"
  kind      = "k"
  same      = [2]
  different = [2]
}`, "#2 is in both"},
		"expect and different": {`target = "t"
case "a" {
  input = "1"
  kind  = "k"
  expect {
    number = 2
  }
  different = [2]
}`, "#2 is in both expect and different"},
		"paths need code": {`target = "t"
case "a" {
  input           = "1"
  kind            = "k"
  unmatched       = true
  different_paths = ["x.go"]
}`, "need code = true"},
	} {
		t.Run(name, func(t *testing.T) {
			t.Parallel()
			_, err := Load(writeCorpus(t, tc.body))
			if err == nil || !strings.Contains(err.Error(), tc.want) {
				t.Errorf("err = %v, want containing %q", err, tc.want)
			}
		})
	}
}

// TestScoreConfident checks verdicts on confident candidates, at any rank, and the precision metric.
func TestScoreConfident(t *testing.T) {
	t.Parallel()

	cs := &Case{
		Expect:         []Expect{{Number: 1}},
		Same:           []int{2},
		Different:      []int{3},
		DifferentPaths: []string{"x.go"},
	}
	cand := func(n int, path, cat string) reconcile.Candidate {
		return reconcile.Candidate{Number: n, Path: path, Category: cat}
	}
	res := &reconcile.Result{Candidates: []reconcile.Candidate{
		cand(1, "", reconcile.CategoryTracked),
		cand(2, "", reconcile.CategoryImplemented),
		cand(4, "", reconcile.CategoryConsidered),
		cand(5, "", reconcile.CategoryRelated),
		cand(0, "x.go", reconcile.CategoryRelated),
		cand(6, "", reconcile.CategoryRelated),
		cand(7, "", reconcile.CategoryRelated),
		cand(8, "", reconcile.CategoryRelated),
		cand(9, "", reconcile.CategoryRelated),
		cand(10, "", reconcile.CategoryRelated),
		cand(11, "", reconcile.CategoryRelated),
		cand(3, "", reconcile.CategoryTracked), // rank 12: beyond the top-10 summary, still judged
	}}
	var cr CaseResult
	score(cs, res, &cr)

	got := map[string]string{}
	for _, j := range cr.Confident {
		got[j.Ref] = j.Verdict
	}
	want := map[string]string{"#1": VerdictExpected, "#2": VerdictSame, "#4": VerdictUnjudged, "#3": VerdictDifferent}
	if len(got) != len(want) {
		t.Errorf("confident = %v, want %v", got, want)
	}
	for ref, v := range want {
		if got[ref] != v {
			t.Errorf("%s verdict = %q, want %q", ref, got[ref], v)
		}
	}
	if cr.Pass || !slices.ContainsFunc(cr.Failures, func(f string) bool { return strings.Contains(f, "#3 is already_tracked, but is different work") }) {
		t.Errorf("failures = %v, want #3 to fail the case", cr.Failures)
	}

	m := aggregate([]CaseResult{cr})
	if m.Confident != 4 || m.ConfidentCorrect != 2 || m.ConfidentWrong != 1 || m.ConfidentUnjudged != 1 {
		t.Errorf("confident counts = %+v", m)
	}
	if want := 2.0 / 3; m.ConfidentPrecision != want {
		t.Errorf("precision = %v, want %v", m.ConfidentPrecision, want)
	}
}

// fakeItems resolves one item with no signals and classifies every item as state, recording what it was given.
type fakeItems struct {
	state string
	code  []bool
	texts map[int]string
}

func (f *fakeItems) Item(_ context.Context, id string, code bool) (*reconcile.Item, error) {
	f.code = append(f.code, code)
	return &reconcile.Item{ID: id, Title: "unrelated gadget"}, nil
}

func (f *fakeItems) State(_ context.Context, _ string, code bool, _ *reconcile.Result, texts map[int]string) (string, string, error) {
	f.code = append(f.code, code)
	f.texts = texts
	return f.state, "because", nil
}

func TestRunState(t *testing.T) {
	t.Parallel()

	path := writeCorpus(t, `
target = "t"

case "item-right" {
  item  = "sdk/widget/release-1"
  code  = true
  kind  = "item-partial"
  state = "partial"
}

case "item-wrong" {
  item  = "sdk/widget/release-2"
  kind  = "item-partial"
  state = "covered"
}
`)
	c, err := Load(path)
	if err != nil {
		t.Fatal(err)
	}
	items := &fakeItems{state: "partial"}
	r := &Runner{Base: &reconcile.Reconciler{Store: seed(t), Target: &config.Target{Name: "t", Repo: repo, ServiceLabelPrefix: "service/"}}, Items: items}
	rep, err := r.Run(context.Background(), c, path)
	if err != nil {
		t.Fatal(err)
	}
	if cr := rep.Cases[0]; !cr.Pass || cr.State != "partial" || cr.StateOK == nil || !*cr.StateOK {
		t.Errorf("item-right = %+v", cr)
	}
	if cr := rep.Cases[1]; cr.Pass || !slices.ContainsFunc(cr.Failures, func(f string) bool { return strings.Contains(f, "state = partial (because), want covered") }) {
		t.Errorf("item-wrong = %+v", cr)
	}
	// Item and State see the case's code setting.
	if !slices.Equal(items.code, []bool{true, true, false, false}) {
		t.Errorf("code = %v", items.code)
	}
	if m := rep.ByKind["item-partial"]; m.StateLabeled != 2 || m.StateAccuracy != 0.5 {
		t.Errorf("item-partial = %+v", m)
	}

	// State needs a StateSource and an item.
	if _, err := Load(writeCorpus(t, `target = "t"`+"\n"+`case "a" {`+"\n"+`input = "1"`+"\n"+`kind = "k"`+"\n"+`state = "gap"`+"\n}")); err == nil || !strings.Contains(err.Error(), "state needs an item") {
		t.Errorf("state on input: err = %v", err)
	}
}

// fakeBlogs ranks fixed posts for every item.
type fakeBlogs struct {
	fakeItems
	posts []Returned
}

func (f *fakeBlogs) BlogPosts(context.Context, string) ([]Returned, error) { return f.posts, nil }

// fakeAnnouncements matches fixed announcements for every item but sdk/widget/release-3, which matches none.
type fakeAnnouncements struct {
	fakeItems
	anns []Returned
}

func (f *fakeAnnouncements) MatchedAnnouncements(_ context.Context, id string) ([]Returned, error) {
	if id == "sdk/widget/release-3" {
		return nil, nil
	}
	return f.anns, nil
}

func TestRunAnnouncements(t *testing.T) {
	t.Parallel()

	path := writeCorpus(t, `
target = "t"

case "ann-match" {
  item          = "sdk/widget/release-1"
  kind          = "ann"
  announcements = ["https://aws.amazon.com/about-aws/whats-new/2026/11/a/"]
}

case "ann-also" {
  item          = "sdk/widget/release-2"
  kind          = "ann"
  announcements = ["https://aws.amazon.com/about-aws/whats-new/2026/11/b", "https://aws.amazon.com/about-aws/whats-new/2026/11/z"]
}

case "ann-other" {
  item          = "sdk/widget/release-1"
  kind          = "ann"
  announcements = ["https://aws.amazon.com/about-aws/whats-new/2026/11/z"]
}

case "ann-none" {
  item          = "sdk/widget/release-3"
  kind          = "ann"
  announcements = ["https://aws.amazon.com/about-aws/whats-new/2026/11/a"]
}
`)
	c, err := Load(path)
	if err != nil {
		t.Fatal(err)
	}
	anns := []Returned{{Ref: "https://aws.amazon.com/about-aws/whats-new/2026/11/a", Title: "A"}, {Ref: "https://aws.amazon.com/about-aws/whats-new/2026/11/b/", Title: "B"}}
	r := &Runner{Base: &reconcile.Reconciler{Store: seed(t), Target: &config.Target{Name: "t", Repo: repo}}, Items: &fakeAnnouncements{anns: anns}}
	rep, err := r.Run(context.Background(), c, path)
	if err != nil {
		t.Fatal(err)
	}
	// The match counts at hit@1, another match at hit@3, with or without the trailing slash.
	if cr := rep.Cases[0]; !cr.Pass || !cr.Hit[1] {
		t.Errorf("ann-match = %+v", cr)
	}
	if cr := rep.Cases[1]; !cr.Pass || cr.Hit[1] || !cr.Hit[3] {
		t.Errorf("ann-also = %+v", cr)
	}
	if cr := rep.Cases[2]; cr.Pass || !slices.Contains(cr.Failures, "matched 2 announcement(s), none expected") {
		t.Errorf("ann-other = %+v", cr)
	}
	if cr := rep.Cases[3]; cr.Pass || !slices.Contains(cr.Failures, "no announcement matched") {
		t.Errorf("ann-none = %+v", cr)
	}

	// Announcement cases need an item and measure only the match.
	for body, want := range map[string]string{
		`case "a" {` + "\n" + `input = "1"` + "\n" + `kind = "k"` + "\n" + `announcements = ["u"]` + "\n}":                         "announcements needs an item",
		`case "a" {` + "\n" + `item = "i"` + "\n" + `kind = "k"` + "\n" + `announcements = ["u"]` + "\n" + `state = "gap"` + "\n}": "measure only the announcement match",
		`case "a" {` + "\n" + `item = "i"` + "\n" + `kind = "k"` + "\n" + `announcements = ["u"]` + "\n" + `blog = ["u"]` + "\n}":  "not both",
	} {
		if _, err := Load(writeCorpus(t, `target = "t"`+"\n"+body)); err == nil || !strings.Contains(err.Error(), want) {
			t.Errorf("%s: err = %v, want %q", body, err, want)
		}
	}
}

func TestRunBlog(t *testing.T) {
	t.Parallel()

	path := writeCorpus(t, `
target = "t"

case "blog-second" {
  item = "sdk/widget/release-1"
  kind = "blog"
  blog = ["https://aws.amazon.com/blogs/x/other/", "https://aws.amazon.com/blogs/x/b"]
}

case "blog-late" {
  item = "sdk/widget/release-2"
  kind = "blog"
  blog = ["https://aws.amazon.com/blogs/x/f/"]
}

case "blog-missing" {
  item = "sdk/widget/release-3"
  kind = "blog"
  blog = ["https://aws.amazon.com/blogs/x/none/"]
}
`)
	c, err := Load(path)
	if err != nil {
		t.Fatal(err)
	}
	var posts []Returned
	for _, p := range []string{"a", "b", "c", "d", "e", "f"} {
		posts = append(posts, Returned{Ref: "https://aws.amazon.com/blogs/x/" + p + "/", Title: p})
	}
	r := &Runner{Base: &reconcile.Reconciler{Store: seed(t), Target: &config.Target{Name: "t", Repo: repo}}, Items: &fakeBlogs{posts: posts}}
	rep, err := r.Run(context.Background(), c, path)
	if err != nil {
		t.Fatal(err)
	}
	// Any listed post counts, with or without the trailing slash.
	if cr := rep.Cases[0]; !cr.Pass || !cr.Hit[3] || cr.Hit[1] || len(cr.Top) != 6 {
		t.Errorf("blog-second = %+v", cr)
	}
	if cr := rep.Cases[1]; cr.Pass || !slices.ContainsFunc(cr.Failures, func(f string) bool { return strings.Contains(f, "ranked 6, beyond top 5") }) {
		t.Errorf("blog-late = %+v", cr)
	}
	if cr := rep.Cases[2]; cr.Pass || !slices.Contains(cr.Failures, "no expected blog post in the window") {
		t.Errorf("blog-missing = %+v", cr)
	}
	if m := rep.ByKind["blog"]; m.Passed != 1 || m.WithExpect != 3 || m.Hit[5] != 1.0/3 {
		t.Errorf("blog metrics = %+v", m)
	}

	// A URL repeated across the top-5 boundary keeps its first rank.
	var repeated CaseResult
	scoreBlog(&Case{Blog: []string{"https://aws.amazon.com/blogs/x/a"}}, append(slices.Clone(posts), Returned{Ref: "https://aws.amazon.com/blogs/x/a"}), &repeated)
	if !repeated.Pass || repeated.Expected[0].Rank != 1 {
		t.Errorf("repeated URL = %+v", repeated)
	}

	// Blog cases need an item and measure only blog posts.
	for body, want := range map[string]string{
		`case "a" {` + "\n" + `input = "1"` + "\n" + `kind = "blog"` + "\n" + `blog = ["u"]` + "\n}":                         "blog needs an item",
		`case "a" {` + "\n" + `item = "i"` + "\n" + `kind = "blog"` + "\n" + `blog = ["u"]` + "\n" + `state = "gap"` + "\n}": "measure only blog posts",
	} {
		if _, err := Load(writeCorpus(t, `target = "t"`+"\n"+body)); err == nil || !strings.Contains(err.Error(), want) {
			t.Errorf("err = %v, want containing %q", err, want)
		}
	}
	// Without a BlogSource, blog cases are errors.
	r.Items = &fakeItems{}
	if rep, err = r.Run(context.Background(), c, path); err != nil || !strings.Contains(rep.Cases[0].Error, "no blog source") {
		t.Errorf("no blog source: %+v, %v", rep.Cases[0], err)
	}
}

// fakePosts reconciles every post from the same text and classifies each from a fixed state.
type fakePosts struct {
	fakeItems
	states map[string]PostState
}

func (f *fakePosts) PostText(context.Context, string) (string, reconcile.OperationSet, error) {
	return "Support CreateWidget", nil, nil
}

func (f *fakePosts) PostState(_ context.Context, url string, _ *reconcile.Result) (PostState, error) {
	return f.states[url], nil
}

func TestRunPost(t *testing.T) {
	t.Parallel()

	path := writeCorpus(t, `
target = "t"

case "covered" {
  post  = "https://aws.amazon.com/blogs/x/covered/"
  kind  = "post-covered"
  state = "covered"
  work  = true
  items = ["sdk/widget/release-2", "sdk/gizmo/release-1"]
  expect {
    number = 1
  }
}

case "covered-by-other" {
  post  = "https://aws.amazon.com/blogs/x/other/"
  kind  = "post-covered"
  state = "covered"
  work  = true
  expect {
    number = 1
  }
}

case "gap-not-significant" {
  post  = "https://aws.amazon.com/blogs/x/gap/"
  kind  = "post-gap"
  state = "open"
  work  = true
  items = ["sdk/widget/release-3"]
}

case "no-work-significant" {
  post = "https://aws.amazon.com/blogs/x/roundup/"
  kind = "post-no-work"
  work = false
}
`)
	c, err := Load(path)
	if err != nil {
		t.Fatal(err)
	}
	posts := &fakePosts{states: map[string]PostState{
		"https://aws.amazon.com/blogs/x/covered/": {State: "covered", Numbers: []int{1}, Significant: true, Signals: []string{"launch"},
			Items: []string{"sdk/widget/release-1", "sdk/widget/release-2"}},
		"https://aws.amazon.com/blogs/x/other/":   {State: "covered", Numbers: []int{4}, Significant: true},
		"https://aws.amazon.com/blogs/x/gap/":     {State: "open", Items: []string{"sdk/widget/release-1"}},
		"https://aws.amazon.com/blogs/x/roundup/": {State: "open", Significant: true},
	}}
	r := &Runner{Base: &reconcile.Reconciler{Store: seed(t), Target: &config.Target{Name: "t", Repo: repo, ServiceLabelPrefix: "service/"}}, Items: posts}
	rep, err := r.Run(context.Background(), c, path)
	if err != nil {
		t.Fatal(err)
	}
	// Any expected item among the listed ones passes.
	if cr := rep.Cases[0]; !cr.Pass || cr.Input != "post: https://aws.amazon.com/blogs/x/covered/" || !slices.Equal(cr.Signals, []string{"launch"}) || cr.ItemRank != 2 {
		t.Errorf("covered = %+v", cr)
	}
	// Covered, but not by an expected candidate.
	if cr := rep.Cases[1]; cr.Pass || !slices.Contains(cr.Failures, "covered by #4, not an expected candidate") || *cr.StateOK {
		t.Errorf("covered-by-other = %+v", cr)
	}
	if cr := rep.Cases[2]; cr.Pass || !slices.Equal(cr.Failures, []string{"post has work but isn't significant", "no expected item listed"}) || cr.ItemRank != 0 {
		t.Errorf("gap-not-significant = %+v", cr)
	}
	// A significant post without work passes, and counts against precision.
	if cr := rep.Cases[3]; !cr.Pass {
		t.Errorf("no-work-significant = %+v", cr)
	}
	m := rep.Overall
	if m.WorkPosts != 3 || m.WorkSignificant != 2 || m.NoWorkPosts != 1 || m.NoWorkSignificant != 1 ||
		m.SignificanceRecall != 2.0/3 || m.SignificancePrecision != 2.0/3 || m.StateLabeled != 3 || m.StateAccuracy != 2.0/3 ||
		m.ItemsLabeled != 2 || m.ItemsListed != 1 || m.ItemsFirst != 0 {
		t.Errorf("metrics = %+v", m)
	}

	for body, want := range map[string]string{
		`case "a" {` + "\n" + `input = "1"` + "\n" + `kind = "k"` + "\n" + `work = true` + "\n}":                      "work needs a post",
		`case "a" {` + "\n" + `input = "1"` + "\n" + `kind = "k"` + "\n" + `items = ["i"]` + "\n}":                    "items needs a post",
		`case "a" {` + "\n" + `post = "u"` + "\n" + `kind = "k"` + "\n" + `state = "gap"` + "\n}":                     `post state "gap"`,
		`case "a" {` + "\n" + `post = "u"` + "\n" + `item = "i"` + "\n" + `kind = "k"` + "\n" + `work = true` + "\n}": "exactly one of input, text, item, and post",
	} {
		if _, err := Load(writeCorpus(t, `target = "t"`+"\n"+body)); err == nil || !strings.Contains(err.Error(), want) {
			t.Errorf("err = %v, want containing %q", err, want)
		}
	}
	// Without a PostSource, post cases are errors.
	r.Items = &fakeItems{}
	if rep, err = r.Run(context.Background(), c, path); err != nil || !strings.Contains(rep.Cases[0].Error, "no post source") {
		t.Errorf("no post source: %+v, %v", rep.Cases[0], err)
	}
}
