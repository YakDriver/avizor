// Package config loads Avizor's HCL configuration.
package config

import (
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"slices"
	"strconv"
	"strings"
	"time"

	"github.com/hashicorp/hcl/v2/hclsimple"
)

// Comment indexing modes.
const (
	CommentsNone               = "none"
	CommentsURLsAndIdentifiers = "urls-and-identifiers"
	defaultNamesData           = "names/data/names_data.hcl"
	defaultServiceLabelPrefix  = "service/"
	defaultTypePrefix          = "aws_"
	defaultCommentsMode        = CommentsURLsAndIdentifiers
	configFileName             = "avizor.hcl"
	stateDirName               = "avizor"
)

var (
	repoPattern = regexp.MustCompile(`^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$`)
	// namePattern limits target and source names, which become file names and item ID prefixes.
	namePattern = regexp.MustCompile(`^[a-z0-9][a-z0-9_-]*$`)
)

// Config is the top-level configuration file.
type Config struct {
	// StateDir overrides the default state directory. The --state-dir flag overrides it in turn.
	StateDir string   `hcl:"state_dir,optional"`
	Targets  []Target `hcl:"target,block"`
	Sources  []Source `hcl:"source,block"`
}

// Source types.
const (
	SourceAWSSDKGoV2 = "aws-sdk-go-v2"
	// SourceAWSWhatsNew is AWS What's New announcements. They don't become items; enrichment matches them to items.
	SourceAWSWhatsNew = "aws-whats-new"
	// SourceAWSBlogs is AWS blog posts. Like announcements, they don't become items.
	SourceAWSBlogs = "aws-blogs"
	// SourceAboutAmazon is AWS news stories from About Amazon, stored as posts.
	SourceAboutAmazon = "aboutamazon-news"
)

// Source defaults.
const (
	DefaultSourceName   = "aws-sdk-go-v2"
	DefaultReleasesRepo = "aws/aws-sdk-go-v2"
	DefaultModelsURL    = "https://github.com/aws/api-models-aws.git"
	DefaultModelsDir    = "sources/api-models-aws.git"
	DefaultModelsBranch = "main"
	DefaultStart        = "30d"

	DefaultWhatsNewName = "aws-whats-new"
	// DefaultWhatsNewURL is whatsnew.DefaultURL, repeated to keep config free of other packages.
	DefaultWhatsNewURL = "https://aws.amazon.com/api/dirs/items/search?item.directoryId=whats-new-v2&sort_by=item.additionalFields.postDateTime&sort_order=desc&item.locale=en_US"

	DefaultBlogsName = "aws-blogs"
	// DefaultBlogsURL is whatsnew.BlogsURL.
	DefaultBlogsURL = "https://aws.amazon.com/api/dirs/items/search?item.directoryId=blog-posts&sort_by=item.additionalFields.createdDate&sort_order=desc&item.locale=en_US"

	DefaultAboutAmazonName = "aboutamazon-news"
	// DefaultAboutAmazonURL is aboutamazon.FeedURL.
	DefaultAboutAmazonURL = "https://www.aboutamazon.com/rss/feed.rss?category=aws"
)

// Source produces items. Every setting except type has a default; a config with no source blocks gets one
// aws-sdk-go-v2 source with all defaults.
type Source struct {
	Name string `hcl:"name,label"`
	Type string `hcl:"type"`
	// ReleasesRepo is the GitHub repo ("owner/name") whose releases are read.
	ReleasesRepo string `hcl:"releases_repo,optional"`
	// ModelsURL is the Smithy models repository cloned into ModelsDir.
	ModelsURL string `hcl:"models_url,optional"`
	// ModelsDir is the models clone. A relative path is under the state directory.
	ModelsDir    string `hcl:"models_dir,optional"`
	ModelsBranch string `hcl:"models_branch,optional"`
	// Fetch updates the models clone before each pull. Default true.
	Fetch *bool `hcl:"fetch,optional"`
	// Start is where the first pull begins: a date (2026-01-02), RFC 3339 time, or age (30d, 12h). Later pulls resume
	// from the last release pulled.
	Start string `hcl:"start,optional"`
	// Services, if set, limits items to these SDK service modules (e.g. "fsx", "s3control").
	Services []string `hcl:"services,optional"`
	// ExcludeServices drops items for these modules.
	ExcludeServices []string `hcl:"exclude_services,optional"`

	// URL is an aws-whats-new or aws-blogs source's directory search URL, or an aboutamazon-news source's RSS feed.
	URL string `hcl:"url,optional"`
}

// FetchModels reports whether to fetch the models clone before pulling.
func (s *Source) FetchModels() bool {
	return s.Fetch == nil || *s.Fetch
}

// ModelsPath returns the models clone directory, resolving a relative ModelsDir against stateDir.
func (s *Source) ModelsPath(stateDir string) string {
	if filepath.IsAbs(s.ModelsDir) {
		return s.ModelsDir
	}
	return filepath.Join(stateDir, s.ModelsDir)
}

func (s *Source) setDefaults() error {
	switch s.Type {
	case SourceAWSSDKGoV2:
	case SourceAWSWhatsNew, SourceAWSBlogs, SourceAboutAmazon:
		if s.URL == "" {
			switch s.Type {
			case SourceAWSBlogs:
				s.URL = DefaultBlogsURL
			case SourceAboutAmazon:
				s.URL = DefaultAboutAmazonURL
			default:
				s.URL = DefaultWhatsNewURL
			}
		}
		if s.Start == "" {
			s.Start = DefaultStart
		}
		if _, err := ParseSince(s.Start, time.Now()); err != nil {
			return fmt.Errorf("source %q: start: %w", s.Name, err)
		}
		return nil
	default:
		return fmt.Errorf("source %q: unknown type %q (supported: %q, %q, %q, %q)", s.Name, s.Type, SourceAWSSDKGoV2, SourceAWSWhatsNew, SourceAWSBlogs,
			SourceAboutAmazon)
	}
	if s.ReleasesRepo == "" {
		s.ReleasesRepo = DefaultReleasesRepo
	}
	if !repoPattern.MatchString(s.ReleasesRepo) {
		return fmt.Errorf("source %q: releases_repo must be owner/name, got %q", s.Name, s.ReleasesRepo)
	}
	if s.ModelsURL == "" {
		s.ModelsURL = DefaultModelsURL
	}
	if s.ModelsDir == "" {
		s.ModelsDir = DefaultModelsDir
	}
	s.ModelsDir = expandHome(s.ModelsDir)
	if s.ModelsBranch == "" {
		s.ModelsBranch = DefaultModelsBranch
	}
	if s.Start == "" {
		s.Start = DefaultStart
	}
	if _, err := ParseSince(s.Start, time.Now()); err != nil {
		return fmt.Errorf("source %q: start: %w", s.Name, err)
	}
	return nil
}

// Source returns the named source. If name is empty and there is exactly one source, it returns that one.
func (c *Config) Source(name string) (*Source, error) {
	if name == "" {
		if len(c.Sources) == 1 {
			return &c.Sources[0], nil
		}
		names := make([]string, 0, len(c.Sources))
		for _, s := range c.Sources {
			names = append(names, s.Name)
		}
		return nil, fmt.Errorf("multiple sources configured (%s); name one", strings.Join(names, ", "))
	}
	for i := range c.Sources {
		if c.Sources[i].Name == name {
			return &c.Sources[i], nil
		}
	}
	return nil, fmt.Errorf("no source named %q", name)
}

var ageRE = regexp.MustCompile(`^(\d+)([dh])$`)

// ParseSince parses a date (2026-01-02, start of day UTC), RFC 3339 time, or age before now (90d, 12h).
func ParseSince(s string, now time.Time) (time.Time, error) {
	if m := ageRE.FindStringSubmatch(s); m != nil {
		n, _ := strconv.Atoi(m[1])
		unit := time.Hour
		if m[2] == "d" {
			unit = 24 * time.Hour
		}
		return now.Add(-time.Duration(n) * unit), nil
	}
	if t, err := time.Parse(time.DateOnly, s); err == nil {
		return t, nil
	}
	if t, err := time.Parse(time.RFC3339, s); err == nil {
		return t, nil
	}
	return time.Time{}, fmt.Errorf("invalid time %q: use a date (2026-01-02), RFC 3339 time, or age (90d, 12h)", s)
}

// Target is a repository Avizor reconciles against.
type Target struct {
	Name string `hcl:"name,label"`
	// Repo is "owner/name" on GitHub.
	Repo string `hcl:"repo"`
	// Checkout is an optional local clone used for code and docs searches.
	Checkout string `hcl:"checkout,optional"`
	// Ref is the checkout ref whose go.mod and history show which SDK module versions the target uses. Empty means
	// HEAD.
	Ref string `hcl:"ref,optional"`
	// NamesData is the provider's service metadata file, relative to Checkout.
	NamesData string `hcl:"names_data,optional"`
	// ServiceLabelPrefix is the prefix of per-service labels.
	ServiceLabelPrefix string `hcl:"service_label_prefix,optional"`
	// Operations names the source whose API models define real operation names, so only those count as operation
	// signals. It defaults to the first aws-sdk-go-v2 source; "none" turns the check off.
	Operations string `hcl:"operations,optional"`
	// TypePrefix is the Terraform type prefix of the target's resources, used to name new ones in drafts.
	TypePrefix string `hcl:"type_prefix,optional"`
	// DraftTemplate is a Go text/template file for draft issue bodies. Empty uses the built-in template.
	DraftTemplate string `hcl:"draft_template,optional"`

	Index *Index `hcl:"index,block"`
	Aging *Aging `hcl:"aging,block"`
}

// Aging controls `avizor aging`: when the issues Avizor's decisions filed, with no interest, get a warning and close.
type Aging struct {
	// Warn and Close are ages ("180d"); MinNotice is the least time between the warning and the close.
	Warn      string `hcl:"warn,optional"`
	Close     string `hcl:"close,optional"`
	MinNotice string `hcl:"min_notice,optional"`
	// Interest is what counts as interest: "reaction", "comment", and "pr". Reactions are the reaction types that count.
	Interest  []string `hcl:"interest,optional"`
	Reactions []string `hcl:"reactions,optional"`
	// OnInterest is "keep" (interest saves the issue) or "reset" (the clock restarts at the last interest).
	OnInterest string `hcl:"on_interest,optional"`
	// Authors are the GitHub logins whose issues age. Empty means the token's user.
	Authors []string `hcl:"authors,optional"`
	// Ignore are logins whose reactions and comments don't count as interest, such as maintainers who triage. Their
	// PRs still count.
	Ignore []string `hcl:"ignore,optional"`

	// WarnAge, CloseAge, and MinNoticeAge are the parsed ages. Untagged, so HCL ignores them.
	WarnAge, CloseAge, MinNoticeAge time.Duration
}

// Aging defaults.
var (
	DefaultAgingInterest  = []string{"reaction", "comment", "pr"}
	DefaultAgingReactions = []string{"+1", "heart", "hooray", "rocket", "eyes", "laugh"}
)

// Aging modes.
const (
	AgingKeep  = "keep"
	AgingReset = "reset"
)

var reactionTypes = []string{"+1", "-1", "laugh", "confused", "heart", "hooray", "rocket", "eyes"}

// ParseAge parses an age such as 180d or 12h.
func ParseAge(s string) (time.Duration, error) {
	m := ageRE.FindStringSubmatch(s)
	if m == nil {
		return 0, fmt.Errorf("invalid age %q: use days or hours, as 180d or 12h", s)
	}
	n, _ := strconv.Atoi(m[1])
	if m[2] == "d" {
		return time.Duration(n) * 24 * time.Hour, nil
	}
	return time.Duration(n) * time.Hour, nil
}

// setDefaults fills in and checks an aging block.
func (a *Aging) setDefaults() error {
	var err error
	for _, f := range []struct {
		s   *string
		def string
		d   *time.Duration
	}{{&a.Warn, "180d", &a.WarnAge}, {&a.Close, "270d", &a.CloseAge}, {&a.MinNotice, "30d", &a.MinNoticeAge}} {
		if *f.s == "" {
			*f.s = f.def
		}
		if *f.d, err = ParseAge(*f.s); err != nil {
			return fmt.Errorf("aging: %w", err)
		}
	}
	if a.CloseAge <= a.WarnAge {
		return fmt.Errorf("aging: close (%s) must be later than warn (%s)", a.Close, a.Warn)
	}
	if a.Interest == nil {
		a.Interest = DefaultAgingInterest
	}
	for _, k := range a.Interest {
		if !slices.Contains(DefaultAgingInterest, k) {
			return fmt.Errorf("aging: interest must be among %s, got %q", strings.Join(DefaultAgingInterest, ", "), k)
		}
	}
	if a.Reactions == nil {
		a.Reactions = DefaultAgingReactions
	}
	for _, r := range a.Reactions {
		if !slices.Contains(reactionTypes, r) {
			return fmt.Errorf("aging: reactions must be among %s, got %q", strings.Join(reactionTypes, ", "), r)
		}
	}
	switch a.OnInterest {
	case "":
		a.OnInterest = AgingKeep
	case AgingKeep, AgingReset:
	default:
		return fmt.Errorf("aging: on_interest must be %q or %q, got %q", AgingKeep, AgingReset, a.OnInterest)
	}
	return nil
}

// OperationsNone turns off checking operation names against API models.
const OperationsNone = "none"

// Index controls what the sync stores.
type Index struct {
	Comments string `hcl:"comments,optional"`
}

// Load reads and validates a configuration file.
func Load(path string) (*Config, error) {
	var cfg Config
	if err := hclsimple.DecodeFile(path, nil, &cfg); err != nil {
		return nil, fmt.Errorf("loading config %s: %w", path, err)
	}

	if len(cfg.Targets) == 0 {
		return nil, fmt.Errorf("config %s: at least one target block is required", path)
	}

	seen := map[string]bool{}
	for i := range cfg.Targets {
		t := &cfg.Targets[i]
		if seen[t.Name] {
			return nil, fmt.Errorf("config %s: duplicate target %q", path, t.Name)
		}
		seen[t.Name] = true

		if !namePattern.MatchString(t.Name) {
			return nil, fmt.Errorf("config %s: target name %q must be lowercase letters, digits, dashes, and underscores", path, t.Name)
		}
		if !repoPattern.MatchString(t.Repo) {
			return nil, fmt.Errorf("target %q: repo must be owner/name, got %q", t.Name, t.Repo)
		}
		if t.Checkout != "" {
			t.Checkout = expandHome(t.Checkout)
		}
		if t.NamesData == "" {
			t.NamesData = defaultNamesData
		}
		if t.ServiceLabelPrefix == "" {
			t.ServiceLabelPrefix = defaultServiceLabelPrefix
		}
		if t.TypePrefix == "" {
			t.TypePrefix = defaultTypePrefix
		}
		if t.DraftTemplate != "" {
			t.DraftTemplate = expandHome(t.DraftTemplate)
			if !filepath.IsAbs(t.DraftTemplate) {
				t.DraftTemplate = filepath.Join(filepath.Dir(path), t.DraftTemplate)
			}
		}
		if t.Index == nil {
			t.Index = &Index{}
		}
		if t.Aging == nil {
			t.Aging = &Aging{}
		}
		if err := t.Aging.setDefaults(); err != nil {
			return nil, fmt.Errorf("target %q: %w", t.Name, err)
		}
		switch t.Index.Comments {
		case "":
			t.Index.Comments = defaultCommentsMode
		case CommentsNone, CommentsURLsAndIdentifiers:
		default:
			return nil, fmt.Errorf("target %q: index.comments must be %q or %q, got %q", t.Name, CommentsNone, CommentsURLsAndIdentifiers, t.Index.Comments)
		}
	}

	if cfg.StateDir != "" {
		cfg.StateDir = expandHome(cfg.StateDir)
	}
	if len(cfg.Sources) == 0 {
		cfg.Sources = []Source{{Name: DefaultSourceName, Type: SourceAWSSDKGoV2}, {Name: DefaultWhatsNewName, Type: SourceAWSWhatsNew},
			{Name: DefaultBlogsName, Type: SourceAWSBlogs}, {Name: DefaultAboutAmazonName, Type: SourceAboutAmazon}}
	}
	seenSources := map[string]bool{}
	for i := range cfg.Sources {
		s := &cfg.Sources[i]
		if seenSources[s.Name] {
			return nil, fmt.Errorf("config %s: duplicate source %q", path, s.Name)
		}
		seenSources[s.Name] = true
		if !namePattern.MatchString(s.Name) {
			return nil, fmt.Errorf("config %s: source name %q must be lowercase letters, digits, dashes, and underscores", path, s.Name)
		}
		if err := s.setDefaults(); err != nil {
			return nil, fmt.Errorf("config %s: %w", path, err)
		}
	}

	for i := range cfg.Targets {
		t := &cfg.Targets[i]
		switch {
		case t.Operations == OperationsNone:
		case t.Operations == "":
			for _, s := range cfg.Sources {
				if s.Type == SourceAWSSDKGoV2 {
					t.Operations = s.Name
					break
				}
			}
			if t.Operations == "" {
				t.Operations = OperationsNone
			}
		case !seenSources[t.Operations]:
			return nil, fmt.Errorf("target %q: operations names unknown source %q", t.Name, t.Operations)
		}
	}

	return &cfg, nil
}

// Target returns the named target. If name is empty and there is exactly one target, it returns that one.
func (c *Config) Target(name string) (*Target, error) {
	if name == "" {
		if len(c.Targets) == 1 {
			return &c.Targets[0], nil
		}
		names := make([]string, 0, len(c.Targets))
		for _, t := range c.Targets {
			names = append(names, t.Name)
		}
		return nil, fmt.Errorf("multiple targets configured (%s); use --target", strings.Join(names, ", "))
	}
	for i := range c.Targets {
		if c.Targets[i].Name == name {
			return &c.Targets[i], nil
		}
	}
	return nil, fmt.Errorf("no target named %q", name)
}

// NamesDataPath returns the absolute path of the names data file, or "" if there is no checkout.
func (t *Target) NamesDataPath() string {
	if t.Checkout == "" {
		return ""
	}
	if filepath.IsAbs(t.NamesData) {
		return t.NamesData
	}
	return filepath.Join(t.Checkout, t.NamesData)
}

// DefaultPath finds the config file: ./avizor.hcl, then $XDG_CONFIG_HOME/avizor/avizor.hcl.
func DefaultPath() (string, error) {
	if _, err := os.Stat(configFileName); err == nil {
		return configFileName, nil
	}
	dir, err := xdgDir("XDG_CONFIG_HOME", ".config")
	if err != nil {
		return "", err
	}
	p := filepath.Join(dir, stateDirName, configFileName)
	if _, err := os.Stat(p); err != nil {
		if errors.Is(err, os.ErrNotExist) {
			return "", fmt.Errorf("no config found at ./%s or %s; use --config", configFileName, p)
		}
		return "", err
	}
	return p, nil
}

// DefaultStateDir returns $XDG_DATA_HOME/avizor, usually ~/.local/share/avizor.
func DefaultStateDir() (string, error) {
	dir, err := xdgDir("XDG_DATA_HOME", filepath.Join(".local", "share"))
	if err != nil {
		return "", err
	}
	return filepath.Join(dir, stateDirName), nil
}

func xdgDir(env, fallback string) (string, error) {
	if v := os.Getenv(env); v != "" && filepath.IsAbs(v) {
		return v, nil
	}
	home, err := os.UserHomeDir()
	if err != nil {
		return "", fmt.Errorf("finding home directory: %w", err)
	}
	return filepath.Join(home, fallback), nil
}

func expandHome(p string) string {
	if p == "~" || strings.HasPrefix(p, "~/") {
		if home, err := os.UserHomeDir(); err == nil {
			return filepath.Join(home, strings.TrimPrefix(p, "~"))
		}
	}
	return p
}

// IndexPath returns where a target's index lives under stateDir: index/<target>.db. Indexes have their own directory so
// target names can't collide with other state files such as items.db.
func IndexPath(stateDir, target string) string {
	return filepath.Join(stateDir, "index", target+".db")
}

// ItemsPath returns where pulled items live under stateDir.
func ItemsPath(stateDir string) string {
	return filepath.Join(stateDir, "items.db")
}

// MigrateIndex moves a target's index from its pre-index-directory location, <state>/<target>.db, if it exists there
// and not at IndexPath. SQLite's -wal and -shm files move with it.
func MigrateIndex(stateDir, target string) error {
	legacy := filepath.Join(stateDir, target+".db")
	dst := IndexPath(stateDir, target)
	if _, err := os.Stat(legacy); err != nil {
		return nil
	}
	if _, err := os.Stat(dst); err == nil {
		return nil
	}
	if err := os.MkdirAll(filepath.Dir(dst), 0o700); err != nil {
		return err
	}
	for _, suffix := range []string{"", "-wal", "-shm"} {
		if err := os.Rename(legacy+suffix, dst+suffix); err != nil && !errors.Is(err, os.ErrNotExist) {
			return fmt.Errorf("moving index %s to %s: %w", legacy+suffix, dst+suffix, err)
		}
	}
	return nil
}
