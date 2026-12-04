package github

import (
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"net/http/httptest"
	"strconv"
	"testing"
	"time"
)

// TestListCommentsPageCap checks that listing continues past a server that stops returning next links after a fixed
// number of pages, as GitHub does on some list endpoints.
func TestListCommentsPageCap(t *testing.T) {
	t.Parallel()

	const total, maxPages = 350, 2
	base := time.Date(2026, 1, 1, 0, 0, 0, 0, time.UTC)
	all := make([]Comment, total)
	for i := range all {
		all[i] = Comment{ID: int64(i + 1), UpdatedAt: base.Add(time.Duration(i) * time.Minute)}
	}

	var srvURL string
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		since, _ := time.Parse(time.RFC3339, r.URL.Query().Get("since"))
		var items []Comment
		for _, c := range all {
			if since.IsZero() || !c.UpdatedAt.Before(since) {
				items = append(items, c)
			}
		}
		page := max(1, atoi(r.URL.Query().Get("page")))
		lo, hi := min((page-1)*perPage, len(items)), min(page*perPage, len(items))
		if hi < len(items) && page < maxPages {
			q := r.URL.Query()
			q.Set("page", strconv.Itoa(page+1))
			w.Header().Set("Link", fmt.Sprintf(`<%s%s?%s>; rel="next"`, srvURL, r.URL.Path, q.Encode()))
		}
		_ = json.NewEncoder(w).Encode(items[lo:hi])
	}))
	defer srv.Close()
	srvURL = srv.URL

	c := &Client{BaseURL: srv.URL, HTTP: srv.Client()}
	seen := map[int64]bool{}
	err := c.ListComments(context.Background(), "o/r", time.Time{}, func(page []Comment) error {
		for _, cm := range page {
			seen[cm.ID] = true
		}
		return nil
	})
	if err != nil {
		t.Fatal(err)
	}
	if len(seen) != total {
		t.Errorf("saw %d distinct comments, want %d", len(seen), total)
	}
}

func atoi(s string) int {
	n, _ := strconv.Atoi(s)
	return n
}

func TestNextLink(t *testing.T) {
	t.Parallel()

	h := `<https://api.github.com/x?page=2>; rel="next", <https://api.github.com/x?page=9>; rel="last"`
	if got := nextLink(h); got != "https://api.github.com/x?page=2" {
		t.Errorf("nextLink = %q", got)
	}
	if got := nextLink(""); got != "" {
		t.Errorf("nextLink(empty) = %q", got)
	}
}

func TestRateLimitWait(t *testing.T) {
	t.Parallel()

	h := http.Header{}
	h.Set("Retry-After", "7")
	if d, ok := rateLimitWait(h); !ok || d != 7*time.Second {
		t.Errorf("Retry-After: %s, %v", d, ok)
	}
	if _, ok := rateLimitWait(http.Header{}); ok {
		t.Error("plain 403 treated as a rate limit")
	}
}

func TestTimelineAndReactions(t *testing.T) {
	t.Parallel()

	var srvURL string
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch {
		case r.URL.Path == "/repos/o/r/issues/7/timeline" && r.URL.Query().Get("page") == "":
			w.Header().Set("Link", fmt.Sprintf(`<%s/repos/o/r/issues/7/timeline?page=2>; rel="next"`, srvURL))
			fmt.Fprint(w, `[{"event":"commented","id":5,"user":{"login":"github-actions[bot]","type":"Bot"},"body":"note","reactions":{"total_count":0}}]`)
		case r.URL.Path == "/repos/o/r/issues/7/timeline":
			fmt.Fprint(w, `[{"event":"cross-referenced","actor":{"login":"a"},"source":{"type":"issue","issue":{"number":9,"user":{"login":"a"},"pull_request":{}}}}]`)
		case r.URL.Path == "/repos/o/r/issues/7/reactions":
			fmt.Fprint(w, `[{"content":"+1","user":{"login":"fan","type":"User"},"created_at":"2026-01-02T00:00:00Z"}]`)
		case r.URL.Path == "/user":
			fmt.Fprint(w, `{"login":"YakDriver"}`)
		default:
			http.NotFound(w, r)
		}
	}))
	defer srv.Close()
	srvURL = srv.URL
	c := &Client{BaseURL: srv.URL, HTTP: srv.Client()}
	ctx := context.Background()

	evs, err := c.Timeline(ctx, "o/r", 7)
	if err != nil {
		t.Fatal(err)
	}
	if len(evs) != 2 || !evs[0].User.Bot() || evs[1].Source.Issue.PullRequest == nil || evs[1].Source.Issue.Number != 9 {
		t.Errorf("timeline = %+v", evs)
	}
	rs, err := c.IssueReactions(ctx, "o/r", 7)
	if err != nil || len(rs) != 1 || rs[0].Content != "+1" || rs[0].User.Bot() {
		t.Errorf("reactions = %+v, %v", rs, err)
	}
	if login, err := c.Login(ctx); err != nil || login != "YakDriver" {
		t.Errorf("login = %q, %v", login, err)
	}
}
