package test

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
)

// TestExamplesValidate runs `terraform init` and `terraform validate` on every
// example. It needs no cloud credentials, so it runs on every pull request.
func TestExamplesValidate(t *testing.T) {
	t.Parallel()

	examples, err := filepath.Glob("../modules/*/examples/*")
	if err != nil {
		t.Fatal(err)
	}
	if len(examples) == 0 {
		t.Fatal("no examples found")
	}

	for _, dir := range examples {
		dir := dir
		info, err := os.Stat(dir)
		if err != nil || !info.IsDir() {
			continue
		}

		t.Run(dir, func(t *testing.T) {
			t.Parallel()

			opts := &terraform.Options{
				TerraformDir:    dir,
				TerraformBinary: terraformBinary(),
				NoColor:         true,
			}
			terraform.InitAndValidate(t, opts)
		})
	}
}

func terraformBinary() string {
	if bin := os.Getenv("TERRATEST_TERRAFORM_BINARY"); bin != "" {
		return bin
	}
	return "terraform"
}
