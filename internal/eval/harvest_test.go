package eval

import (
	"encoding/json"
	"strings"
	"testing"
	"time"

	"github.com/YakDriver/avizor/internal/index"
	"github.com/YakDriver/avizor/internal/items"
)

func TestHarvest(t *testing.T) {
	t.Parallel()

	decided := time.Date(2026, 11, 20, 15, 0, 0, 0, time.UTC)
	filed := time.Date(2026, 11, 20, 14, 30, 0, 0, time.UTC)
	ev := func(state string) json.RawMessage { return json.RawMessage(`{"state":"` + state + `"}`) }
	ds := []items.Disposition{
		{Item: "aws-sdk-go-v2/fsx/release-2026-11-20", Decision: items.DecisionCreated, Number: 51586, DecidedAt: decided, Evidence: ev("pending")},
		{Item: "aws-sdk-go-v2/rds/release-2026-12-01.2", Decision: items.DecisionCreated, Number: 10, Also: []int{11}, DecidedAt: decided,
			Evidence: json.RawMessage(`{"state":"partial","covering":[{"category":"already_tracked","number":8}]}`)},
		{Item: "aws-sdk-go-v2/redshift/release-2026-12-01", Decision: items.DecisionCreated, Number: 10, DecidedAt: decided,
			Evidence: json.RawMessage(`{"state":"partial","covering":[{"category":"already_tracked","number":10}]}`)},
		{Item: "aws-sdk-go-v2/ecs/release-2026-11-16", Decision: items.DecisionDuplicate, Number: 50573, Also: []int{50896}, DecidedAt: decided},
		{Item: "aws-sdk-go-v2/s3/release-2026-11-01", Decision: items.DecisionCreated, Number: 12, DecidedAt: decided, Evidence: ev("covered")},
		{Item: "aws-sdk-go-v2/glue/release-2026-11-01", Decision: items.DecisionCreated, Number: 99, DecidedAt: decided, Evidence: ev("gap")},
		{Item: "aws-sdk-go-v2/kms/release-2026-11-01", Decision: items.DecisionSkipped, DecidedAt: decided},
		{Item: "aws-sdk-go-v2/eks/release-2026-11-01", Decision: items.DecisionDuplicate, DecidedAt: decided},
		{Item: "aws-sdk-go-v2/gone/release-2026-11-01", Decision: items.DecisionDuplicate, Number: 5, DecidedAt: decided},
		{Item: "aws-sdk-go-v2/vpc/release-2026-11-01", Decision: items.DecisionDuplicate, Number: 50573, Also: []int{404}, DecidedAt: decided},
		{Item: "https://aws.amazon.com/blogs/aws/widgets/", Decision: items.DecisionSkipped, DecidedAt: decided},
		{Item: "https://aws.amazon.com/blogs/aws/seen/", Decision: items.DecisionSkipped, DecidedAt: decided},
		{Item: "https://aws.amazon.com/blogs/news/widgets/", Decision: items.DecisionSkipped, DecidedAt: decided},
		{Item: "https://aws.amazon.com/blogs/aws/widgets-2/", Decision: items.DecisionSkipped, DecidedAt: decided},
		{Item: "aws-sdk-go-v2/old/release-2026-11-01", Decision: items.DecisionDuplicate, Number: 5, DecidedAt: decided},
		{Item: "https://aws.amazon.com/blogs/aws/widgets-launch/", Decision: items.DecisionDuplicate, Number: 7, DecidedAt: decided},
		{Item: "https://www.aboutamazon.com/news/aws/widgets", Decision: items.DecisionCreated, Number: 10, DecidedAt: decided},
		{Item: "https://aws.amazon.com/blogs/aws/weekly-roundup/", Decision: items.DecisionSkipped, Reason: "roundup with ${braces}", DecidedAt: decided},
	}
	created := map[int]time.Time{8: filed.Add(-48 * time.Hour), 51586: filed, 10: filed, 11: filed.Add(-time.Hour), 12: filed, 50573: filed, 50896: filed, 7: filed}
	issue := func(n int, at time.Time) *index.Issue {
		t, ok := created[n]
		if !ok || !at.IsZero() && t.After(at) {
			return nil
		}
		return &index.Issue{Number: n, Kind: "issue", State: "open", CreatedAt: t}
	}
	cases, skips := Harvest(ds, HarvestSource{
		Issue:    issue,
		Existing: map[string]bool{"aws-sdk-go-v2/old/release-2026-11-01": true, "https://aws.amazon.com/blogs/aws/seen": true},
		Pulled:   func(id string) bool { return !strings.Contains(id, "/gone/") },
	})
	var got []string
	for _, cs := range cases {
		got = append(got, cs.Name+" "+cs.AsOf+" "+cs.State)
	}
	want := []string{
		"harvest-created-fsx-2026-11-20 2026-11-20T14:29:00Z gap",
		"harvest-created-rds-2026-12-01-2 2026-11-20T13:29:00Z partial",
		"harvest-duplicate-ecs-2026-11-16 2026-11-20T15:00:00Z covered",
		"harvest-post-covered-widgets-launch 2026-11-20T15:00:00Z covered",
		"harvest-post-gap-widgets 2026-11-20T14:29:00Z open",
		"harvest-post-no-work-weekly-roundup 2026-11-20T15:00:00Z ",
		"harvest-post-no-work-widgets 2026-11-20T15:00:00Z ",
		"harvest-post-no-work-widgets-2 2026-11-20T15:00:00Z ",
		"harvest-post-no-work-widgets-3 2026-11-20T15:00:00Z ",
	}
	if strings.Join(got, "\n") != strings.Join(want, "\n") {
		t.Errorf("cases =\n%s\nwant\n%s", strings.Join(got, "\n"), strings.Join(want, "\n"))
	}
	var why []string
	for _, s := range skips {
		why = append(why, s.Reason)
	}
	for _, w := range []string{"already in the corpus", "created with recorded state covered; label by hand", "duplicate with only comments",
		missingIndex, "no case kind for an item decided skipped", "no longer pulled", "partial only by issues filed for it; label by hand"} {
		if !strings.Contains(strings.Join(why, "\n"), w) {
			t.Errorf("skips %q lack %q", why, w)
		}
	}
	if n := strings.Count(strings.Join(why, "\n"), "already in the corpus"); n != 2 {
		t.Errorf("%d already in the corpus, want 2 (an item, and a post without its trailing slash)", n)
	}
	if cs := cases[0]; !cs.Code || cs.Unmatched == nil || !*cs.Unmatched {
		t.Errorf("created case = %+v, want code and unmatched", cs)
	}
	if cs := cases[1]; cs.Unmatched != nil {
		t.Errorf("partial case has unmatched")
	}
	if cs := cases[2]; len(cs.Expect) != 1 || cs.Expect[0].Number != 50573 || cs.Expect[0].Category != "already_tracked" || len(cs.Same) != 1 || cs.Same[0] != 50896 {
		t.Errorf("duplicate case = %+v", cs)
	}

	// The output parses as a corpus, and the notes survive quoting.
	var b strings.Builder
	b.WriteString("target = \"tfaws\"\n\n")
	if err := WriteCases(&b, cases); err != nil {
		t.Fatal(err)
	}
	c, err := Parse("harvest.hcl", []byte(b.String()))
	if err != nil {
		t.Fatalf("%v\n%s", err, b.String())
	}
	if len(c.Cases) != len(cases) || c.Cases[2].Expect[0].Category != "already_tracked" || c.Cases[5].Note != "roundup with ${braces}" || c.Cases[2].Same[0] != 50896 {
		t.Errorf("parsed = %+v", c.Cases)
	}
}
