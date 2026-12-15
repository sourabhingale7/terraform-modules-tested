# AWS VPC

Three-tier-ready VPC with public and private subnets across availability zones, NAT gateway modes for cost or high availability, a locked-down default security group and KMS-encrypted VPC flow logs.

## Security defaults

- Public subnets never auto-assign public IPs
- Default security group has no rules (CIS AWS 5.4)
- VPC flow logs to CloudWatch, encrypted with a rotating KMS key (CIS AWS 3.9)
- Flow log role trust is scoped with `aws:SourceAccount` to prevent confused-deputy use
- Optional EKS subnet tags for load balancer discovery

## Usage

```hcl
module "vpc" {
  source = "github.com/sourabhingale7/terraform-modules-tested//modules/aws-vpc?ref=v1.0.0"

  name             = "prod"
  cidr_block       = "10.20.0.0/16"
  azs              = ["eu-west-2a", "eu-west-2b", "eu-west-2c"]
  nat_gateway_mode = "per_az"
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
| [aws_cloudwatch_log_group.flow_logs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_group) | resource |
| [aws_default_security_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/default_security_group) | resource |
| [aws_eip.nat](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eip) | resource |
| [aws_flow_log.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/flow_log) | resource |
| [aws_iam_role.flow_logs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.flow_logs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_internet_gateway.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/internet_gateway) | resource |
| [aws_kms_key.flow_logs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |
| [aws_nat_gateway.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/nat_gateway) | resource |
| [aws_route.private_nat](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_route.public_internet](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_route_table.private](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table) | resource |
| [aws_route_table.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table) | resource |
| [aws_route_table_association.private](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association) | resource |
| [aws_route_table_association.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association) | resource |
| [aws_subnet.private](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet) | resource |
| [aws_subnet.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet) | resource |
| [aws_vpc.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.flow_logs_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.flow_logs_kms](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.flow_logs_write](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/partition) | data source |
| [aws_region.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/region) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| azs | Availability zones to spread subnets across (2 or 3 recommended). | `list(string)` | n/a | yes |
| name | Name prefix applied to every resource. | `string` | n/a | yes |
| cidr\_block | IPv4 CIDR block for the VPC. | `string` | `"10.0.0.0/16"` | no |
| enable\_flow\_logs | Send VPC flow logs to an encrypted CloudWatch log group. | `bool` | `true` | no |
| flow\_log\_retention\_days | Retention for the flow log group (365+ recommended for investigations). | `number` | `365` | no |
| kubernetes\_cluster\_name | If set, subnets are tagged for EKS load balancer discovery. | `string` | `null` | no |
| nat\_gateway\_mode | NAT gateway layout: none, single (cheapest) or per\_az (highly available). | `string` | `"single"` | no |
| private\_subnet\_newbits | Bits added to the VPC prefix for private subnets (e.g. /16 + 4 = /20). | `number` | `4` | no |
| public\_subnet\_newbits | Bits added to the VPC prefix for public subnets (e.g. /16 + 8 = /24). | `number` | `8` | no |
| tags | Tags applied to every resource. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| flow\_log\_group\_name | CloudWatch log group receiving VPC flow logs, if enabled. |
| nat\_gateway\_ids | IDs of the NAT gateways (empty when nat\_gateway\_mode = none). |
| private\_subnet\_cidrs | CIDRs of the private subnets. |
| private\_subnet\_ids | IDs of the private subnets, one per AZ. |
| public\_subnet\_cidrs | CIDRs of the public subnets. |
| public\_subnet\_ids | IDs of the public subnets, one per AZ. |
| vpc\_cidr\_block | CIDR block of the VPC. |
| vpc\_id | ID of the VPC. |
<!-- END_TF_DOCS -->
