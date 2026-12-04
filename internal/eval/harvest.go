package eval

import (
	"cmp"
	"encoding/json"
	"fmt"
	"io"
	"regexp"
	"slices"
	"strconv"
	"strings"
	"time"

	"github.com/YakDriver/avizor/internal/index"
	"github.com/YakDriver/avizor/internal/items"
	"github.com/YakDriver/avizor/internal/reconcile"
)

// Harvested case kinds. They stay apart from hand-labeled kinds until someone reviews the cases.
const (
	HarvestCreated     = "harvest-created"
	HarvestDuplicate   = "harvest-duplicate"
	HarvestPostCovered = "harvest-post-covered"
	HarvestPostGap     = "harvest-post-gap"
	HarvestPostNoWork  = "harvest-post-no-work"
)

// filedLead is how long before the first filed issue a created decision's case reconciles, so the issue doesn't count.
const filedLead = time.Minute

// HarvestSource is what harvesting needs besides the decisions.
type HarvestSource struct {
	// Issue returns an issue or PR from the index as it was at a time (zero for now), or nil if the index doesn't
	// have it then.
	Issue func(number int, at time.Time) *index.Issue
	// Existing are the item IDs and post URLs the corpus already has cases for. They're left out. Post URLs match
	// with or without a trailing slash.
	Existing map[string]bool
	// Pulled reports whether an item or post is still pulled. A re-pull can remove an item, and a case for it would
	// error. Nil counts everything as pulled.
	Pulled func(id string) bool
}

// Skip is a decision harvesting left out, and why.
type Skip struct {
	Item   string `json:"item"`
	Reason string `json:"reason"`
}

// Harvest turns current decisions into proposed eval cases, for review before they go in a corpus:
//   - an item decided duplicate: the covering issue or PR expected with the confident category its state at the
//     decision gives, its others as same, and the state covered, as of the decision;
//   - an item decided created: nothing confident, and the queue state recorded with the decision, as of a minute
//     before the first filed issue;
//   - a post decided duplicate: covered, with work, expecting the covering issue, as of the decision;
//   - a post decided created: open, with work, as of a minute before the first filed issue;
//   - a post decided skipped: no work.
//
// Items decided skipped or deferred, and decisions with only comments, have no case kind and are skipped. Cases are
// sorted by name.
func Harvest(ds []items.Disposition, src HarvestSource) ([]Case, []Skip) {
	// Names come from the decisions in item order, so they don't depend on the caller's order.
	ds = slices.Clone(ds)
	slices.SortFunc(ds, func(a, b items.Disposition) int { return strings.Compare(a.Item, b.Item) })
	var cases []Case
	var skips []Skip
	skip := func(d items.Disposition, why string) { skips = append(skips, Skip{Item: d.Item, Reason: why}) }
	existing := map[string]bool{}
	for k := range src.Existing {
		existing[strings.TrimSuffix(k, "/")] = true
	}
	for _, d := range ds {
		if existing[strings.TrimSuffix(d.Item, "/")] {
			skip(d, "already in the corpus")
			continue
		}
		if src.Pulled != nil && !src.Pulled(d.Item) {
			skip(d, "no longer pulled")
			continue
		}
		post := strings.HasPrefix(d.Item, "https://")
		nums := d.Numbers()
		note := fmt.Sprintf("harvested from the %s decision of %s", d.Decision, d.DecidedAt.UTC().Format(time.DateOnly))
		switch {
		case d.Decision == items.DecisionDuplicate && len(nums) == 0:
			skip(d, "duplicate with only comments")
		case d.Decision == items.DecisionDuplicate:
			// The expected issue must be confident, in the category reconciliation gives it at the decision: retrieval
			// alone doesn't show coverage, and another candidate can make the state covered.
			var first *index.Issue
			missing := false
			for i, n := range nums {
				is := src.Issue(n, d.DecidedAt)
				missing = missing || is == nil
				if i == 0 {
					first = is
				}
			}
			if missing {
				skip(d, missingIndex)
				continue
			}
			cs := Case{AsOf: d.DecidedAt.UTC().Format(time.RFC3339), Expect: []Expect{{Number: nums[0], Category: confident(first)}},
				Same: nums[1:], State: "covered", Note: note + ": " + refs(nums)}
			if post {
				cs.Post, cs.Kind, cs.Work = d.Item, HarvestPostCovered, new(true)
			} else {
				cs.Item, cs.Kind, cs.Code = d.Item, HarvestDuplicate, true
			}
			cases = append(cases, cs)
		case d.Decision == items.DecisionCreated:
			at, ok := firstCreated(nums, src.Issue)
			if !ok {
				skip(d, missingIndex)
				continue
			}
			cs := Case{AsOf: at.Add(-filedLead).UTC().Format(time.RFC3339), Note: note + ": filed " + refs(nums)}
			if post {
				cs.Post, cs.Kind, cs.Work, cs.State = d.Item, HarvestPostGap, new(true), "open"
				cases = append(cases, cs)
				continue
			}
			state, recorded := createdState(d.Evidence)
			if state == "partial" && !coveredBefore(d.Evidence, at.Add(-filedLead), src.Issue) {
				// The evidence was recorded after filing, so its coverage may be the new issues, which the case's
				// as_of leaves out.
				skip(d, "partial only by issues filed for it; label by hand")
				continue
			}
			if state == "" {
				// Filed though Avizor saw it as covered or without code work: label by hand.
				skip(d, "created with recorded state "+cmp.Or(recorded, "none")+"; label by hand")
				continue
			}
			cs.Item, cs.Kind, cs.Code, cs.State = d.Item, HarvestCreated, true, state
			if state != "partial" {
				cs.Unmatched = new(true)
			}
			cases = append(cases, cs)
		case d.Decision == items.DecisionSkipped && post:
			cases = append(cases, Case{Post: d.Item, Kind: HarvestPostNoWork, Work: new(false), Note: cmp.Or(d.Reason, note),
				AsOf: d.DecidedAt.UTC().Format(time.RFC3339)})
		default:
			skip(d, "no case kind for an item decided "+d.Decision)
		}
	}
	used := map[string]bool{}
	for i := range cases {
		base := caseName(cases[i])
		name := base
		for n := 2; used[name]; n++ {
			name = fmt.Sprintf("%s-%d", base, n)
		}
		used[name] = true
		cases[i].Name = name
	}
	slices.SortFunc(cases, func(a, b Case) int { return strings.Compare(a.Name, b.Name) })
	slices.SortFunc(skips, func(a, b Skip) int {
		return cmp.Or(strings.Compare(a.Reason, b.Reason), strings.Compare(a.Item, b.Item))
	})
	return cases, skips
}

// createdState is the case state for an item decided created, from the queue state its decision recorded, and the
// recorded state. Gap and pending are gap, since the eval accepts pending for gap and pending turns into gap once the
// target has the SDK version. Covered and no_code have no case state: a person filed despite them, which needs a
// look.
func createdState(evidence json.RawMessage) (string, string) {
	var ev struct {
		State string `json:"state"`
	}
	if len(evidence) == 0 || json.Unmarshal(evidence, &ev) != nil {
		return "", ""
	}
	switch ev.State {
	case "gap", "pending":
		return "gap", ev.State
	case "partial", "new_service", "unimplemented":
		return ev.State, ev.State
	}
	return "", ev.State
}

// coveredBefore reports whether a decision's recorded covering candidates include an issue or PR that existed at
// cutoff. Code candidates count, since the case searches the checkout as it is now.
func coveredBefore(evidence json.RawMessage, cutoff time.Time, issue func(int, time.Time) *index.Issue) bool {
	var ev struct {
		Covering []struct {
			Number int    `json:"number"`
			Path   string `json:"path"`
		} `json:"covering"`
	}
	if json.Unmarshal(evidence, &ev) != nil {
		return false
	}
	for _, c := range ev.Covering {
		if c.Path != "" || c.Number != 0 && issue(c.Number, cutoff) != nil {
			return true
		}
	}
	return false
}

// missingIndex is the skip reason for a decision naming an issue the index doesn't have.
const missingIndex = "issues aren't in the index; run `avizor sync`"

// confident is the category reconciliation gives an issue or PR with a strong signal, from its state.
func confident(is *index.Issue) string {
	switch {
	case is.Kind == index.KindPR && is.Merged:
		return reconcile.CategoryImplemented
	case is.State == "open":
		return reconcile.CategoryTracked
	}
	return reconcile.CategoryConsidered
}

func firstCreated(nums []int, issue func(int, time.Time) *index.Issue) (time.Time, bool) {
	var first time.Time
	for _, n := range nums {
		is := issue(n, time.Time{})
		if is == nil {
			return time.Time{}, false
		}
		if first.IsZero() || is.CreatedAt.Before(first) {
			first = is.CreatedAt
		}
	}
	return first, !first.IsZero()
}

func refs(nums []int) string {
	out := make([]string, len(nums))
	for i, n := range nums {
		out[i] = "#" + strconv.Itoa(n)
	}
	return strings.Join(out, ", ")
}

//go:fix inline
var nonName = regexp.MustCompile(`[^a-z0-9]+`)

// caseName is a case's name: its kind, then the item's service and release date (fsx-2026-11-20), or the post's last
// path segment, cut to 40 characters.
func caseName(cs Case) string {
	var rest string
	if cs.Item != "" {
		parts := strings.Split(cs.Item, "/")
		rest = strings.Join(parts[1:], "-")
		rest = strings.Replace(rest, "release-", "", 1)
	} else {
		segs := strings.Split(strings.Trim(cs.Post, "/"), "/")
		rest = segs[len(segs)-1]
	}
	rest = strings.Trim(nonName.ReplaceAllString(strings.ToLower(rest), "-"), "-")
	if len(rest) > 40 {
		rest = strings.TrimRight(rest[:40], "-")
	}
	return cs.Kind + "-" + rest
}

// WriteCases writes cases as corpus HCL.
func WriteCases(w io.Writer, cases []Case) error {
	var b strings.Builder
	for i, cs := range cases {
		if i > 0 {
			b.WriteString("\n")
		}
		fmt.Fprintf(&b, "case %s {\n", hclString(cs.Name))
		attr := func(k, v string) { fmt.Fprintf(&b, "  %-9s = %s\n", k, v) }
		if cs.Item != "" {
			attr("item", hclString(cs.Item))
		}
		if cs.Post != "" {
			attr("post", hclString(cs.Post))
		}
		if cs.AsOf != "" {
			attr("as_of", hclString(cs.AsOf))
		}
		if cs.Code {
			attr("code", "true")
		}
		attr("kind", hclString(cs.Kind))
		if cs.Note != "" {
			attr("note", hclString(cs.Note))
		}
		if cs.State != "" {
			attr("state", hclString(cs.State))
		}
		if cs.Work != nil {
			attr("work", strconv.FormatBool(*cs.Work))
		}
		if cs.Unmatched != nil {
			attr("unmatched", strconv.FormatBool(*cs.Unmatched))
		}
		if len(cs.Same) > 0 {
			ns := make([]string, len(cs.Same))
			for j, n := range cs.Same {
				ns[j] = strconv.Itoa(n)
			}
			attr("same", "["+strings.Join(ns, ", ")+"]")
		}
		for _, e := range cs.Expect {
			fmt.Fprintf(&b, "  expect {\n    number   = %d\n", e.Number)
			if e.Category != "" {
				fmt.Fprintf(&b, "    category = %s\n", hclString(e.Category))
			}
			b.WriteString("  }\n")
		}
		b.WriteString("}\n")
	}
	_, err := io.WriteString(w, b.String())
	return err
}

// hclString quotes s as an HCL string, escaping template sequences.
func hclString(s string) string {
	q := strconv.Quote(s)
	return strings.NewReplacer("${", "$${", "%{", "%%{").Replace(q)
}
