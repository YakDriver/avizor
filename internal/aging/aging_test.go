package aging

import (
	"context"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/YakDriver/avizor/internal/config"
	"github.com/YakDriver/avizor/internal/github"
)

const daysH = 24 * time.Hour

func agingConfig(mode string) *config.Aging {
	return &config.Aging{Warn: "180d", Close: "270d", WarnAge: 180 * daysH, CloseAge: 270 * daysH, MinNoticeAge: 30 * daysH,
		Interest: config.DefaultAgingInterest, Reactions: config.DefaultAgingReactions, OnInterest: mode}
}

var created = time.Date(2026, 1, 1, 0, 0, 0, 0, time.UTC)

func at(days int) time.Time { return created.Add(time.Duration(days) * daysH) }

func TestClassify(t *testing.T) {
	t.Parallel()

	thumbs := Activity{Kind: "reaction", By: "fan", At: at(200), What: "+1"}
	for name, tc := range map[string]struct {
		f     Facts
		mode  string
		now   time.Time
		stage string
		due   time.Time
	}{
		"young":              {Facts{}, config.AgingKeep, at(100), Waiting, at(180)},
		"old":                {Facts{}, config.AgingKeep, at(181), Warn, at(270)},
		"late run":           {Facts{}, config.AgingKeep, at(260), Warn, at(290)},
		"warned":             {Facts{Warnings: []time.Time{at(181)}}, config.AgingKeep, at(240), Warned, at(270)},
		"warned late":        {Facts{Warnings: []time.Time{at(260)}}, config.AgingKeep, at(275), Warned, at(290)},
		"close":              {Facts{Warnings: []time.Time{at(181)}}, config.AgingKeep, at(271), Close, time.Time{}},
		"saved":              {Facts{Interest: []Activity{thumbs}, Warnings: []time.Time{at(181)}}, config.AgingKeep, at(400), Saved, time.Time{}},
		"reset waits":        {Facts{Interest: []Activity{thumbs}, Warnings: []time.Time{at(181)}}, config.AgingReset, at(300), Waiting, at(380)},
		"reset needs a warn": {Facts{Interest: []Activity{thumbs}, Warnings: []time.Time{at(181)}}, config.AgingReset, at(381), Warn, at(470)},
	} {
		tc.f.Number, tc.f.CreatedAt = 7, created
		r := Classify(tc.f, agingConfig(tc.mode), "o/r", tc.now)
		if r.Stage != tc.stage || !r.Due.Equal(tc.due) {
			t.Errorf("%s: stage %s due %s (%s), want %s due %s", name, r.Stage, day(r.Due), r.Basis, tc.stage, day(tc.due))
		}
		switch r.Stage {
		case Warn:
			if !strings.HasPrefix(r.Comment, WarningMarker+"\n") || !strings.Contains(r.Comment, "after "+day(tc.due)) || r.GHArgs[1] != "comment" {
				t.Errorf("%s: comment %q, args %q", name, r.Comment, r.GHArgs)
			}
		case Close:
			want := []string{"issue", "close", "7", "--repo", "o/r", "--reason", "not planned", "--comment", CloseMarker + "\nClosed for lack of interest."}
			if strings.Join(r.GHArgs, "|") != strings.Join(want, "|") {
				t.Errorf("%s: args %q", name, r.GHArgs)
			}
		default:
			if r.GHArgs != nil {
				t.Errorf("%s: args %q, want none", name, r.GHArgs)
			}
		}
	}
}

type fakeSource struct {
	issues    map[int]*github.Issue
	reactions map[int][]github.Reaction
	comment   map[int64][]github.Reaction
	timeline  map[int][]github.TimelineEvent
	mu        sync.Mutex
	calls     []string
}

func (f *fakeSource) call(c string) {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.calls = append(f.calls, c)
}

func (f *fakeSource) Issue(_ context.Context, n int) (*github.Issue, error) {
	f.call("issue")
	return f.issues[n], nil
}

func (f *fakeSource) IssueReactions(_ context.Context, n int) ([]github.Reaction, error) {
	f.call("reactions")
	return f.reactions[n], nil
}

func (f *fakeSource) CommentReactions(_ context.Context, id int64) ([]github.Reaction, error) {
	f.call("comment reactions")
	return f.comment[id], nil
}

func (f *fakeSource) Timeline(_ context.Context, n int) ([]github.TimelineEvent, error) {
	f.call("timeline")
	return f.timeline[n], nil
}

func TestKeepOpen(t *testing.T) {
	t.Parallel()

	for _, tc := range []struct {
		interest, reactions []string
		want                string
	}{
		{config.DefaultAgingInterest, config.DefaultAgingReactions, " To keep it open, react with 👍, comment, or open a PR that references it."},
		{[]string{"pr"}, config.DefaultAgingReactions, " To keep it open, open a PR that references it."},
		{[]string{"reaction", "comment"}, []string{"heart"}, " To keep it open, react with ❤️ or comment."},
		{[]string{}, nil, ""},
	} {
		a := agingConfig(config.AgingKeep)
		a.Interest, a.Reactions = tc.interest, tc.reactions
		if got := keepOpen(a); got != tc.want {
			t.Errorf("keepOpen(%q, %q) = %q, want %q", tc.interest, tc.reactions, got, tc.want)
		}
	}
}

func TestRead(t *testing.T) {
	t.Parallel()

	author := github.User{Login: "YakDriver", Type: "User"}
	fan := github.User{Login: "fan", Type: "User"}
	bot := github.User{Login: "github-actions[bot]", Type: "Bot"}
	pr := &github.Issue{Number: 9, User: author, PullRequest: &struct {
		MergedAt *time.Time `json:"merged_at"`
	}{}}
	src := &fakeSource{
		issues: map[int]*github.Issue{
			1: {Number: 1, State: "open", User: author, CreatedAt: created, Reactions: &github.ReactionSummary{TotalCount: 3}},
			2: {Number: 2, State: "open", User: author, CreatedAt: created, Reactions: &github.ReactionSummary{}},
		},
		reactions: map[int][]github.Reaction{1: {
			{Content: "+1", User: author, CreatedAt: at(1)},
			{Content: "-1", User: fan, CreatedAt: at(2)},
			{Content: "+1", User: bot, CreatedAt: at(3)},
		}},
		comment: map[int64][]github.Reaction{50: {{Content: "+1", User: fan, CreatedAt: at(190)}}},
		timeline: map[int][]github.TimelineEvent{
			1: {
				{Event: "commented", User: &bot, Body: "Community note", CreatedAt: at(0)},
				{Event: "commented", User: &author, Body: "Related: link", CreatedAt: at(5)},
				{Event: "commented", User: &fan, Body: WarningMarker + "\nThis issue...", CreatedAt: at(181)},
				{Event: "labeled", Actor: &fan, CreatedAt: at(6)},
			},
			2: {
				{Event: "commented", ID: 50, User: &author, Body: WarningMarker + "\nThis issue...", CreatedAt: at(181), Reactions: &github.ReactionSummary{TotalCount: 1}},
				{Event: "commented", User: &fan, Body: "I need this", CreatedAt: at(185)},
				{Event: "cross-referenced", Actor: &author, CreatedAt: at(186), Source: &struct {
					Type  string        `json:"type"`
					Issue *github.Issue `json:"issue"`
				}{Type: "issue", Issue: pr}},
			},
		},
	}
	f, err := Read(context.Background(), src, 1, agingConfig(config.AgingKeep))
	if err != nil {
		t.Fatal(err)
	}
	if len(f.Interest) != 0 || len(f.Warnings) != 1 {
		t.Errorf("#1: interest %+v, warnings %v; the author, a 👎, bots, and the warning don't count", f.Interest, f.Warnings)
	}
	src.calls = nil
	f, err = Read(context.Background(), src, 2, agingConfig(config.AgingKeep))
	if err != nil {
		t.Fatal(err)
	}
	var kinds []string
	for _, a := range f.Interest {
		kinds = append(kinds, a.Kind+" "+a.By)
	}
	if strings.Join(kinds, ", ") != "comment fan, pr YakDriver, reaction fan" {
		t.Errorf("#2: interest %q", kinds)
	}
	if strings.Join(src.calls, ", ") != "issue, timeline, comment reactions" {
		t.Errorf("#2: calls %q; no issue reactions call with zero reactions", src.calls)
	}
	a := agingConfig(config.AgingKeep)
	a.Ignore = []string{"FAN"}
	if f, _ = Read(context.Background(), src, 2, a); len(f.Interest) != 1 || f.Interest[0].Kind != "pr" {
		t.Errorf("ignoring fan: interest %+v, want only the PR", f.Interest)
	}
	a = agingConfig(config.AgingKeep)
	a.Interest = []string{"reaction"}
	if f, _ = Read(context.Background(), src, 2, a); len(f.Interest) != 1 || f.Interest[0].Kind != "reaction" {
		t.Errorf("reactions only: interest %+v", f.Interest)
	}
}

func TestRun(t *testing.T) {
	t.Parallel()

	author := github.User{Login: "YakDriver"}
	src := &fakeSource{issues: map[int]*github.Issue{
		3:  {Number: 3, State: "open", User: author, CreatedAt: created},
		4:  {Number: 4, State: "closed", User: author, CreatedAt: created},
		6:  {Number: 6, State: "open", User: github.User{Login: "someone"}, CreatedAt: created},
		10: {Number: 19, State: "open", User: author, CreatedAt: created, HTMLURL: "https://github.com/o/other/issues/19"},
		11: {Number: 11, State: "open", User: author, CreatedAt: created, HTMLURL: "https://github.com/o/other/issues/11"},
		8: {Number: 8, State: "open", User: author, CreatedAt: created, PullRequest: &struct {
			MergedAt *time.Time `json:"merged_at"`
		}{}},
	}}
	index := func(_ context.Context, n int) (*Known, error) {
		switch n {
		case 5:
			return &Known{Kind: "issue", Author: "yakdriver", State: "open", CreatedAt: at(250)}, nil
		case 7:
			return &Known{Kind: "issue", Author: "ewbankkit", State: "open", CreatedAt: created}, nil
		}
		return nil, nil
	}
	got, err := Run(context.Background(), src, map[int][]string{3: {"a"}, 4: {"b"}, 5: {"c"}, 6: {"d"}, 7: {"e"}, 8: {"f"}, 10: {"g"}, 11: {"h"}},
		Options{Aging: agingConfig(config.AgingKeep), Repo: "o/r", Authors: []string{"YakDriver"}, Now: at(260), Jobs: 3, Index: index})
	if err != nil {
		t.Fatal(err)
	}
	var stages []string
	for _, r := range got {
		stages = append(stages, r.Stage+" "+r.Items[0])
	}
	if want := "warn a, skipped b, waiting c, skipped d, skipped e, skipped f, skipped g, skipped h"; strings.Join(stages, ", ") != want {
		t.Errorf("stages %q, want %q", stages, want)
	}
	if got[2].Fetched || got[4].Fetched {
		t.Error("issues the index rules out were read from GitHub")
	}
}
