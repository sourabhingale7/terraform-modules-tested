package test

import (
	"fmt"
	"os"
	"strings"
	"testing"

	"github.com/gruntwork-io/terratest/modules/aws"
	"github.com/gruntwork-io/terratest/modules/random"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// TestAwsS3SecureIntegration deploys the aws-s3-secure module into a real
// account, checks the live bucket settings and destroys everything again.
// It only runs when RUN_INTEGRATION=true and AWS credentials are present.
func TestAwsS3SecureIntegration(t *testing.T) {
	skipUnlessIntegration(t)
	t.Parallel()

	region := envOr("AWS_REGION", "eu-west-2")
	bucket := fmt.Sprintf("tmt-it-%s", strings.ToLower(random.UniqueId()))

	opts := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir:    "../modules/aws-s3-secure",
		TerraformBinary: terraformBinary(),
		Vars: map[string]interface{}{
			"bucket_name":   bucket,
			"force_destroy": true,
			"tags":          map[string]string{"Purpose": "terratest"},
		},
		EnvVars: map[string]string{"AWS_DEFAULT_REGION": region},
		NoColor: true,
	})

	defer terraform.Destroy(t, opts)
	terraform.InitAndApply(t, opts)

	assert.Equal(t, bucket, terraform.Output(t, opts, "bucket_id"))

	// Versioning really is on in AWS, not just in the plan.
	status := aws.GetS3BucketVersioning(t, region, bucket)
	assert.Equal(t, "Enabled", status)

	// The bucket policy must reject plain HTTP.
	policy := aws.GetS3BucketPolicy(t, region, bucket)
	require.Contains(t, policy, "aws:SecureTransport")

	// An apply straight after the first one must be a no-op (idempotency).
	exitCode := terraform.PlanExitCode(t, opts)
	assert.Equal(t, 0, exitCode, "second plan should show no changes")
}

func skipUnlessIntegration(t *testing.T) {
	t.Helper()
	if os.Getenv("RUN_INTEGRATION") != "true" {
		t.Skip("set RUN_INTEGRATION=true to run tests that create real cloud resources")
	}
}

func envOr(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}
