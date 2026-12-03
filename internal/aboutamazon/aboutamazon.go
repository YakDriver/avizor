// Package aboutamazon reads AWS news stories from About Amazon (https://www.aboutamazon.com/news/aws). Stories are
// stored as posts, like AWS blog posts.
package aboutamazon

import (
	"cmp"
	"context"
	"encoding/json"
	"encoding/xml"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"strings"
	"time"

	"github.com/YakDriver/avizor/internal/whatsnew"
)

// FeedURL is the RSS feed of AWS stories. It holds only the newest 10 and doesn't page.
const FeedURL = "https://www.aboutamazon.com/rss/feed.rss?category=aws"

// SitemapPath is the site's sitemap, which lists every story with its last modified time but not its publish date.
const SitemapPath = "/sitemap.xml"

// NewsPath is the path prefix of AWS stories.
const NewsPath = "/news/aws/"

// TagPrefix starts a story's section tag, as in aboutamazon#category#aws.
const TagPrefix = "aboutamazon#category#"

// IDPrefix starts a story's post ID, followed by its path.
const IDPrefix = "aboutamazon:"

// Client reads the feed, the sitemap, and article metadata.
type Client struct {
	// FeedURL is the RSS feed. Empty uses FeedURL. The sitemap and articles are read from its scheme and host.
	FeedURL   string
	HTTP      *http.Client
	UserAgent string
}

func (c *Client) feedURL() string {
	if c.FeedURL != "" {
		return c.FeedURL
	}
	return FeedURL
}

// site returns the feed URL's scheme and host.
func (c *Client) site() (string, error) {
	u, err := url.Parse(c.feedURL())
	if err != nil {
		return "", fmt.Errorf("feed URL: %w", err)
	}
	return u.Scheme + "://" + u.Host, nil
}

// get fetches a URL and returns its body, up to limit bytes.
func (c *Client) get(ctx context.Context, u, accept string, limit int64) ([]byte, error) {
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, u, nil)
	if err != nil {
		return nil, err
	}
	req.Header.Set("User-Agent", c.UserAgent)
	req.Header.Set("Accept", accept)
	hc := c.HTTP
	if hc == nil {
		hc = &http.Client{Timeout: time.Minute}
	}
	resp, err := hc.Do(req)
	if err != nil {
		return nil, fmt.Errorf("fetching %s: %w", u, err)
	}
	defer resp.Body.Close()
	if resp.StatusCode != http.StatusOK {
		b, _ := io.ReadAll(io.LimitReader(resp.Body, 512))
		return nil, fmt.Errorf("fetching %s: %s: %s", u, resp.Status, strings.TrimSpace(string(b)))
	}
	b, err := io.ReadAll(io.LimitReader(resp.Body, limit+1))
	if err != nil {
		return nil, fmt.Errorf("reading %s: %w", u, err)
	}
	if int64(len(b)) > limit {
		return nil, fmt.Errorf("reading %s: more than %d bytes", u, limit)
	}
	return b, nil
}

type rss struct {
	Items []struct {
		Title       string `xml:"title"`
		Link        string `xml:"link"`
		GUID        string `xml:"guid"`
		Description string `xml:"description"`
		PubDate     string `xml:"pubDate"`
	} `xml:"channel>item"`
}

// Feed returns the feed's stories under NewsPath, newest first.
func (c *Client) Feed(ctx context.Context) ([]whatsnew.Post, error) {
	b, err := c.get(ctx, c.feedURL(), "application/rss+xml", 4<<20)
	if err != nil {
		return nil, err
	}
	var f rss
	if err := xml.Unmarshal(b, &f); err != nil {
		return nil, fmt.Errorf("decoding feed: %w", err)
	}
	var out []whatsnew.Post
	for _, it := range f.Items {
		link := cmp.Or(strings.TrimSpace(it.GUID), strings.TrimSpace(it.Link))
		p, ok := newPost(link)
		if !ok {
			continue
		}
		at, err := time.Parse(time.RFC1123Z, strings.TrimSpace(it.PubDate))
		if err != nil {
			if at, err = time.Parse(time.RFC1123, strings.TrimSpace(it.PubDate)); err != nil {
				return nil, fmt.Errorf("feed story %s: pubDate %q: %w", link, it.PubDate, err)
			}
		}
		p.Title, p.Excerpt, p.PostedAt = strings.TrimSpace(it.Title), strings.TrimSpace(it.Description), at.UTC()
		out = append(out, p)
	}
	return out, nil
}

// Entry is a sitemap URL.
type Entry struct {
	URL     string
	LastMod time.Time
}

type urlset struct {
	URLs []struct {
		Loc     string `xml:"loc"`
		LastMod string `xml:"lastmod"`
	} `xml:"url"`
}

// Sitemap returns the sitemap's stories under NewsPath, in sitemap order. A story without a valid lastmod is left out.
func (c *Client) Sitemap(ctx context.Context) ([]Entry, error) {
	site, err := c.site()
	if err != nil {
		return nil, err
	}
	b, err := c.get(ctx, site+SitemapPath, "application/xml", 64<<20)
	if err != nil {
		return nil, err
	}
	var s urlset
	if err := xml.Unmarshal(b, &s); err != nil {
		return nil, fmt.Errorf("decoding sitemap: %w", err)
	}
	var out []Entry
	for _, u := range s.URLs {
		if _, ok := newPost(u.Loc); !ok {
			continue
		}
		at, err := time.Parse(time.RFC3339, strings.TrimSpace(u.LastMod))
		if err != nil {
			continue
		}
		out = append(out, Entry{URL: strings.TrimSpace(u.Loc), LastMod: at.UTC()})
	}
	return out, nil
}

type article struct {
	Headline      string `json:"headline"`
	Description   string `json:"description"`
	DatePublished string `json:"datePublished"`
}

// Article returns a story from its JSON metadata, at /json plus the story's path.
func (c *Client) Article(ctx context.Context, storyURL string) (whatsnew.Post, error) {
	p, ok := newPost(storyURL)
	if !ok {
		return p, fmt.Errorf("%s isn't an AWS story", storyURL)
	}
	site, err := c.site()
	if err != nil {
		return p, err
	}
	b, err := c.get(ctx, site+"/json"+strings.TrimPrefix(p.ID, IDPrefix), "application/json", 16<<20)
	if err != nil {
		return p, err
	}
	var a article
	if err := json.Unmarshal(b, &a); err != nil {
		return p, fmt.Errorf("decoding %s: %w", storyURL, err)
	}
	at, err := time.Parse(time.RFC3339, a.DatePublished)
	if err != nil {
		return p, fmt.Errorf("story %s: datePublished %q: %w", storyURL, a.DatePublished, err)
	}
	p.Title, p.Excerpt, p.PostedAt = strings.TrimSpace(a.Headline), strings.TrimSpace(a.Description), at.UTC()
	return p, nil
}

// newPost returns a post with the ID, URL, and tag of a story URL, and whether the URL is an AWS story. The URL drops
// its query and fragment, such as the feed's utm_source.
func newPost(raw string) (whatsnew.Post, bool) {
	u, err := url.Parse(raw)
	if err != nil || u.Host == "" || !strings.HasPrefix(u.Path, NewsPath) || len(u.Path) == len(NewsPath) {
		return whatsnew.Post{}, false
	}
	path := strings.TrimSuffix(u.Path, "/")
	section, _, _ := strings.Cut(strings.TrimPrefix(path, "/news/"), "/")
	return whatsnew.Post{
		ID:   IDPrefix + path,
		URL:  "https://" + u.Host + path,
		Tags: []string{TagPrefix + section},
	}, true
}

// Pull stores the stories published at or after since and returns how many. It reads the feed, and when the feed
// doesn't reach back to since, the sitemap: every story the feed doesn't have and that was modified at or after since
// is read from its article metadata, and kept if it was published at or after since.
func Pull(ctx context.Context, c *Client, st whatsnew.PostStore, since time.Time, logf func(string, ...any)) (int, error) {
	feed, err := c.Feed(ctx)
	if err != nil {
		return 0, err
	}
	var keep []whatsnew.Post
	seen := map[string]bool{}
	reached := false
	for _, p := range feed {
		seen[p.ID] = true
		if p.PostedAt.Before(since) {
			reached = true
			continue
		}
		keep = append(keep, p)
	}
	if err := st.PutPosts(ctx, keep); err != nil {
		return 0, err
	}
	total := len(keep)
	if logf != nil {
		logf("aboutamazon: %d story(s) from the feed", total)
	}
	if reached {
		return total, nil
	}

	entries, err := c.Sitemap(ctx)
	if err != nil {
		return total, err
	}
	for _, e := range entries {
		p, _ := newPost(e.URL)
		if seen[p.ID] || e.LastMod.Before(since) {
			continue
		}
		seen[p.ID] = true
		p, err := c.Article(ctx, e.URL)
		if err != nil {
			return total, err
		}
		if p.PostedAt.Before(since) {
			continue
		}
		if err := st.PutPosts(ctx, []whatsnew.Post{p}); err != nil {
			return total, err
		}
		total++
	}
	if logf != nil {
		logf("aboutamazon: %d story(s) with the sitemap", total)
	}
	return total, nil
}
