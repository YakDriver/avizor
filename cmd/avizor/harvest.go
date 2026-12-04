package main

import (
	"cmp"
	"context"
	"flag"
	"fmt"
	"io"
	"slices"
	"strings"
	"time"

	avizor "github.com/YakDriver/avizor"
	"github.com/YakDriver/avizor/internal/config"
	"github.com/YakDriver/avizor/internal/eval"
	"github.com/YakDriver/avizor/internal/index"
	"github.com/YakDriver/avizor/internal/items"
)

func cmdHarvest(ctx context.Context, args []string, stdout, stderr io.Writer) error {
	fs := flag.NewFlagSet("harvest", flag.ContinueOnError)
	fs.SetOutput(stderr)
	var c common
	c.register(fs)
	sinceFlag := fs.String("since", "", "only decisions made at or after a date, RFC 3339 time, or age (30d)")
	corpusPath := fs.String("corpus", "", "corpus whose items and posts to leave out (default: the corpus built into avizor)")
	kinds := fs.String("kind", "", "comma-separated case kinds to propose: "+strings.Join(harvestKinds, ", "))
	if _, err := parseInterspersed(fs, args); err != nil {
		return fmt.Errorf("%w: %v", errUsage, err)
	}
	var since time.Time
	if *sinceFlag != "" {
		t, err := config.ParseSince(*sinceFlag, time.Now())
		if err != nil {
			return fmt.Errorf("%w: --since: %v", errUsage, err)
		}
		since = t
	}
	var want []string
	if *kinds != "" {
		want = strings.Split(*kinds, ",")
		for _, k := range want {
			if !slices.Contains(harvestKinds, k) {
				return fmt.Errorf("%w: --kind: unknown kind %q", errUsage, k)
			}
		}
	}

	var corpus *eval.Corpus
	var err error
	if *corpusPath == "" {
		corpus, err = eval.Parse(avizor.DefaultCorpusName, avizor.DefaultCorpus)
	} else {
		corpus, err = eval.Load(*corpusPath)
	}
	if err != nil {
		return err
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
	// The corpus's cases are labels for its target; another target's decisions aren't labeled by them.
	existing := map[string]bool{}
	if corpus.Target == t.Name {
		for _, cs := range corpus.Cases {
			existing[cmp.Or(cs.Item, cs.Post)] = true
		}
	}
	cur, err := ist.Current(ctx, t.Name)
	if err != nil {
		return err
	}
	var ds []items.Disposition
	for _, d := range cur {
		if !d.DecidedAt.Before(since) {
			ds = append(ds, d)
		}
	}
	var lookupErr error
	cases, skips := eval.Harvest(ds, eval.HarvestSource{
		Existing: existing,
		Pulled: func(id string) bool {
			if strings.HasPrefix(id, "https://") {
				p, err := ist.Post(ctx, id)
				if err != nil {
					lookupErr = err
				}
				return p != nil
			}
			r, err := ist.Get(ctx, id)
			if err != nil {
				lookupErr = err
			}
			return r != nil
		},
		Issue: func(n int, at time.Time) *index.Issue {
			st := idx
			if !at.IsZero() {
				st = idx.AsOf(at)
			}
			is, err := st.Issue(ctx, n)
			if err != nil {
				lookupErr = err
			}
			return is
		},
	})
	if lookupErr != nil {
		return lookupErr
	}
	if want != nil {
		cases = slices.DeleteFunc(cases, func(cs eval.Case) bool { return !slices.Contains(want, cs.Kind) })
	}
	if c.format != "text" {
		return writeJSON(stdout, struct {
			Cases   []eval.Case `json:"cases"`
			Skipped []eval.Skip `json:"skipped"`
		}{nonNil(cases), nonNil(skips)})
	}
	fmt.Fprintf(stdout, "# Proposed by `avizor harvest` from %d decision(s) for %s. Review each case before adding it.\n\n", len(ds), t.Name)
	if err := eval.WriteCases(stdout, cases); err != nil {
		return err
	}
	counts := map[string]int{}
	for _, cs := range cases {
		counts[cs.Kind]++
	}
	var parts []string
	for _, k := range harvestKinds {
		if counts[k] > 0 {
			parts = append(parts, fmt.Sprintf("%s %d", k, counts[k]))
		}
	}
	why := map[string]int{}
	for _, s := range skips {
		why[s.Reason]++
	}
	var skipped []string
	for _, r := range slices.Sorted(func(yield func(string) bool) {
		for r := range why {
			if !yield(r) {
				return
			}
		}
	}) {
		skipped = append(skipped, fmt.Sprintf("%s %d", r, why[r]))
	}
	fmt.Fprintf(stderr, "harvest: %d case(s): %s; skipped %d: %s\n", len(cases), strings.Join(parts, ", "), len(skips), strings.Join(skipped, "; "))
	return nil
}

var harvestKinds = []string{eval.HarvestDuplicate, eval.HarvestCreated, eval.HarvestPostCovered, eval.HarvestPostGap, eval.HarvestPostNoWork}

func nonNil[T any](s []T) []T {
	if s == nil {
		return []T{}
	}
	return s
}
