package enrich

import (
	"fmt"
	"go/ast"
	"go/parser"
	"go/token"
	"os"
	"path/filepath"
	"slices"
	"strings"
)

// Enum acceptance, for a new enum value validated with the SDK type: the provider accepts the new values now, or only
// once it requires the item's SDK version.
const (
	EnumAcceptedNow       = "now"
	EnumAcceptedAfterBump = "after_bump"
)

// Limit is a hardcoded validator in a provider file that uses a new enum value's SDK type: a value list or range
// (validation.IntInSlice, int64validator.Between, stringvalidator.OneOf, ...), not a length. A launch that adds enum
// values often raises limits too, which the model may not show. It's a fact about the code; whether it needs to change
// is the reader's call.
type Limit struct {
	File string `json:"file"`
	Line int    `json:"line"`
	// Argument is the Terraform name of the schema entry the validator is in, or "".
	Argument string `json:"argument,omitempty"`
	Code     string `json:"code"`
}

// limitFuncs are the value validators, by package.
var limitFuncs = map[string][]string{
	"validation":       {"IntBetween", "IntAtLeast", "IntAtMost", "IntInSlice", "IntDivisibleBy", "FloatBetween", "FloatAtLeast", "FloatAtMost", "StringInSlice"},
	"int32validator":   {"Between", "AtLeast", "AtMost", "OneOf"},
	"int64validator":   {"Between", "AtLeast", "AtMost", "OneOf"},
	"float32validator": {"Between", "AtLeast", "AtMost", "OneOf"},
	"float64validator": {"Between", "AtLeast", "AtMost", "OneOf"},
	"stringvalidator":  {"OneOf", "OneOfCaseInsensitive"},
}

// maxLimitCode is how much of a validator call a Limit quotes.
const maxLimitCode = 120

// schemaFacts sets the Argument of each enum use, and returns the hardcoded limits in the files that use a new enum
// value's SDK type, by file and line.
func (e *Enricher) schemaFacts(ws []Work) []Limit {
	var files []string
	for _, w := range ws {
		for _, u := range w.EnumUses {
			if !slices.Contains(files, u.File) {
				files = append(files, u.File)
			}
		}
	}
	slices.Sort(files)
	attrs := attrConstants(e.Checkout)
	var out []Limit
	for _, f := range files {
		src, err := os.ReadFile(filepath.Join(e.Checkout, f))
		if err != nil {
			continue
		}
		fset := token.NewFileSet()
		file, err := parser.ParseFile(fset, f, src, parser.SkipObjectResolution)
		if err != nil {
			continue
		}
		keys := schemaKeys(fset, file, attrs)
		for i := range ws {
			for j, u := range ws[i].EnumUses {
				if u.File == f {
					ws[i].EnumUses[j].Argument = keys.at(u.Line)
				}
			}
		}
		ast.Inspect(file, func(n ast.Node) bool {
			call, ok := n.(*ast.CallExpr)
			if !ok || !isLimit(call) {
				return true
			}
			code := strings.Join(strings.Fields(string(src[fset.Position(call.Pos()).Offset:fset.Position(call.End()).Offset])), " ")
			if validatedRE.MatchString(code) || strings.Contains(code, ".Values()") {
				// enum.Values[T]() or T("").Values(): the SDK type's values, so not hardcoded.
				return false
			}
			if len(code) > maxLimitCode {
				code = code[:maxLimitCode] + "…"
			}
			line := fset.Position(call.Pos()).Line
			out = append(out, Limit{File: f, Line: line, Argument: keys.at(line), Code: code})
			return false
		})
	}
	return out
}

func isLimit(call *ast.CallExpr) bool {
	s, ok := call.Fun.(*ast.SelectorExpr)
	if !ok {
		return false
	}
	x, ok := s.X.(*ast.Ident)
	return ok && slices.Contains(limitFuncs[x.Name], s.Sel.Name)
}

// keySpans are a file's schema entries: map entries keyed by an attribute name whose value is a composite literal.
type keySpans []keySpan

type keySpan struct {
	start, end int
	name       string
}

func schemaKeys(fset *token.FileSet, f *ast.File, attrs map[string]string) keySpans {
	var out keySpans
	ast.Inspect(f, func(n ast.Node) bool {
		kv, ok := n.(*ast.KeyValueExpr)
		if !ok || !isSchemaKey(kv.Key) {
			return true
		}
		v := kv.Value
		if u, ok := v.(*ast.UnaryExpr); ok && u.Op == token.AND {
			v = u.X // "mode": &schema.Schema{...}
		}
		if _, ok := v.(*ast.CompositeLit); !ok {
			return true
		}
		out = append(out, keySpan{fset.Position(kv.Pos()).Line, fset.Position(kv.End()).Line, keyName(kv.Key, attrs)})
		return true
	})
	return out
}

// at is the name of the innermost schema entry spanning line, or "".
func (ks keySpans) at(line int) string {
	best := -1
	for i, k := range ks {
		if k.start <= line && line <= k.end && (best < 0 || k.start >= ks[best].start) {
			best = i
		}
	}
	if best < 0 {
		return ""
	}
	return ks[best].name
}

// enumAcceptance sets, for each new enum value work validated with the SDK type, whether the provider accepts the
// values now or only after the SDK bump, and its basis to say so.
func enumAcceptance(ws []Work, av *Availability) {
	for i := range ws {
		w := &ws[i]
		if w.Kind != WorkNewEnumValue || !w.EnumSearched {
			continue
		}
		validated := slices.ContainsFunc(w.EnumUses, func(u EnumUse) bool { return u.Validated })
		values := list(w.Values)
		them := "them"
		if len(w.Values) == 1 {
			them = "it"
		}
		switch {
		case len(w.EnumUses) == 0:
			w.Basis = fmt.Sprintf("new values %s; the provider doesn't use the SDK's enum type", values)
		case !validated:
			w.Basis = fmt.Sprintf("new values %s; the provider uses the SDK's enum type but doesn't validate with it, so check how it validates", values)
		case av != nil && av.Status == Pending:
			w.EnumAccepted = EnumAcceptedAfterBump
			w.Basis = fmt.Sprintf("new values %s; the provider validates with the SDK's enum type, which rejects %s until the target requires %s (it has %s)", values, them, av.ItemVersion, av.ProviderVersion)
		case av != nil && av.Status == Available:
			w.EnumAccepted = EnumAcceptedNow
			w.Basis = fmt.Sprintf("new values %s; the provider validates with the SDK's enum type, which accepts %s at %s", values, them, av.ProviderVersion)
		}
	}
}
