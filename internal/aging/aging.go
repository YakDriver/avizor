// Package aging finds the issues Avizor's decisions filed that drew no interest, and says which to warn and which to
// close. Avizor files issues in anticipation of interest, so they start with none; an issue someone else files is a
// signal on its own and doesn't age. Avizor doesn't comment or close: it prints the comments and gh commands.
package aging

import (
	"cmp"
	"context"
	"fmt"
	"slices"
	"strconv"
	"strings"
	"sync"
	"time"

	"github.com/YakDriver/avizor/internal/config"
	"github.com/YakDriver/avizor/internal/github"
)

// Stages.
const (
	// Waiting: no interest, younger than the warning age.
	Waiting = "waiting"
	// Warn: no interest, older than the warning age, and not warned.
	Warn = "warn"
	// Warned: warned, and not yet old enough to close or not warned long enough ago.
	Warned = "warned"
	// Close: no interest, older than the close age, and warned at least the minimum notice ago.
	Close = "close"
	// Saved: has interest, with on_interest = "keep".
	Saved = "saved"
	// Skipped: closed, or filed by someone other than the authors. Listed only with --all.
	Skipped = "skipped"
)

// Shown reports whether a stage needs an action.
func Shown(stage string) bool { return stage == Warn || stage == Close }

// Markers identify the aging comments, whoever posts them, so they don't count as interest.
const (
	WarningMarker = "<!-- avizor:aging-warning -->"
	CloseMarker   = "<!-- avizor:aging-close -->"
)

// Activity is a sign of interest: a reaction, a comment, or a PR that references the issue.
type Activity struct {
	Kind string    `json:"kind"`
	By   string    `json:"by"`
	At   time.Time `json:"at"`
	// What is the reaction type, or the PR's number and title.
	What string `json:"what,omitempty"`
	URL  string `json:"url,omitempty"`
}

// Facts are what aging needs to know about an issue.
type Facts struct {
	Number int
	Title  string
	URL    string
	Author string
	State  string
	// PR is set for a pull request, which doesn't age.
	PR        bool
	CreatedAt time.Time
	// Interest is every sign of interest, oldest first, and Warnings the times of aging warnings.
	Interest []Activity
	Warnings []time.Time
}

// Result is an issue's stage, with what to do.
type Result struct {
	Number  int       `json:"number"`
	Title   string    `json:"title"`
	URL     string    `json:"url"`
	Author  string    `json:"author"`
	Items   []string  `json:"items"`
	Created time.Time `json:"created"`
	Stage   string    `json:"stage"`
	Basis   string    `json:"basis"`
	// Interest is the interest that saved the issue (the first) or, with reset, restarted its clock (the last).
	Interest *Activity `json:"interest,omitempty"`
	// Since is when the clock started: creation, or with reset, the last interest.
	Since    time.Time `json:"since"`
	WarnedAt time.Time `json:"warned_at,omitzero"`
	// Due is when the issue reaches its next stage, for waiting and warned issues.
	Due time.Time `json:"due,omitzero"`
	// Comment and GHArgs are the comment to post and the gh command that posts it, for warn and close.
	Comment string   `json:"comment,omitempty"`
	GHArgs  []string `json:"gh_args,omitempty"`
	// Fetched is whether GitHub was read for the issue. An issue younger than the warning age isn't.
	Fetched bool `json:"fetched"`
}

// Classify puts an issue in a stage at now.
func Classify(f Facts, a *config.Aging, repo string, now time.Time) Result {
	r := Result{Number: f.Number, Title: f.Title, URL: f.URL, Author: f.Author, Created: f.CreatedAt, Since: f.CreatedAt}
	if len(f.Interest) > 0 {
		if a.OnInterest == config.AgingKeep {
			first := f.Interest[0]
			r.Stage, r.Interest = Saved, &first
			r.Basis = "interest: " + describe(first)
			return r
		}
		last := f.Interest[len(f.Interest)-1]
		r.Interest = &last
		r.Since = maxTime(r.Since, last.At)
	}
	for _, w := range f.Warnings {
		if !w.Before(r.Since) {
			r.WarnedAt = w
			break
		}
	}
	since := "since it was opened " + day(r.Since)
	if r.Interest != nil {
		since = "since " + describe(*r.Interest)
	}
	age := now.Sub(r.Since)
	switch {
	case age < a.WarnAge:
		r.Stage, r.Due = Waiting, r.Since.Add(a.WarnAge)
		r.Basis = "no interest " + since + "; warn after " + day(r.Due)
	case r.WarnedAt.IsZero():
		r.Stage, r.Due = Warn, maxTime(r.Since.Add(a.CloseAge), now.Add(a.MinNoticeAge))
		r.Basis = "no interest " + since + ", and no warning"
		quiet := "no reactions or comments since it was opened"
		if r.Interest != nil {
			quiet = "no new reactions or comments since " + day(r.Since)
		}
		r.Comment = WarningMarker + "\nThis issue has had " + quiet + ". It will be closed for lack of interest after " + day(r.Due) + "." +
			keepOpen(a)
		r.GHArgs = []string{"issue", "comment", strconv.Itoa(f.Number), "--repo", repo, "--body", r.Comment}
	case age < a.CloseAge || now.Sub(r.WarnedAt) < a.MinNoticeAge:
		r.Stage, r.Due = Warned, maxTime(r.Since.Add(a.CloseAge), r.WarnedAt.Add(a.MinNoticeAge))
		r.Basis = "no interest " + since + "; warned " + day(r.WarnedAt) + "; close after " + day(r.Due)
	default:
		r.Stage = Close
		r.Basis = "no interest " + since + "; warned " + day(r.WarnedAt)
		r.Comment = CloseMarker + "\nClosed for lack of interest."
		r.GHArgs = []string{"issue", "close", strconv.Itoa(f.Number), "--repo", repo, "--reason", "not planned", "--comment", r.Comment}
	}
	return r
}

// emoji are the reaction types' emoji.
var emoji = map[string]string{"+1": "👍", "-1": "👎", "laugh": "😄", "confused": "😕", "heart": "❤️", "hooray": "🎉", "rocket": "🚀", "eyes": "👀"}

// keepOpen tells readers what keeps the issue open, from the configured interest, or "" if nothing does.
func keepOpen(a *config.Aging) string {
	var ways []string
	for _, k := range a.Interest {
		switch k {
		case "reaction":
			if len(a.Reactions) == 0 {
				continue
			}
			e := emoji[a.Reactions[0]]
			if slices.Contains(a.Reactions, "+1") {
				e = emoji["+1"]
			}
			ways = append(ways, "react with "+e)
		case "comment":
			ways = append(ways, "comment")
		case "pr":
			ways = append(ways, "open a PR that references it")
		}
	}
	switch len(ways) {
	case 0:
		return ""
	case 1:
		return " To keep it open, " + ways[0] + "."
	case 2:
		return " To keep it open, " + ways[0] + " or " + ways[1] + "."
	}
	return " To keep it open, " + strings.Join(ways[:len(ways)-1], ", ") + ", or " + ways[len(ways)-1] + "."
}

func describe(a Activity) string {
	s := a.Kind + " by " + a.By + " " + day(a.At)
	if a.What != "" {
		s = a.Kind + " " + a.What + " by " + a.By + " " + day(a.At)
	}
	return s
}

func day(t time.Time) string { return t.UTC().Format(time.DateOnly) }

func maxTime(a, b time.Time) time.Time {
	if b.After(a) {
		return b
	}
	return a
}

// Source reads an issue and its activity from GitHub.
type Source interface {
	Issue(ctx context.Context, number int) (*github.Issue, error)
	IssueReactions(ctx context.Context, number int) ([]github.Reaction, error)
	CommentReactions(ctx context.Context, id int64) ([]github.Reaction, error)
	Timeline(ctx context.Context, number int) ([]github.TimelineEvent, error)
}

// Repo is a Source for one repository.
type Repo struct {
	Client *github.Client
	Name   string
}

func (r Repo) Issue(ctx context.Context, n int) (*github.Issue, error) {
	return r.Client.GetIssue(ctx, r.Name, n)
}

func (r Repo) IssueReactions(ctx context.Context, n int) ([]github.Reaction, error) {
	return r.Client.IssueReactions(ctx, r.Name, n)
}

func (r Repo) CommentReactions(ctx context.Context, id int64) ([]github.Reaction, error) {
	return r.Client.CommentReactions(ctx, r.Name, id)
}

func (r Repo) Timeline(ctx context.Context, n int) ([]github.TimelineEvent, error) {
	return r.Client.Timeline(ctx, r.Name, n)
}

// Read gets an issue's facts from GitHub. Interest is activity by anyone but the issue's author, bots, and the ignored
// logins: reactions of
// the configured types (on the issue, or on an aging warning, which asks for them), comments that aren't aging
// comments, and PRs that reference the issue. A PR counts whoever opened it, the author included, since it's work on
// the issue. Ignored logins' PRs count too. Calls for reactions are skipped when the counts are zero.
func Read(ctx context.Context, src Source, number int, a *config.Aging) (Facts, error) {
	is, err := src.Issue(ctx, number)
	if err != nil {
		return Facts{}, err
	}
	f := Facts{Number: is.Number, Title: is.Title, URL: is.HTMLURL, Author: is.User.Login, State: is.State, PR: is.PullRequest != nil, CreatedAt: is.CreatedAt}
	if is.State != "open" || f.PR {
		return f, nil
	}
	other := func(u *github.User) bool {
		return u != nil && !u.Bot() && !strings.EqualFold(u.Login, is.User.Login) &&
			!slices.ContainsFunc(a.Ignore, func(l string) bool { return strings.EqualFold(l, u.Login) })
	}
	wants := func(kind string) bool { return slices.Contains(a.Interest, kind) }
	reactions := func(rs []github.Reaction, url string) {
		for _, r := range rs {
			if other(&r.User) && slices.Contains(a.Reactions, r.Content) {
				f.Interest = append(f.Interest, Activity{Kind: "reaction", By: r.User.Login, At: r.CreatedAt, What: r.Content, URL: url})
			}
		}
	}
	if wants("reaction") && is.Reactions != nil && is.Reactions.TotalCount > 0 {
		rs, err := src.IssueReactions(ctx, number)
		if err != nil {
			return f, err
		}
		reactions(rs, is.HTMLURL)
	}
	evs, err := src.Timeline(ctx, number)
	if err != nil {
		return f, err
	}
	for _, e := range evs {
		switch e.Event {
		case "commented":
			aging := strings.Contains(e.Body, WarningMarker) || strings.Contains(e.Body, CloseMarker)
			if strings.Contains(e.Body, WarningMarker) {
				f.Warnings = append(f.Warnings, e.CreatedAt)
				if wants("reaction") && e.Reactions != nil && e.Reactions.TotalCount > 0 {
					rs, err := src.CommentReactions(ctx, e.ID)
					if err != nil {
						return f, err
					}
					reactions(rs, e.HTMLURL)
				}
			}
			if wants("comment") && !aging && other(e.User) {
				f.Interest = append(f.Interest, Activity{Kind: "comment", By: e.User.Login, At: e.CreatedAt, URL: e.HTMLURL})
			}
		case "cross-referenced":
			if !wants("pr") || e.Source == nil || e.Source.Issue == nil || e.Source.Issue.PullRequest == nil || e.Source.Issue.User.Bot() {
				continue
			}
			pr := e.Source.Issue
			f.Interest = append(f.Interest, Activity{Kind: "pr", By: pr.User.Login, At: e.CreatedAt, What: fmt.Sprintf("#%d", pr.Number), URL: pr.HTMLURL})
		}
	}
	slices.SortStableFunc(f.Interest, func(x, y Activity) int { return x.At.Compare(y.At) })
	slices.SortFunc(f.Warnings, func(x, y time.Time) int { return x.Compare(y) })
	return f, nil
}

// Known is what the index knows about an issue, to skip reading GitHub for issues too young to warn. Nil means
// unknown.
type Known struct {
	Kind, Author, State, Title, URL string
	CreatedAt                       time.Time
}

// Options configure Run.
type Options struct {
	Aging *config.Aging
	Repo  string
	// Authors are the logins whose issues age, compared case-insensitively.
	Authors []string
	Now     time.Time
	Jobs    int
	// Index looks up an issue in the index, or returns nil.
	Index func(ctx context.Context, number int) (*Known, error)
}

// Run classifies the issues, by number, with the items whose decisions filed them. Issues the index knows as
// another author's, a PR, or too young to warn aren't read from GitHub. Results are in number order.
func Run(ctx context.Context, src Source, issues map[int][]string, opts Options) ([]Result, error) {
	nums := slices.Sorted(func(yield func(int) bool) {
		for n := range issues {
			if !yield(n) {
				return
			}
		}
	})
	out := make([]Result, len(nums))
	errs := make([]error, len(nums))
	jobs := make(chan int)
	var wg sync.WaitGroup
	for range max(opts.Jobs, 1) {
		wg.Go(func() {
			for i := range jobs {
				out[i], errs[i] = one(ctx, src, nums[i], opts)
				out[i].Items = issues[nums[i]]
			}
		})
	}
	for i := range nums {
		jobs <- i
	}
	close(jobs)
	wg.Wait()
	for i, err := range errs {
		if err != nil {
			return nil, fmt.Errorf("#%d: %w", nums[i], err)
		}
	}
	return out, nil
}

func one(ctx context.Context, src Source, n int, opts Options) (Result, error) {
	authored := func(login string) bool {
		return slices.ContainsFunc(opts.Authors, func(a string) bool { return strings.EqualFold(a, login) })
	}
	skip := func(r Result, why string) Result {
		r.Stage, r.Basis = Skipped, why
		return r
	}
	if opts.Index != nil {
		k, err := opts.Index(ctx, n)
		if err != nil {
			return Result{}, err
		}
		if k != nil {
			r := Result{Number: n, Title: k.Title, URL: k.URL, Author: k.Author, Created: k.CreatedAt, Since: k.CreatedAt}
			switch {
			case k.Kind != "issue":
				return skip(r, "a pull request"), nil
			case !authored(k.Author):
				return skip(r, "filed by "+k.Author), nil
			case k.State == "open" && opts.Now.Sub(k.CreatedAt) < opts.Aging.WarnAge:
				r.Stage, r.Due = Waiting, k.CreatedAt.Add(opts.Aging.WarnAge)
				r.Basis = "younger than " + opts.Aging.Warn + " (from the index); warn after " + day(r.Due) + " if no interest"
				return r, nil
			}
		}
	}
	f, err := Read(ctx, src, n, opts.Aging)
	if err != nil {
		return Result{}, err
	}
	base := Result{Number: n, Title: f.Title, URL: f.URL, Author: f.Author, Created: f.CreatedAt, Since: f.CreatedAt, Fetched: true}
	switch {
	case f.Number != n || f.URL != "" && !strings.HasPrefix(strings.ToLower(f.URL), strings.ToLower("https://github.com/"+opts.Repo+"/issues/")):
		// GitHub follows a transferred issue to its new repository and number, which commands for this repository
		// would get wrong.
		return skip(base, "transferred to "+cmp.Or(f.URL, fmt.Sprintf("#%d", f.Number))), nil
	case f.PR:
		return skip(base, "a pull request"), nil
	case f.State != "open":
		return skip(base, cmp.Or(f.State, "not open")), nil
	case !authored(f.Author):
		return skip(base, "filed by "+f.Author), nil
	}
	r := Classify(f, opts.Aging, opts.Repo, opts.Now)
	r.Fetched = true
	return r, nil
}
