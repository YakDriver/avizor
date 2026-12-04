package enrich

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestSchemaFacts(t *testing.T) {
	t.Parallel()

	checkout := t.TempDir()
	dir := filepath.Join(checkout, "internal", "service", "x")
	if err := os.MkdirAll(dir, 0o755); err != nil {
		t.Fatal(err)
	}
	src := `package x

func resourceThing() *schema.Resource {
	return &schema.Resource{
		Schema: map[string]*schema.Schema{
			"deployment_type": {
				Type:             schema.TypeString,
				ValidateDiagFunc: enum.Validate[awstypes.DeploymentType](),
			},
			"throughput_capacity": {
				Type:         schema.TypeInt,
				ValidateFunc: validation.IntInSlice([]int{128, 256, 6144}),
			},
			names.AttrName: {
				Type:         schema.TypeString,
				ValidateFunc: validation.StringLenBetween(1, 64),
			},
			"mode": &schema.Schema{
				Type:         schema.TypeString,
				ValidateFunc: validation.StringInSlice(awstypes.Mode("").Values(), false),
			},
			"block": {
				Elem: &schema.Resource{
					Schema: map[string]*schema.Schema{
						"iops": &schema.Schema{
							ValidateFunc: validation.IntBetween(0, 2400000),
						},
					},
				},
			},
		},
	}
}

var _ = stringvalidator.OneOf("a", "b")
`
	if err := os.WriteFile(filepath.Join(dir, "thing.go"), []byte(src), 0o644); err != nil {
		t.Fatal(err)
	}
	e := &Enricher{Checkout: checkout}
	ws := []Work{{Kind: WorkNewEnumValue, Subject: "DeploymentType", EnumUses: []EnumUse{{File: "internal/service/x/thing.go", Line: 8, Validated: true}}}}
	limits := e.schemaFacts(ws)
	if got := ws[0].EnumUses[0].Argument; got != "deployment_type" {
		t.Errorf("enum use argument = %q, want deployment_type", got)
	}
	var got []string
	for _, l := range limits {
		got = append(got, l.Argument+" "+l.Code)
	}
	want := []string{
		"throughput_capacity validation.IntInSlice([]int{128, 256, 6144})",
		"iops validation.IntBetween(0, 2400000)",
		` stringvalidator.OneOf("a", "b")`,
	}
	if strings.Join(got, "\n") != strings.Join(want, "\n") {
		t.Errorf("limits =\n%s\nwant (no lengths, no SDK values)\n%s", strings.Join(got, "\n"), strings.Join(want, "\n"))
	}
}

func TestEnumAcceptance(t *testing.T) {
	t.Parallel()

	validated := []EnumUse{{File: "a.go", Line: 1, Validated: true}}
	for _, tc := range []struct {
		name   string
		uses   []EnumUse
		av     *Availability
		want   string
		phrase string
	}{
		{"pending", validated, &Availability{Status: Pending, ItemVersion: "v1.75.0", ProviderVersion: "v1.74.6"}, EnumAcceptedAfterBump, "rejects them until the target requires v1.75.0 (it has v1.74.6)"},
		{"available", validated, &Availability{Status: Available, ProviderVersion: "v1.76.0"}, EnumAcceptedNow, "accepts them at v1.76.0"},
		{"unvalidated", []EnumUse{{File: "a.go", Line: 1}}, &Availability{Status: Available}, "", "doesn't validate with it"},
		{"unused", nil, nil, "", "doesn't use the SDK's enum type"},
	} {
		ws := []Work{{Kind: WorkNewEnumValue, Subject: "T", Values: []string{"A", "B"}, EnumSearched: true, EnumUses: tc.uses}}
		enumAcceptance(ws, tc.av)
		if ws[0].EnumAccepted != tc.want || !strings.Contains(ws[0].Basis, tc.phrase) {
			t.Errorf("%s: accepted %q, basis %q; want %q and %q", tc.name, ws[0].EnumAccepted, ws[0].Basis, tc.want, tc.phrase)
		}
	}
}
