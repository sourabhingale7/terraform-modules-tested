package test

import (
	"fmt"
	"os"
	"strings"
	"testing"

	"github.com/gruntwork-io/terratest/modules/random"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

// TestAzureVnetIntegration deploys the azure-vnet module through a small
// fixture that also creates the resource group, then destroys it.
// Needs RUN_INTEGRATION=true and ARM_SUBSCRIPTION_ID (plus az login or OIDC).
func TestAzureVnetIntegration(t *testing.T) {
	skipUnlessIntegration(t)
	if os.Getenv("ARM_SUBSCRIPTION_ID") == "" {
		t.Skip("ARM_SUBSCRIPTION_ID not set")
	}
	t.Parallel()

	suffix := strings.ToLower(random.UniqueId())

	opts := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir:    "fixtures/azure-vnet",
		TerraformBinary: terraformBinary(),
		Vars: map[string]interface{}{
			"suffix":   suffix,
			"location": envOr("ARM_LOCATION", "uksouth"),
		},
		NoColor: true,
	})

	defer terraform.Destroy(t, opts)
	terraform.InitAndApply(t, opts)

	subnets := terraform.OutputMap(t, opts, "subnet_ids")
	assert.Len(t, subnets, 2)

	nsgs := terraform.OutputMap(t, opts, "nsg_ids")
	assert.Len(t, nsgs, 2, "every subnet should have an NSG")
	assert.Contains(t, nsgs["app"], fmt.Sprintf("vnet-it-%s-app-nsg", suffix))
}
