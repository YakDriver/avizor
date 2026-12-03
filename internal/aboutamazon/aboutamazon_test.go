package aboutamazon

import (
	"context"
	"net/http"
	"net/http/httptest"
	"slices"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/YakDriver/avizor/internal/config"
	"github.com/YakDriver/avizor/internal/whatsnew"
)

func TestFeedURL(t *testing.T) {
	t.Parallel()

	if FeedURL != config.DefaultAboutAmazonURL {
		t.Error("FeedURL and config.DefaultAboutAmazonURL differ")
	}
}

func TestNewPost(t *testing.T) {
	t.Parallel()

	p, ok := newPost("https://www.aboutamazon.com/news/aws/aws-context-launch?utm_source=rss")
	if !ok || p.ID != "aboutamazon:/news/aws/aws-context-launch" || p.URL != "https://www.aboutamazon.com/news/aws/aws-context-launch" ||
		!slices.Equal(p.Tags, []string{"aboutamazon#category#aws"}) {
		t.Errorf("newPost = %+v, %v", p, ok)
	}
	for _, u := range []string{"https://www.aboutamazon.com/news/aws", "https://www.aboutamazon.com/news/aws/",
		"https://www.aboutamazon.com/news/company-news/x", "/news/aws/x", "::"} {
		if _, ok := newPost(u); ok {
			t.Errorf("newPost(%q) is a story", u)
		}
	}
}

// fakeSite serves a feed, a sitemap, and article metadata, and counts article requests.
type fakeSite struct {
	feed, sitemap string
	articles      map[string]string
	mu            sync.Mutex
	reads         []string
}

func (f *fakeSite) ServeHTTP(w http.ResponseWriter, r *http.Request) {
	switch {
	case r.URL.Path == "/rss/feed.rss":
		w.Write([]byte(f.feed))
	case r.URL.Path == SitemapPath:
		w.Write([]byte(f.sitemap))
	case strings.HasPrefix(r.URL.Path, "/json/"):
		f.mu.Lock()
		f.reads = append(f.reads, r.URL.Path)
		f.mu.Unlock()
		b, ok := f.articles[strings.TrimPrefix(r.URL.Path, "/json")]
		if !ok {
			http.NotFound(w, r)
			return
		}
		w.Write([]byte(b))
	default:
		http.NotFound(w, r)
	}
}

type memStore struct{ posts []whatsnew.Post }

func (m *memStore) PutPosts(_ context.Context, ps []whatsnew.Post) error {
	m.posts = append(m.posts, ps...)
	return nil
}

const feed = `<rss version="2.0"><channel><title>AWS</title>
<item><title>AWS Context now generally available</title><link>https://www.aboutamazon.com/news/aws/aws-context?utm_source=rss</link>
<description>Agents understand how a business works.</description><pubDate>Tue, 01 Dec 2026 16:30:09 GMT</pubDate>
<guid>https://www.aboutamazon.com/news/aws/aws-context</guid><category>AWS</category></item>
<item><title>Data center communities</title><link>https://www.aboutamazon.com/news/aws/data-centers?utm_source=rss</link>
<description>Updates.</description><pubDate>Mon, 30 Nov 2026 18:43:00 GMT</pubDate>
<guid>https://www.aboutamazon.com/news/aws/data-centers</guid></item>
</channel></rss>`

const sitemap = `<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
<url><loc>https://www.aboutamazon.com/news/aws/aws-context</loc><lastmod>2026-12-01T16:30:09.073Z</lastmod></url>
<url><loc>https://www.aboutamazon.com/news/company-news/other</loc><lastmod>2026-12-01T10:00:00Z</lastmod></url>
<url><loc>https://www.aboutamazon.com/news/aws/edited-old-story</loc><lastmod>2026-11-28T10:00:00Z</lastmod></url>
<url><loc>https://www.aboutamazon.com/news/aws/s3-vectors</loc><lastmod>2026-11-20T09:00:00.000Z</lastmod></url>
<url><loc>https://www.aboutamazon.com/news/aws/older</loc><lastmod>2026-10-01T09:00:00Z</lastmod></url>
</urlset>`

var articles = map[string]string{
	"/news/aws/edited-old-story": `{"@type":"NewsArticle","headline":"Old","description":"Old.","datePublished":"2026-06-01T09:00:00Z"}`,
	"/news/aws/s3-vectors":       `{"@type":"NewsArticle","headline":" Amazon S3 Vectors GA ","description":"Store vectors.","datePublished":"2026-11-20T09:00:00.000Z"}`,
}

func TestPull(t *testing.T) {
	t.Parallel()

	site := &fakeSite{feed: feed, sitemap: sitemap, articles: articles}
	srv := httptest.NewServer(site)
	defer srv.Close()
	c := &Client{FeedURL: srv.URL + "/rss/feed.rss?category=aws", HTTP: srv.Client()}
	ctx := context.Background()

	// The feed reaches back to since, so the sitemap isn't read.
	var st memStore
	n, err := Pull(ctx, c, &st, time.Date(2026, 12, 1, 0, 0, 0, 0, time.UTC), nil)
	if err != nil || n != 1 || len(st.posts) != 1 {
		t.Fatalf("Pull = %d, %v, %+v", n, err, st.posts)
	}
	p := st.posts[0]
	if p.ID != "aboutamazon:/news/aws/aws-context" || p.Title != "AWS Context now generally available" ||
		p.Excerpt != "Agents understand how a business works." || !p.PostedAt.Equal(time.Date(2026, 12, 1, 16, 30, 9, 0, time.UTC)) {
		t.Errorf("post = %+v", p)
	}
	if len(site.reads) != 0 {
		t.Errorf("articles read = %q", site.reads)
	}

	// The feed doesn't reach back, so the sitemap fills in: stories the feed has aren't read again, an old story
	// edited since is read but left out, and stories modified before since aren't read.
	st = memStore{}
	n, err = Pull(ctx, c, &st, time.Date(2026, 11, 15, 0, 0, 0, 0, time.UTC), nil)
	if err != nil || n != 3 {
		t.Fatalf("Pull = %d, %v", n, err)
	}
	var ids []string
	for _, p := range st.posts {
		ids = append(ids, p.ID)
	}
	if want := []string{"aboutamazon:/news/aws/aws-context", "aboutamazon:/news/aws/data-centers", "aboutamazon:/news/aws/s3-vectors"}; !slices.Equal(ids, want) {
		t.Errorf("ids = %q, want %q", ids, want)
	}
	if p := st.posts[2]; p.Title != "Amazon S3 Vectors GA" || p.Excerpt != "Store vectors." || p.URL != "https://www.aboutamazon.com/news/aws/s3-vectors" {
		t.Errorf("sitemap post = %+v", p)
	}
	if want := []string{"/json/news/aws/edited-old-story", "/json/news/aws/s3-vectors"}; !slices.Equal(site.reads, want) {
		t.Errorf("articles read = %q, want %q", site.reads, want)
	}
}

func TestPullErrors(t *testing.T) {
	t.Parallel()

	ctx := context.Background()
	for name, site := range map[string]*fakeSite{
		"bad feed date":   {feed: strings.Replace(feed, "Tue, 01 Dec 2026 16:30:09 GMT", "yesterday", 1)},
		"missing article": {feed: feed, sitemap: strings.Replace(sitemap, "s3-vectors", "missing", 1), articles: articles},
		"no feed":         {},
	} {
		srv := httptest.NewServer(site)
		c := &Client{FeedURL: srv.URL + "/rss/feed.rss", HTTP: srv.Client()}
		if name == "no feed" {
			c.FeedURL = srv.URL + "/nothing.rss"
		}
		if _, err := Pull(ctx, c, &memStore{}, time.Date(2026, 11, 15, 0, 0, 0, 0, time.UTC), nil); err == nil {
			t.Errorf("%s: no error", name)
		}
		srv.Close()
	}
}
