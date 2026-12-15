# terraform-modules-tested

[![ci](https://github.com/sourabhingale7/terraform-modules-tested/actions/workflows/ci.yml/badge.svg)](https://github.com/sourabhingale7/terraform-modules-tested/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.7-7B42BC?logo=terraform)

Production-grade Terraform modules for **AWS** and **Azure** networking, Kubernetes and storage, with secure defaults and a full test pipeline: native `terraform test` with mocked providers, Terratest, TFLint, Checkov, auto-generated docs, semantic version releases and Infracost cost estimates on every pull request.

## Modules

| Module | Cloud | What it builds | Unit tests |
|---|---|---|---|
| [`aws-vpc`](modules/aws-vpc) | AWS | Multi-AZ VPC, public/private subnets, NAT (none/single/per-AZ), KMS-encrypted flow logs | 6 |
| [`aws-eks`](modules/aws-eks) | AWS | Private EKS, KMS secrets encryption, access entries, IRSA, IMDSv2-only node groups | 6 |
| [`aws-s3-secure`](modules/aws-s3-secure) | AWS | S3 with public access block, SSE-KMS, TLS-only policy, versioning, lifecycle, Object Lock | 6 |
| [`azure-vnet`](modules/azure-vnet) | Azure | VNet, subnet map, NSG per subnet with deny-all inbound, diagnostics | 7 |
| [`azure-aks`](modules/azure-aks) | Azure | Private AKS, Entra ID + Azure RBAC, workload identity, Cilium, Defender for Containers | 7 |
| [`azure-storage-secure`](modules/azure-storage-secure) | Azure | Storage with Entra-only auth, default-deny firewall, double encryption, private endpoint | 6 |

Each module folder has its own README with the security defaults, a usage snippet, a runnable `examples/basic` and generated input/output tables.

## How the modules fit together

```mermaid
flowchart LR
  subgraph AWS
    VPC[aws-vpc] --> EKS[aws-eks]
    S3[aws-s3-secure]
  end
  subgraph Azure
    VNET[azure-vnet] --> AKS[azure-aks]
    VNET --> ST[azure-storage-secure]
  end
```

## Testing pyramid

| Layer | Tool | Runs | Needs cloud credentials |
|---|---|---|---|
| Formatting | `terraform fmt -check` | every push and PR | no |
| Static analysis | TFLint (terraform, aws and azurerm rulesets) | every push and PR | no |
| Security scanning | Checkov | every push and PR | no |
| Unit tests | `terraform test` with `mock_provider` (38 tests) | every push and PR, one job per module | no |
| Example validation | Terratest `TestExamplesValidate` | every push and PR | no |
| Integration tests | Terratest: real `apply`, live checks, idempotency, `destroy` | on demand and weekly | yes, through OIDC |
| Cost | Infracost diff comment | every PR touching `modules/` | Infracost API key only |

The unit tests check behaviour, not just syntax. Examples:

- the EKS API endpoint is private by default, and `0.0.0.0/0` is rejected as an allowed CIDR
- every Azure NSG ends with a deny-all inbound rule at priority 4096
- the S3 bucket blocks all four public access paths and enforces SSE-KMS
- AKS has local accounts disabled and Azure RBAC enabled
- invalid input (bad CIDRs, bucket names, NAT modes, node pool names) fails validation

```text
tests/eks.tftest.hcl... pass
  run "private_endpoint_by_default"... pass
  run "secrets_encrypted_with_rotating_kms_key"... pass
  run "audit_logging_enabled"... pass
  run "access_entries_not_aws_auth"... pass
  run "nodes_enforce_imdsv2_and_encrypted_disks"... pass
  run "rejects_world_open_api"... pass
Success! 6 passed, 0 failed.
```

## Using a module

Pin to a release tag:

```hcl
module "vpc" {
  source = "github.com/sourabhingale7/terraform-modules-tested//modules/aws-vpc?ref=v1.0.0"

  name = "prod"
  azs  = ["eu-west-2a", "eu-west-2b", "eu-west-2c"]
}
```

## Local development

```bash
pip install pre-commit && pre-commit install   # fmt, validate, tflint, terraform-docs, checkov, gitleaks

# Unit tests for one module (no cloud account needed)
cd modules/aws-vpc && terraform init -backend=false && terraform test

# Validate every example with Terratest
cd test && go mod tidy && go test -v -run TestExamplesValidate ./...

# Integration tests: create and destroy real resources
export RUN_INTEGRATION=true AWS_REGION=eu-west-2 ARM_SUBSCRIPTION_ID=<subscription-id>
cd test && go test -v -timeout 60m -run Integration ./...
```

## Deploying an example

```bash
cd modules/aws-eks/examples/basic
terraform init
terraform plan -out tfplan
terraform apply tfplan
# ...
terraform destroy
```

Rough costs if you leave things running (London regions, on-demand, Dec 2026):

| Example | Approx. cost |
|---|---|
| `aws-vpc` (single NAT) | ~£30/month, mostly the NAT gateway |
| `aws-eks` (2 x t3.large + 1 spot) | ~£160/month incl. control plane |
| `azure-aks` (Free tier, 1 x D2s_v5 + 1 x D4s_v5) | ~£170/month |
| `aws-s3-secure`, `azure-storage-secure`, `azure-vnet` | pennies at demo scale |

Always `terraform destroy` after a demo.

## CI setup for integration tests

The `integration` workflow uses OIDC federation, so no cloud keys are stored in GitHub:

- **AWS**: create an IAM role trusting `token.actions.githubusercontent.com` for this repo and set the `AWS_ROLE_ARN` repository variable.
- **Azure**: create an app registration with a federated credential for this repo, then set `AZURE_CLIENT_ID`, `AZURE_TENANT_ID` and `AZURE_SUBSCRIPTION_ID` repository variables.
- **Infracost**: add an `INFRACOST_API_KEY` secret (free key from infracost.io).

## Releases

Versions follow [SemVer](https://semver.org). Tag `vX.Y.Z` on `main` and the `release` workflow publishes a GitHub release with generated notes.

## License

MIT
