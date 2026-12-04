package eval

import (
	"context"
	"errors"
	"fmt"
	"slices"
	"sort"
	"strconv"
	"strings"
	"sync"
	"time"

	"github.com/YakDriver/avizor/internal/index"
	"github.com/YakDriver/avizor/internal/reconcile"
)

// Ks are the cutoffs reported for hit@k.
var Ks = []int{1, 3, 5}

// passK is the cutoff a case's expected candidates must fall within to pass.
const passK = 5

// ItemSource resolves an item ID to the item to reconcile. code says whether enrichment may search the checkout.
type ItemSource interface {
	Item(ctx context.Context, id string, code bool) (*reconcile.Item, error)
}

// StateSource classifies an item for the queue, given its reconciliation and the text of its candidates by number.
// Cases that expect a state need one.
type StateSource interface {
	State(ctx context.Context, id string, code bool, rec *reconcile.Result, texts map[int]string) (state, reason string, err error)
}

// PostSource resolves post cases. PostText is what a post is reconciled from, and the operations new for it (see
// reconcile.Reconciler.NewOperations), nil for any. PostState classifies the reconciled post as `avizor posts` does,
// ignoring decisions. Cases with post need one.
type PostSource interface {
	PostText(ctx context.Context, url string) (string, reconcile.OperationSet, error)
	PostState(ctx context.Context, url string, res *reconcile.Result) (PostState, error)
}

// PostState is a post's state without decisions, the issues and PRs that cover it, and whether it's significant.
type PostState struct {
	State       string
	Numbers     []int
	Significant bool
	Signals     []string
	// Items are the SDK items listed for the post, best first.
	Items []string
}

// BlogSource ranks the blog posts near an item's release, best first, as refs (URLs) with titles. Cases with blog
// need one.
type BlogSource interface {
	BlogPosts(ctx context.Context, id string) ([]Returned, error)
}

// AnnouncementSource returns the announcements matched to an item, as refs (URLs) with headlines: the match first,
// then its others. Cases with announcements need one.
type AnnouncementSource interface {
	MatchedAnnouncements(ctx context.Context, id string) ([]Returned, error)
}

// Runner evaluates cases with a reconciler. Each case runs on a copy of Base with AsOf and NoCode set from the case.
type Runner struct {
	Base *reconcile.Reconciler
	// Items resolves item cases. Without it, they're errors. Cases run concurrently, so it must be safe for
	// concurrent use.
	Items ItemSource
	// Jobs is how many cases run at once. Below 1, it's 1.
	Jobs int
}

// CaseResult is the outcome of one case.
type CaseResult struct {
	Name  string `json:"name"`
	Kind  string `json:"kind"`
	Input string `json:"input"`
	AsOf  string `json:"as_of,omitempty"`
	Pass  bool   `json:"pass"`
	// Error is set when the case couldn't be run; such cases fail.
	Error string `json:"error,omitempty"`

	Expected []ExpectResult `json:"expected"`
	// Hit maps k to whether any expected candidate is in the top k. Only set for cases with expectations.
	Hit map[int]bool `json:"hit,omitempty"`
	// Confident lists every candidate returned above "related", at any rank, with its verdict.
	Confident []Judged `json:"confident"`
	// Unmatched is the result's summary.unmatched; UnmatchedOK is set when the case has an expectation for it.
	Unmatched   bool  `json:"unmatched"`
	UnmatchedOK *bool `json:"unmatched_ok,omitempty"`
	// State and StateReason are the item's queue state, when the case expects one; StateOK says whether it matched.
	State       string `json:"state,omitempty"`
	StateReason string `json:"state_reason,omitempty"`
	StateOK     *bool  `json:"state_ok,omitempty"`
	// Work is the post's label, and Significant whether it was found significant, with the signals.
	Work        *bool    `json:"work,omitempty"`
	Significant *bool    `json:"significant,omitempty"`
	Signals     []string `json:"signals,omitempty"`
	// Items are the SDK items listed for a post. For cases that expect items, ExpectedItems are those, and ItemRank is
	// the best one's rank among the listed items, or 0 if none is listed.
	Items         []string `json:"items,omitempty"`
	ExpectedItems []string `json:"expected_items,omitempty"`
	ItemRank      int      `json:"item_rank,omitempty"`
	// Top lists the first candidates returned, for inspecting failures.
	Top      []Returned `json:"top"`
	Failures []string   `json:"failures,omitempty"`
}

// ExpectResult is how one expected candidate fared.
type ExpectResult struct {
	Ref      string `json:"ref"`
	Want     string `json:"want_category,omitempty"`
	Rank     int    `json:"rank,omitempty"`
	Got      string `json:"got_category,omitempty"`
	Found    bool   `json:"found"`
	Category *bool  `json:"category_ok,omitempty"`
}

// Verdicts on confident candidates.
const (
	VerdictExpected  = "expected"
	VerdictSame      = "same"
	VerdictDifferent = "different"
	VerdictUnjudged  = "unjudged"
)

// Judged is a confident candidate and the corpus's verdict on it.
type Judged struct {
	Returned
	Verdict string `json:"verdict"`
}

// Returned is a candidate as returned, with its 1-based rank.
type Returned struct {
	Rank     int    `json:"rank"`
	Ref      string `json:"ref"`
	Category string `json:"category"`
	Title    string `json:"title,omitempty"`
}

// Metrics aggregate case results.
type Metrics struct {
	Cases  int `json:"cases"`
	Passed int `json:"passed"`
	Errors int `json:"errors"`

	// WithExpect is the number of cases with expected candidates; Hit and Recall are over them.
	WithExpect int `json:"cases_with_expect"`
	// Hit maps k to the fraction of those cases with an expected candidate in the top k.
	Hit map[int]float64 `json:"hit_at"`
	// Recall is the fraction of all expected candidates returned at any rank.
	Recall float64 `json:"recall"`
	// CategoryAccuracy is the fraction of expected candidates with a category label that were found with that category.
	CategoryLabeled  int     `json:"category_labeled"`
	CategoryAccuracy float64 `json:"category_accuracy"`
	// MissedUnmatched counts cases with expected non-related candidates whose result was summarized as unmatched.
	MissedUnmatched int `json:"missed_as_unmatched"`
	// UnmatchedLabeled and UnmatchedAccuracy cover cases that label summary.unmatched.
	UnmatchedLabeled  int     `json:"unmatched_labeled"`
	UnmatchedAccuracy float64 `json:"unmatched_accuracy"`
	// StateLabeled and StateAccuracy cover item cases that label a queue state.
	StateLabeled  int     `json:"state_labeled"`
	StateAccuracy float64 `json:"state_accuracy"`
	// WorkPosts and NoWorkPosts count post cases labeled with and without Terraform work, and the Significant fields
	// how many of each were significant. SignificanceRecall is the share of work posts that are significant, and
	// SignificancePrecision the share of significant labeled posts that have work.
	WorkPosts             int     `json:"work_posts"`
	WorkSignificant       int     `json:"work_significant"`
	NoWorkPosts           int     `json:"no_work_posts"`
	NoWorkSignificant     int     `json:"no_work_significant"`
	SignificanceRecall    float64 `json:"significance_recall"`
	SignificancePrecision float64 `json:"significance_precision"`
	// ItemsLabeled counts post cases that expect items, ItemsListed those listing an expected item, and ItemsFirst
	// those listing one first.
	ItemsLabeled int `json:"items_labeled"`
	ItemsListed  int `json:"items_listed"`
	ItemsFirst   int `json:"items_first"`
	// Confident counts candidates returned above "related". Each is correct (expected or labeled the same work),
	// wrong (labeled different work), or unjudged. Precision is correct / (correct + wrong): how often a confident
	// category is on the right work.
	Confident          int     `json:"confident"`
	ConfidentCorrect   int     `json:"confident_correct"`
	ConfidentWrong     int     `json:"confident_wrong"`
	ConfidentUnjudged  int     `json:"confident_unjudged"`
	ConfidentPrecision float64 `json:"confident_precision"`
}

// Report is the result of a run.
type Report struct {
	Target string    `json:"target"`
	Corpus string    `json:"corpus"`
	RunAt  time.Time `json:"run_at"`
	// Index describes the index the cases ran against. Results move when it does, even with as_of set: records
	// created before a case's as_of can be added or edited by a later sync.
	Index    *IndexInfo          `json:"index,omitempty"`
	Overall  Metrics             `json:"overall"`
	ByKind   map[string]*Metrics `json:"by_kind"`
	Cases    []CaseResult        `json:"cases"`
	Duration string              `json:"duration"`
}

// IndexInfo is the state of the index an eval ran against.
type IndexInfo struct {
	SyncedAt string `json:"synced_at,omitempty"`
	index.Stats
	Comments int `json:"comments_with_signals"`
}

// indexInfo describes the base reconciler's index, or nil if it has none.
func (r *Runner) indexInfo(ctx context.Context) (*IndexInfo, error) {
	if r.Base == nil || r.Base.Store == nil {
		return nil, nil
	}
	synced, err := r.Base.Store.Meta(ctx, "last_sync")
	if err != nil {
		return nil, err
	}
	st, err := r.Base.Store.Stats(ctx)
	if err != nil {
		return nil, err
	}
	comments, err := r.Base.Store.CommentsWithSignals(ctx)
	if err != nil {
		return nil, err
	}
	return &IndexInfo{SyncedAt: synced, Stats: st, Comments: comments}, nil
}

// Run binds the corpus to the base reconciler's target repo and evaluates every case. Cases run concurrently, but
// the report lists them in corpus order.
func (r *Runner) Run(ctx context.Context, c *Corpus, corpusPath string) (*Report, error) {
	if err := c.Bind(r.Base.Target.Repo); err != nil {
		return nil, err
	}
	start := time.Now()
	rep := &Report{Target: c.Target, Corpus: corpusPath, RunAt: start.UTC(), ByKind: map[string]*Metrics{}}
	info, err := r.indexInfo(ctx)
	if err != nil {
		return nil, err
	}
	rep.Index = info
	results := make([]*CaseResult, len(c.Cases))
	next := make(chan int)
	var wg sync.WaitGroup
	for range max(r.Jobs, 1) {
		wg.Go(func() {
			for i := range next {
				cr := r.runCase(ctx, &c.Cases[i])
				results[i] = &cr
			}
		})
	}
	for i := range c.Cases {
		if ctx.Err() != nil {
			break
		}
		next <- i
	}
	close(next)
	wg.Wait()
	for _, cr := range results {
		if cr != nil {
			rep.Cases = append(rep.Cases, *cr)
		}
	}
	rep.Overall = aggregate(rep.Cases)
	kinds := map[string][]CaseResult{}
	for _, cr := range rep.Cases {
		kinds[cr.Kind] = append(kinds[cr.Kind], cr)
	}
	for k, crs := range kinds {
		m := aggregate(crs)
		rep.ByKind[k] = &m
	}
	rep.Duration = time.Since(start).Round(time.Millisecond).String()
	return rep, nil
}

func (r *Runner) runCase(ctx context.Context, cs *Case) CaseResult {
	cr := CaseResult{Name: cs.Name, Kind: cs.Kind, Input: cs.Input, Expected: []ExpectResult{}, Top: []Returned{}}
	if cs.Text != "" {
		cr.Input = "text: " + cs.Text
	}
	if cs.Item != "" {
		cr.Input = "item: " + cs.Item
	}
	if cs.Post != "" {
		cr.Input = "post: " + cs.Post
	}
	fail := func(err error) CaseResult {
		cr.Error = err.Error()
		cr.Failures = append(cr.Failures, "error: "+cr.Error)
		return cr
	}

	rc := *r.Base
	rc.Options.NoCode = !cs.Code
	rc.AsOf = cs.AsOfTime()
	if cs.AsOf == AsOfFiled {
		n := cs.issue
		is, err := r.Base.Store.Issue(ctx, n)
		if err != nil {
			return fail(err)
		}
		if is == nil {
			return fail(fmt.Errorf(`#%d is not in the index, so as_of = "filed" can't be resolved; sync further back`, n))
		}
		rc.AsOf = is.CreatedAt
	}
	if !rc.AsOf.IsZero() {
		cr.AsOf = rc.AsOf.UTC().Format(time.RFC3339)
	}

	if len(cs.Blog) > 0 {
		bs, ok := r.Items.(BlogSource)
		if !ok {
			return fail(errors.New("no blog source: cases with blog need one"))
		}
		posts, err := bs.BlogPosts(ctx, cs.Item)
		if err != nil {
			return fail(err)
		}
		scoreBlog(cs, posts, &cr)
		return cr
	}

	if len(cs.Announcements) > 0 {
		as, ok := r.Items.(AnnouncementSource)
		if !ok {
			return fail(errors.New("no announcement source: cases with announcements need one"))
		}
		got, err := as.MatchedAnnouncements(ctx, cs.Item)
		if err != nil {
			return fail(err)
		}
		scoreAnnouncements(cs, got, &cr)
		return cr
	}

	var res *reconcile.Result
	var err error
	if cs.Post != "" {
		ps, ok := r.Items.(PostSource)
		if !ok {
			return fail(errors.New("no post source: post cases need one"))
		}
		text, ops, err := ps.PostText(ctx, cs.Post)
		if err != nil {
			return fail(err)
		}
		rc.NewOperations = ops
		if res, err = rc.Run(ctx, "", text); err != nil {
			return fail(err)
		}
		got, err := ps.PostState(ctx, cs.Post, res)
		if err != nil {
			return fail(err)
		}
		score(cs, res, &cr)
		scorePost(cs, got, &cr)
		return cr
	}
	if cs.Item != "" {
		if r.Items == nil {
			return fail(errors.New("no item source: item cases need pulled items"))
		}
		it, err := r.Items.Item(ctx, cs.Item, cs.Code)
		if err != nil {
			return fail(err)
		}
		res, err = rc.RunItem(ctx, it)
		if err != nil {
			return fail(err)
		}
		if cs.State != "" {
			if err := r.state(ctx, cs, &rc, res, &cr); err != nil {
				return fail(err)
			}
		}
	} else if res, err = rc.Run(ctx, cs.Input, cs.Text); err != nil {
		return fail(err)
	}
	score(cs, res, &cr)
	return cr
}

// state classifies an item case for the queue and checks the expected state. Candidate text comes from the index as
// the case sees it.
func (r *Runner) state(ctx context.Context, cs *Case, rc *reconcile.Reconciler, res *reconcile.Result, cr *CaseResult) error {
	ss, ok := r.Items.(StateSource)
	if !ok {
		return errors.New("no state source: cases with state need one")
	}
	st := rc.Store
	if !rc.AsOf.IsZero() {
		st = st.AsOf(rc.AsOf)
	}
	texts := map[int]string{}
	for _, c := range res.Candidates {
		if c.Number == 0 {
			continue
		}
		is, err := st.Issue(ctx, c.Number)
		if err != nil {
			return err
		}
		if is != nil {
			texts[c.Number] = is.Title + "\n" + is.Body
		}
	}
	got, reason, err := ss.State(ctx, cs.Item, cs.Code, res, texts)
	if err != nil {
		return err
	}
	// A pending item is a gap whose SDK version the target doesn't have yet, which changes when the target bumps it.
	stateOK := got == cs.State || cs.State == "gap" && got == "pending"
	cr.State, cr.StateReason, cr.StateOK = got, reason, &stateOK
	if !stateOK {
		cr.Failures = append(cr.Failures, fmt.Sprintf("state = %s (%s), want %s", got, reason, cs.State))
	}
	return nil
}

func score(cs *Case, res *reconcile.Result, cr *CaseResult) {
	ranks := map[string]int{}
	cats := map[string]string{}
	for i, c := range res.Candidates {
		ref := candidateRef(c)
		if _, ok := ranks[ref]; ok {
			continue
		}
		ranks[ref] = i + 1
		cats[ref] = c.Category
		if i < 10 {
			cr.Top = append(cr.Top, Returned{Rank: i + 1, Ref: ref, Category: c.Category, Title: c.Title})
		}
	}

	best := 0
	for _, e := range cs.Expect {
		ref := expectRef(e)
		er := ExpectResult{Ref: ref, Want: e.Category}
		if rank, ok := ranks[ref]; ok {
			er.Found, er.Rank, er.Got = true, rank, cats[ref]
			if best == 0 || rank < best {
				best = rank
			}
			if rank > passK {
				cr.Failures = append(cr.Failures, fmt.Sprintf("%s ranked %d, beyond top %d", ref, rank, passK))
			}
		} else {
			cr.Failures = append(cr.Failures, ref+" not returned")
		}
		if e.Category != "" {
			ok := er.Found && er.Got == e.Category
			er.Category = &ok
			if er.Found && !ok {
				cr.Failures = append(cr.Failures, fmt.Sprintf("%s is %s, want %s", ref, er.Got, e.Category))
			}
		}
		cr.Expected = append(cr.Expected, er)
	}
	if len(cs.Expect) > 0 {
		cr.Hit = map[int]bool{}
		for _, k := range Ks {
			cr.Hit[k] = best > 0 && best <= k
		}
	}

	judge := cs.judgments()
	cr.Confident = []Judged{}
	for i, c := range res.Candidates {
		if c.Category == reconcile.CategoryRelated {
			continue
		}
		ref := candidateRef(c)
		if ranks[ref] != i+1 {
			continue // duplicate entry
		}
		v, ok := judge[ref]
		if !ok {
			v = VerdictUnjudged
		}
		cr.Confident = append(cr.Confident, Judged{Rank: i + 1, Ref: ref, Category: c.Category, Title: c.Title, Verdict: v})
		if v == VerdictDifferent {
			cr.Failures = append(cr.Failures, fmt.Sprintf("%s is %s, but is different work", ref, c.Category))
		}
	}

	cr.Unmatched = res.Summary.Unmatched
	if cs.Unmatched != nil {
		ok := res.Summary.Unmatched == *cs.Unmatched
		cr.UnmatchedOK = &ok
		if !ok {
			cr.Failures = append(cr.Failures, fmt.Sprintf("unmatched = %t, want %t", res.Summary.Unmatched, *cs.Unmatched))
		}
	}

	cr.Pass = len(cr.Failures) == 0
}

// scorePost checks a post case's state and significance, after score has checked its candidates. A covered post must be
// covered by an expected candidate, and a post with work must be significant.
func scorePost(cs *Case, got PostState, cr *CaseResult) {
	if cs.State != "" {
		ok := got.State == cs.State
		if ok && got.State == "covered" && len(cs.Expect) > 0 && !slices.ContainsFunc(cs.Expect, func(e Expect) bool {
			return e.Number != 0 && slices.Contains(got.Numbers, e.Number)
		}) {
			ok = false
			cr.Failures = append(cr.Failures, "covered by "+strings.Join(numberRefs(got.Numbers), ", ")+", not an expected candidate")
		} else if !ok {
			reason := ""
			if len(got.Numbers) > 0 {
				reason = " by " + strings.Join(numberRefs(got.Numbers), ", ")
			}
			cr.Failures = append(cr.Failures, fmt.Sprintf("state = %s%s, want %s", got.State, reason, cs.State))
		}
		cr.State, cr.StateOK = got.State, &ok
	}
	sig := got.Significant
	cr.Significant, cr.Signals, cr.Work = &sig, got.Signals, cs.Work
	if cs.Work != nil && *cs.Work && !sig {
		cr.Failures = append(cr.Failures, "post has work but isn't significant")
	}
	cr.Items, cr.ExpectedItems = got.Items, cs.Items
	if len(cs.Items) > 0 {
		for i, id := range got.Items {
			if slices.Contains(cs.Items, id) {
				cr.ItemRank = i + 1
				break
			}
		}
		if cr.ItemRank == 0 {
			cr.Failures = append(cr.Failures, "no expected item listed")
		}
	}
	cr.Pass = len(cr.Failures) == 0
}

// scoreAnnouncements scores an announcement case: it passes when any expected announcement is matched. Hit[1] is
// set when the match itself is expected.
func scoreAnnouncements(cs *Case, got []Returned, cr *CaseResult) {
	ranks := map[string]int{}
	for i, a := range got {
		if u := strings.TrimSuffix(a.Ref, "/"); ranks[u] == 0 {
			ranks[u] = i + 1
		}
		cr.Top = append(cr.Top, Returned{Rank: i + 1, Ref: a.Ref, Title: a.Title})
	}
	best := 0
	for _, u := range cs.Announcements {
		er := ExpectResult{Ref: u}
		if rank, ok := ranks[strings.TrimSuffix(u, "/")]; ok {
			er.Found, er.Rank = true, rank
			if best == 0 || rank < best {
				best = rank
			}
		}
		cr.Expected = append(cr.Expected, er)
	}
	cr.Hit = map[int]bool{}
	for _, k := range Ks {
		cr.Hit[k] = best > 0 && best <= k
	}
	switch {
	case len(got) == 0:
		cr.Failures = append(cr.Failures, "no announcement matched")
	case best == 0:
		cr.Failures = append(cr.Failures, fmt.Sprintf("matched %d announcement(s), none expected", len(got)))
	}
	cr.Confident = []Judged{}
	cr.Pass = len(cr.Failures) == 0
}

// scoreBlog scores a blog case: it passes when any expected post is in the top passK.
func scoreBlog(cs *Case, posts []Returned, cr *CaseResult) {
	ranks := map[string]int{}
	for i, p := range posts {
		// The first rank counts: a URL listed twice, with and without a trailing slash, keeps its better rank.
		if u := strings.TrimSuffix(p.Ref, "/"); ranks[u] == 0 {
			ranks[u] = i + 1
		}
		if i < 10 {
			cr.Top = append(cr.Top, Returned{Rank: i + 1, Ref: p.Ref, Title: p.Title})
		}
	}
	best := 0
	for _, u := range cs.Blog {
		er := ExpectResult{Ref: u}
		if rank, ok := ranks[strings.TrimSuffix(u, "/")]; ok {
			er.Found, er.Rank = true, rank
			if best == 0 || rank < best {
				best = rank
			}
		}
		cr.Expected = append(cr.Expected, er)
	}
	cr.Hit = map[int]bool{}
	for _, k := range Ks {
		cr.Hit[k] = best > 0 && best <= k
	}
	switch {
	case best == 0:
		cr.Failures = append(cr.Failures, "no expected blog post in the window")
	case best > passK:
		cr.Failures = append(cr.Failures, fmt.Sprintf("best expected blog post ranked %d, beyond top %d", best, passK))
	}
	cr.Confident = []Judged{}
	cr.Pass = len(cr.Failures) == 0
}

func aggregate(crs []CaseResult) Metrics {
	m := Metrics{Hit: map[int]float64{}}
	hits := map[int]int{}
	var expects, found, catOK, unmatchedOK, stateOK int
	for _, cr := range crs {
		m.Cases++
		if cr.Pass {
			m.Passed++
		}
		if cr.Error != "" {
			m.Errors++
		}
		if len(cr.Expected) > 0 && cr.Error == "" {
			m.WithExpect++
			for _, k := range Ks {
				if cr.Hit[k] {
					hits[k]++
				}
			}
		}
		strongExpected := false
		for _, e := range cr.Expected {
			expects++
			if e.Found {
				found++
			}
			if e.Category != nil {
				m.CategoryLabeled++
				if *e.Category {
					catOK++
				}
			}
			if e.Want != "" && e.Want != reconcile.CategoryRelated {
				strongExpected = true
			}
		}
		if strongExpected && cr.Error == "" && cr.Unmatched {
			m.MissedUnmatched++
		}
		if cr.UnmatchedOK != nil {
			m.UnmatchedLabeled++
			if *cr.UnmatchedOK {
				unmatchedOK++
			}
		}
		if cr.StateOK != nil {
			m.StateLabeled++
			if *cr.StateOK {
				stateOK++
			}
		}
		if len(cr.ExpectedItems) > 0 && cr.Error == "" {
			m.ItemsLabeled++
			if cr.ItemRank > 0 {
				m.ItemsListed++
			}
			if cr.ItemRank == 1 {
				m.ItemsFirst++
			}
		}
		if cr.Work != nil && cr.Significant != nil {
			sig := btoi(*cr.Significant)
			if *cr.Work {
				m.WorkPosts++
				m.WorkSignificant += sig
			} else {
				m.NoWorkPosts++
				m.NoWorkSignificant += sig
			}
		}
		for _, j := range cr.Confident {
			m.Confident++
			switch j.Verdict {
			case VerdictExpected, VerdictSame:
				m.ConfidentCorrect++
			case VerdictDifferent:
				m.ConfidentWrong++
			default:
				m.ConfidentUnjudged++
			}
		}
	}
	for _, k := range Ks {
		m.Hit[k] = ratio(hits[k], m.WithExpect)
	}
	m.Recall = ratio(found, expects)
	m.CategoryAccuracy = ratio(catOK, m.CategoryLabeled)
	m.UnmatchedAccuracy = ratio(unmatchedOK, m.UnmatchedLabeled)
	m.StateAccuracy = ratio(stateOK, m.StateLabeled)
	m.SignificanceRecall = ratio(m.WorkSignificant, m.WorkPosts)
	m.SignificancePrecision = ratio(m.WorkSignificant, m.WorkSignificant+m.NoWorkSignificant)
	m.ConfidentPrecision = ratio(m.ConfidentCorrect, m.ConfidentCorrect+m.ConfidentWrong)
	return m
}

// Kinds returns the report's case kinds, sorted.
func (rep *Report) Kinds() []string {
	ks := make([]string, 0, len(rep.ByKind))
	for k := range rep.ByKind {
		ks = append(ks, k)
	}
	sort.Strings(ks)
	return ks
}

func ratio(a, b int) float64 {
	if b == 0 {
		return 0
	}
	return float64(a) / float64(b)
}

// judgments maps candidate refs to the case's verdict on them.
func (cs *Case) judgments() map[string]string {
	out := map[string]string{}
	for _, e := range cs.Expect {
		out[expectRef(e)] = VerdictExpected
	}
	for _, r := range numberRefs(cs.Same) {
		out[r] = VerdictSame
	}
	for _, r := range cs.SamePaths {
		out[r] = VerdictSame
	}
	for _, r := range numberRefs(cs.Different) {
		out[r] = VerdictDifferent
	}
	for _, r := range cs.DifferentPaths {
		out[r] = VerdictDifferent
	}
	return out
}

func candidateRef(c reconcile.Candidate) string {
	if c.Path != "" {
		return c.Path
	}
	return "#" + strconv.Itoa(c.Number)
}

func expectRef(e Expect) string {
	if e.Path != "" {
		return e.Path
	}
	return "#" + strconv.Itoa(e.Number)
}

// Filter returns a copy of the corpus with only the named cases, in corpus order.
func (c *Corpus) Filter(names []string) (*Corpus, error) {
	if len(names) == 0 {
		return c, nil
	}
	out := &Corpus{Target: c.Target}
	for _, cs := range c.Cases {
		if slices.Contains(names, cs.Name) {
			out.Cases = append(out.Cases, cs)
		}
	}
	for _, n := range names {
		if !slices.ContainsFunc(out.Cases, func(cs Case) bool { return cs.Name == n }) {
			return nil, fmt.Errorf("no case named %q", n)
		}
	}
	return out, nil
}
