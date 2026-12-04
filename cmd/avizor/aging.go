package main

import (
	"context"
	"flag"
	"fmt"
	"io"
	"slices"
	"strings"
	"time"

	"github.com/YakDriver/avizor/internal/aging"
	"github.com/YakDriver/avizor/internal/config"
	"github.com/YakDriver/avizor/internal/github"
)

// agingOrder sorts stages: the ones to act on first.
var agingOrder = []string{aging.Close, aging.Warn, aging.Warned, aging.Waiting, aging.Saved, aging.Skipped}

func cmdAging(ctx context.Context, args []string, stdout, stderr io.Writer) error {
	fs := flag.NewFlagSet("aging", flag.ContinueOnError)
	fs.SetOutput(stderr)
	var c common
	c.register(fs)
	all := fs.Bool("all", false, "show every stage, not just warn and close")
	stages := fs.String("stage", "", "comma-separated stages to show: "+strings.Join(agingOrder, ", "))
	atFlag := fs.String("at", "", "classify as of a date or RFC 3339 time instead of now, to preview")
	jobs := fs.Int("jobs", 4, "issues to read from GitHub at once")
	if _, err := parseInterspersed(fs, args); err != nil {
		return fmt.Errorf("%w: %v", errUsage, err)
	}
	now := time.Now().UTC()
	if *atFlag != "" {
		t, err := config.ParseSince(*atFlag, now)
		if err != nil {
			return fmt.Errorf("%w: --at: %v", errUsage, err)
		}
		now = t
	}
	var want []string
	if *stages != "" {
		want = strings.Split(*stages, ",")
		for _, s := range want {
			if !slices.Contains(agingOrder, s) {
				return fmt.Errorf("%w: --stage: unknown stage %q", errUsage, s)
			}
		}
	}

	t, idx, err := c.open()
	if err != nil {
		return err
	}
	defer idx.Close()
	ist, err := openItems(c.dir)
	if err != nil {
		return err
	}
	defer ist.Close()
	cur, err := ist.Current(ctx, t.Name)
	if err != nil {
		return err
	}
	issues := map[int][]string{}
	for _, d := range cur {
		if d.Decision != "created" {
			continue
		}
		for _, n := range d.Numbers() {
			issues[n] = append(issues[n], d.Item)
		}
	}
	for n := range issues {
		slices.Sort(issues[n])
	}

	gh, err := github.NewClient(ctx)
	if err != nil {
		return err
	}
	authors := t.Aging.Authors
	if len(authors) == 0 {
		login, err := gh.Login(ctx)
		if err != nil {
			return fmt.Errorf("finding the token's user for aging.authors: %w", err)
		}
		authors = []string{login}
	}
	results, err := aging.Run(ctx, aging.Repo{Client: gh, Name: t.Repo}, issues, aging.Options{
		Aging: t.Aging, Repo: t.Repo, Authors: authors, Now: now, Jobs: *jobs,
		Index: func(ctx context.Context, n int) (*aging.Known, error) {
			is, err := idx.Issue(ctx, n)
			if err != nil || is == nil {
				return nil, err
			}
			return &aging.Known{Kind: is.Kind, Author: is.Author, State: is.State, Title: is.Title, URL: is.URL, CreatedAt: is.CreatedAt}, nil
		},
	})
	if err != nil {
		return err
	}
	slices.SortStableFunc(results, func(a, b aging.Result) int {
		return slices.Index(agingOrder, a.Stage) - slices.Index(agingOrder, b.Stage)
	})
	counts := map[string]int{}
	fetched := 0
	shown := []aging.Result{}
	for _, r := range results {
		counts[r.Stage]++
		if r.Fetched {
			fetched++
		}
		if *all || slices.Contains(want, r.Stage) || want == nil && aging.Shown(r.Stage) {
			shown = append(shown, r)
		}
	}
	if c.format != "text" {
		return writeJSON(stdout, shown)
	}
	for _, r := range shown {
		fmt.Fprintf(stdout, "%-8s #%d  %s  %s\n", r.Stage, r.Number, r.Created.Format(time.DateOnly), r.Title)
		fmt.Fprintf(stdout, "          %s\n", r.Basis)
		if len(r.GHArgs) > 0 {
			fmt.Fprintf(stdout, "          gh %s\n", shellJoin(r.GHArgs))
		}
	}
	var parts []string
	for _, s := range agingOrder {
		if counts[s] > 0 {
			parts = append(parts, fmt.Sprintf("%s %d", s, counts[s]))
		}
	}
	fmt.Fprintf(stdout, "%d of %d issue(s) shown, as of %s; %s; %d read from GitHub (authors: %s; warn %s, close %s, min notice %s, on interest %s)\n",
		len(shown), len(results), now.Format(time.DateOnly), strings.Join(parts, ", "), fetched, strings.Join(authors, ", "),
		t.Aging.Warn, t.Aging.Close, t.Aging.MinNotice, t.Aging.OnInterest)
	return nil
}
