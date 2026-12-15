# AWS S3 (secure bucket)

S3 bucket with every guardrail on by default: public access blocked, ACLs disabled, SSE-KMS with bucket keys, TLS-only bucket policy, versioning and lifecycle housekeeping.

## Security defaults

- All four public access block settings on; ACLs disabled with `BucketOwnerEnforced`
- SSE-KMS with a dedicated rotating key, or bring your own key
- Bucket policy denies plain HTTP, TLS below 1.2 and uploads without KMS
- Versioning on, old versions expire, incomplete multipart uploads cleaned up
- Optional governance-mode Object Lock and server access logging

## Usage

```hcl
module "bucket" {
  source = "github.com/sourabhingale7/terraform-modules-tested//modules/aws-s3-secure?ref=v1.0.0"

  bucket_name = "acme-prod-artifacts-eu-west-2"
}
```

A runnable example is in [`examples/basic`](examples/basic).

## Tests

```bash
terraform init -backend=false
terraform test   # plan-level tests with mocked providers, no cloud account needed
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.7.0 |
| aws | >= 5.40, < 6.0 |

## Providers

| Name | Version |
|------|---------|
| aws | >= 5.40, < 6.0 |

## Resources

| Name | Type |
|------|------|
| [aws_kms_alias.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_alias) | resource |
| [aws_kms_key.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |
| [aws_s3_bucket.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_lifecycle_configuration.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_lifecycle_configuration) | resource |
| [aws_s3_bucket_logging.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_logging) | resource |
| [aws_s3_bucket_object_lock_configuration.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_object_lock_configuration) | resource |
| [aws_s3_bucket_ownership_controls.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_ownership_controls) | resource |
| [aws_s3_bucket_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_policy) | resource |
| [aws_s3_bucket_public_access_block.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_public_access_block) | resource |
| [aws_s3_bucket_server_side_encryption_configuration.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_server_side_encryption_configuration) | resource |
| [aws_s3_bucket_versioning.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_versioning) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.bucket](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.kms](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/partition) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| bucket\_name | Globally unique bucket name. | `string` | n/a | yes |
| access\_log\_bucket | Bucket that receives server access logs. Its policy must allow logging.s3.amazonaws.com to write. Null disables access logging. | `string` | `null` | no |
| force\_destroy | Allow terraform destroy to delete a non-empty bucket. Only for test environments. | `bool` | `false` | no |
| kms\_key\_arn | Existing KMS key ARN. Null creates a dedicated key with rotation. | `string` | `null` | no |
| noncurrent\_version\_expiration\_days | Delete old object versions after this many days. | `number` | `90` | no |
| object\_lock\_days | Governance-mode object lock retention in days. Null disables (cannot be enabled later). | `number` | `null` | no |
| tags | Tags applied to every resource. | `map(string)` | `{}` | no |
| transition\_to\_ia\_days | Move current objects to STANDARD\_IA after this many days. Null disables. | `number` | `30` | no |
| versioning\_enabled | Keep object versions (recommended for anything you cannot recreate). | `bool` | `true` | no |

## Outputs

| Name | Description |
|------|-------------|
| bucket\_arn | ARN of the bucket. |
| bucket\_id | Name of the bucket. |
| kms\_key\_arn | KMS key used for default encryption. |
<!-- END_TF_DOCS -->
