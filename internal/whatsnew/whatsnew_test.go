package whatsnew

import (
	"context"
	"net/http"
	"net/http/httptest"
	"slices"
	"strings"
	"testing"
	"time"

	"github.com/YakDriver/avizor/internal/config"
)

func TestDefaultURL(t *testing.T) {
	t.Parallel()

	if DefaultURL != config.DefaultWhatsNewURL {
		t.Errorf("DefaultURL and config.DefaultWhatsNewURL differ")
	}
	if BlogsURL != config.DefaultBlogsURL {
		t.Errorf("BlogsURL and config.DefaultBlogsURL differ")
	}
}

func TestTokens(t *testing.T) {
	t.Parallel()

	got := Tokens(`<p>AWS KMS now tracks GetKeyLastUsage &amp; the S3 bucket</p>`)
	want := []string{"kms", "tracks", "get", "key", "last", "usage", "s3", "bucket"}
	if !slices.Equal(got, want) {
		t.Errorf("Tokens = %q, want %q", got, want)
	}
}

func TestRegionExpansion(t *testing.T) {
	t.Parallel()

	for h, want := range map[string]bool{
		"Amazon SNS now supports push notifications in four additional AWS Regions":  true,
		"Amazon EC2 G7 instances now available in additional regions":                true,
		"Agent Registry is now generally available in AWS GovCloud (US-West) Region": true,
		"AWS Quick apps are now available in Asia Pacific (Singapore)":               true,
		"AWS KMS now tracks last usage of all KMS keys":                              false,
		"Amazon EKS now supports Kubernetes version rollback":                        false,
	} {
		if got := RegionExpansion(h); got != want {
			t.Errorf("RegionExpansion(%q) = %v", h, got)
		}
	}
}

func TestMatch(t *testing.T) {
	t.Parallel()

	rel := time.Date(2026, 4, 27, 19, 0, 0, 0, time.UTC)
	as := []Announcement{
		{ID: "kms", URL: "u-kms", Headline: "AWS KMS now tracks last usage of all KMS keys", PostedAt: rel.Add(time.Hour),
			Body: "View the last cryptographic operation performed with your KMS keys."},
		{ID: "kms-region", URL: "u-region", Headline: "AWS KMS key last usage now available in additional AWS Regions", PostedAt: rel},
		{ID: "late", URL: "u-late", Headline: "AWS KMS adds key last usage reports", PostedAt: rel.Add(10 * 24 * time.Hour)},
		{ID: "eks", URL: "u-eks", Headline: "Amazon EKS now supports Kubernetes version rollback", PostedAt: rel},
		{ID: "s3", URL: "u-s3", Headline: "Amazon S3 adds annotations for objects", PostedAt: rel},
	}
	m := NewMatcher(as)
	if m.Len() != 4 {
		t.Errorf("Len = %d, want 4 (the region expansion is left out)", m.Len())
	}
	got := m.Match("KMS GetKeyLastUsage API provides the last cryptographic operation performed on KMS keys.", "KMS", rel)
	if got == nil || got.Announcement.ID != "kms" || got.Score < DefaultMinScore || !strings.Contains(got.Basis, "text similarity") {
		t.Fatalf("Match = %+v", got)
	}
	if got := m.Match("Adds support for Iceberg tables.", "Glue", rel); got != nil {
		t.Errorf("unrelated item matched %s", got.Announcement.ID)
	}
	// Outside the window, the only similar post is too late.
	if got := m.Match("KMS key last usage reports", "KMS", rel.Add(-30*24*time.Hour)); got != nil {
		t.Errorf("matched %s outside the window", got.Announcement.ID)
	}

	// A corpus of one post still matches it.
	one := NewMatcher(as[:1])
	if got := one.Match(as[0].Headline+" "+as[0].Body, "KMS", rel); got == nil || got.Announcement.ID != "kms" {
		t.Errorf("single-post match = %+v", got)
	}

	// Two equally good posts: no clear winner.
	twins := NewMatcher([]Announcement{
		{ID: "a", Headline: "Amazon EKS now supports version rollback", PostedAt: rel},
		{ID: "b", Headline: "Amazon EKS now supports version rollback", PostedAt: rel},
		{ID: "c", Headline: "Amazon S3 adds annotations", PostedAt: rel},
	})
	if got := twins.Match("EKS version rollback", "EKS", rel); got != nil {
		t.Errorf("ambiguous match = %s (%.2f vs %.2f)", got.Announcement.ID, got.Score, got.RunnerUp)
	}
}

func TestRank(t *testing.T) {
	t.Parallel()

	rel := time.Date(2026, 11, 13, 19, 0, 0, 0, time.UTC)
	day := 24 * time.Hour
	m := NewMatcher([]Announcement{
		{URL: "u-fca", Headline: "AWS announces Networking Flexible Cost Allocation for Amazon VPC", PostedAt: rel.Add(2*day + 12*time.Hour)},
		{URL: "u-b", Headline: "Amazon S3 adds annotations for objects", PostedAt: rel.Add(time.Hour)},
		{URL: "u-a", Headline: "Amazon S3 adds annotations for objects", PostedAt: rel.Add(time.Hour)},
		{URL: "u-old", Headline: "Networking Flexible Cost Allocation for Transit Gateway", PostedAt: rel.Add(-8 * day)},
		{URL: "u-region", Headline: "Networking Flexible Cost Allocation now available in additional AWS Regions", PostedAt: rel.Add(4 * day)},
	})
	text := "Adds support for Networking Flexible Cost Allocation APIs to break down shared networking costs."
	// Match finds no clear winner at this score; Rank still lists the post first.
	got := m.Rank(text, "EC2", rel, 7*day, 7*day, 0)
	var urls []string
	for _, r := range got {
		urls = append(urls, r.Announcement.URL)
	}
	if !slices.Equal(urls, []string{"u-fca", "u-region", "u-a", "u-b"}) {
		t.Errorf("Rank = %v; want the FCA post first, the region expansion kept, ties by URL, and the post 8 days early left out", urls)
	}
	if !got[1].RegionExpansion || got[0].RegionExpansion {
		t.Errorf("region expansion flags = %t, %t", got[0].RegionExpansion, got[1].RegionExpansion)
	}
	if got := m.Match(text+" Flexible Cost Allocation additional Regions", "EC2", rel); got != nil && got.Announcement.URL == "u-region" {
		t.Error("Match picked a region expansion")
	}
	if got[0].Days != 2.5 || got[0].Score <= got[2].Score {
		t.Errorf("Rank[0] = %+v", got[0])
	}
	if n := m.Rank(text, "EC2", rel, 7*day, 7*day, 1); len(n) != 1 || n[0].Announcement.URL != "u-fca" {
		t.Errorf("Rank with n = 1 = %+v", n)
	}
	if wide := m.Rank(text, "EC2", rel, 9*day, 7*day, 0); len(wide) != 5 {
		t.Errorf("Rank over 9 days before = %d posts, want 5", len(wide))
	}
}

type memStore struct{ got []Announcement }

func (s *memStore) PutAnnouncements(_ context.Context, as []Announcement) error {
	s.got = append(s.got, as...)
	return nil
}

func TestPull(t *testing.T) {
	t.Parallel()

	pages := []string{
		`{"items":[
			{"item":{"name":"one","additionalFields":{"headline":" New thing ","headlineUrl":"/about-aws/whats-new/2026/11/one/","postDateTime":"2026-11-12T10:00:00Z","postBody":"<p>b</p>"}},
			 "tags":[{"id":"whats-new-v2#year#2026","description":"description placeholder"},{"id":"x","description":"general:products/amazon-s3"}]},
			{"item":{"name":"two","additionalFields":{"headline":"Older","headlineUrl":"https://example.com/two","postDateTime":"2026-11-10T10:00:00Z"}}}]}`,
		`{"items":[
			{"item":{"name":"three","additionalFields":{"headline":"Oldest","headlineUrl":"/x","postDateTime":"2026-11-01T10:00:00Z"}}}]}`,
	}
	var sizes []string
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		sizes = append(sizes, r.URL.Query().Get("size")+"/"+r.URL.Query().Get("page"))
		if r.Header.Get("User-Agent") != "avizor/test" {
			t.Errorf("User-Agent = %q", r.Header.Get("User-Agent"))
		}
		switch p := r.URL.Query().Get("page"); p {
		case "0", "1":
			w.Write([]byte(pages[p[0]-'0']))
		default:
			w.Write([]byte(`{"items":[]}`))
		}
	}))
	defer srv.Close()

	st := &memStore{}
	c := &Client{URL: srv.URL + "/search?item.directoryId=whats-new-v2", HTTP: srv.Client(), UserAgent: "avizor/test"}
	n, err := Pull(context.Background(), c, st, time.Date(2026, 11, 5, 0, 0, 0, 0, time.UTC), nil)
	if err != nil {
		t.Fatal(err)
	}
	if n != 2 || len(st.got) != 2 || !slices.Equal(sizes, []string{"100/0", "100/1"}) {
		t.Fatalf("pulled %d (%+v), requests %v", n, st.got, sizes)
	}
	a := st.got[0]
	if a.ID != "one" || a.Headline != "New thing" || a.URL != Site+"/about-aws/whats-new/2026/11/one/" ||
		!slices.Equal(a.Tags, []string{"whats-new-v2#year#2026", "general:products/amazon-s3"}) {
		t.Errorf("announcement = %+v", a)
	}
	if st.got[1].URL != "https://example.com/two" {
		t.Errorf("absolute URL = %q", st.got[1].URL)
	}
}

func TestAbsolute(t *testing.T) {
	t.Parallel()

	for in, want := range map[string]string{
		"/about-aws/whats-new/2026/01/a/": Site + "/about-aws/whats-new/2026/01/a/",
		"about-aws/whats-new/2026/02/b":   Site + "/about-aws/whats-new/2026/02/b",
		"https://aws.amazon.com/blogs/x/": "https://aws.amazon.com/blogs/x/",
		"http://example.com/c":            "http://example.com/c",
		"":                                "",
	} {
		if got := Absolute(in); got != want {
			t.Errorf("Absolute(%q) = %q, want %q", in, got, want)
		}
	}
}

func TestTokensOrdinals(t *testing.T) {
	t.Parallel()

	if got, want := Tokens("Adds 3rd Generation file systems"), []string{"third", "generation", "file", "systems"}; !slices.Equal(got, want) {
		t.Errorf("Tokens = %q, want %q", got, want)
	}
}

func TestMatchSeveral(t *testing.T) {
	t.Parallel()

	rel := time.Date(2026, 11, 19, 19, 0, 0, 0, time.UTC)
	filler := []Announcement{
		{ID: "f1", URL: "u-f1", Headline: "Amazon S3 adds object annotations", PostedAt: rel},
		{ID: "f2", URL: "u-f2", Headline: "Amazon EKS supports version rollback", PostedAt: rel},
		{ID: "f3", URL: "u-f3", Headline: "AWS Lambda adds durable functions", PostedAt: rel},
		{ID: "f4", URL: "u-f4", Headline: "Amazon RDS adds storage autoscaling", PostedAt: rel},
	}
	two := slices.Concat(filler, []Announcement{
		{ID: "creds", URL: "u-creds", Headline: "Amazon Cognito app clients store credentials externally", PostedAt: rel},
		{ID: "docs", URL: "u-docs", Headline: "Amazon Cognito app clients use metadata documents", PostedAt: rel},
		{ID: "reg", URL: "u-reg", Headline: "Amazon Cognito app clients get dynamic registration", PostedAt: rel},
	})
	m := NewMatcher(two)
	ids := func(got *Match) []string {
		var out []string
		for _, a := range got.All() {
			out = append(out, a.Announcement.ID)
		}
		return out
	}
	// Notes about two features, a post for each: the whole notes score the two close (0.82 and 0.75), and each
	// sentence picks its own.
	if g := ids(m.Match("App clients store credentials externally. App clients use metadata documents.", "Cognito", rel)); !slices.Equal(g, []string{"creds", "docs"}) {
		t.Errorf("two sentences matched %v", g)
	}
	// The runner-up is the best whole-notes score of a post that didn't match, the same for each match.
	got := m.Match("App clients store credentials externally. App clients use metadata documents.", "Cognito", rel)
	if got.RunnerUp == 0 || got.RunnerUp >= got.Also[0].Score || got.Also[0].RunnerUp != got.RunnerUp {
		t.Errorf("runner-up = %.2f and %.2f, scores %.2f and %.2f", got.RunnerUp, got.Also[0].RunnerUp, got.Score, got.Also[0].Score)
	}
	// A post another sentence picks isn't a runner-up even when the whole notes score it too low to match: it's about
	// another feature. Here both score under MinScore, and the best leads the rest on a low score.
	high := NewMatcher(two)
	high.MinScore = 0.9
	if got := high.Match("App clients store credentials externally. App clients use metadata documents.", "Cognito", rel); got == nil || got.Announcement.ID != "creds" || len(got.Also) != 0 {
		t.Errorf("low score beside another sentence's pick matched %v", ids(got))
	}
	// One sentence with "and": the two posts lead the rest together.
	if g := ids(m.Match("App clients store credentials externally and use metadata documents", "Cognito", rel)); !slices.Equal(g, []string{"creds", "docs"}) {
		t.Errorf("one sentence with and matched %v", g)
	}
	// A sentence whose best post already matched can still bring in the other post of its pair.
	if g := ids(m.Match("App clients store credentials externally. App clients store credentials externally and use metadata documents.", "Cognito", rel)); !slices.Equal(g, []string{"creds", "docs"}) {
		t.Errorf("pair after a match matched %v", g)
	}
	// Without an "and", a close runner-up still blocks the match.
	if got := m.Match("App clients store credentials externally using metadata documents", "Cognito", rel); got != nil {
		t.Errorf("one feature matched %v", ids(got))
	}

	// A short note scores low against the right post, but it leads by far. MinScore is raised so these scores are
	// below it.
	low := slices.Concat(filler, []Announcement{
		{ID: "glue", URL: "u-glue", Headline: "AWS Glue announces automatic version upgrades for Apache Spark jobs",
			Body: "Spark ETL pipelines move to the newest runtime after an analysis you approve, covering libraries and connectors.", PostedAt: rel},
	})
	lm := NewMatcher(low)
	lm.MinScore = 0.9
	if got := lm.Match("Glue Spark jobs can now upgrade to the latest version automatically.", "Glue", rel); got == nil || got.Announcement.ID != "glue" {
		t.Errorf("low score with a wide lead = %+v", got)
	}
	// A post about the same change in another service doesn't match on a low score, though it leads by far.
	other := slices.Concat(filler, []Announcement{
		{ID: "athena", URL: "u-athena", Headline: "Amazon Athena Spark jobs upgrade to the latest version automatically", PostedAt: rel},
	})
	om := NewMatcher(other)
	om.MinScore = 0.9
	if got := om.Match("Glue Spark jobs can now upgrade to the latest version automatically.", "Glue", rel); got != nil {
		t.Errorf("low score on another service's post matched %s (%.2f)", got.Announcement.ID, got.Score)
	}
	// Nor does a post that shares only a short form of the service's name: "waf" for WAFV2.
	wm := NewMatcher(slices.Concat(filler, []Announcement{{ID: "waf", URL: "u-waf", Headline: "AWS WAF adds bot dashboards", PostedAt: rel}}))
	wm.MinScore = 0.9
	if got := wm.Match("WAF payouts with WAF.", "WAFV2", rel); got != nil {
		t.Errorf("service alias alone matched %s (%.2f)", got.Announcement.ID, got.Score)
	}
}
