# AWS EKS

EKS cluster with a private API endpoint, KMS envelope encryption for secrets, full control plane logging, EKS access entries instead of the `aws-auth` ConfigMap, IRSA and hardened managed node groups.

## Security defaults

- Private API endpoint by default; a public endpoint cannot be opened to `0.0.0.0/0`
- Kubernetes secrets and control plane logs encrypted with a rotating KMS key
- All five control plane log types on, kept for 365 days
- Access entries (API mode) with no hidden cluster-creator admin
- Nodes require IMDSv2 with hop limit 1, so pods cannot steal node credentials
- Encrypted gp3 node volumes, SSM access instead of SSH
- OIDC provider for IRSA, plus the Pod Identity agent add-on

## Usage

```hcl
module "eks" {
  source = "github.com/sourabhingale7/terraform-modules-tested//modules/aws-eks?ref=v1.0.0"

  cluster_name = "platform"
  vpc_id       = module.vpc.vpc_id
  subnet_ids   = module.vpc.private_subnet_ids

  admin_principal_arns = ["arn:aws:iam::123456789012:role/PlatformAdmins"]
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
| tls | >= 4.0 |

## Providers

| Name | Version |
|------|---------|
| aws | >= 5.40, < 6.0 |
| tls | >= 4.0 |

## Resources

| Name | Type |
|------|------|
| [aws_cloudwatch_log_group.cluster](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_group) | resource |
| [aws_eks_access_entry.admin](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_access_entry) | resource |
| [aws_eks_access_policy_association.admin](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_access_policy_association) | resource |
| [aws_eks_addon.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_addon) | resource |
| [aws_eks_cluster.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_cluster) | resource |
| [aws_eks_node_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_node_group) | resource |
| [aws_iam_openid_connect_provider.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_openid_connect_provider) | resource |
| [aws_iam_role.cluster](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.node](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy_attachment.cluster](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.node](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_kms_alias.secrets](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_alias) | resource |
| [aws_kms_key.secrets](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |
| [aws_launch_template.node](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/launch_template) | resource |
| [aws_security_group.cluster](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.cluster_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.kms](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.node_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/partition) | data source |
| [aws_region.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/region) | data source |
| [tls_certificate.oidc](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/data-sources/certificate) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cluster\_name | Name of the EKS cluster. | `string` | n/a | yes |
| subnet\_ids | Private subnet IDs for the control plane ENIs and worker nodes. | `list(string)` | n/a | yes |
| vpc\_id | VPC the cluster runs in. | `string` | n/a | yes |
| admin\_principal\_arns | IAM role/user ARNs granted cluster-admin through EKS access entries. | `list(string)` | `[]` | no |
| control\_plane\_log\_types | Control plane log types sent to CloudWatch. | `list(string)` | <pre>[<br/>  "api",<br/>  "audit",<br/>  "authenticator",<br/>  "controllerManager",<br/>  "scheduler"<br/>]</pre> | no |
| endpoint\_public\_access | Expose the Kubernetes API publicly. Keep false in production and reach it over VPN/bastion. | `bool` | `false` | no |
| kubernetes\_version | Kubernetes minor version. | `string` | `"1.31"` | no |
| log\_retention\_days | Retention for the control plane log group (365+ recommended for audit). | `number` | `365` | no |
| node\_groups | Managed node groups keyed by name. | <pre>map(object({<br/>    instance_types = list(string)<br/>    capacity_type  = optional(string, "ON_DEMAND")<br/>    min_size       = number<br/>    max_size       = number<br/>    desired_size   = number<br/>    disk_size_gb   = optional(number, 50)<br/>    labels         = optional(map(string), {})<br/>    taints = optional(list(object({<br/>      key    = string<br/>      value  = optional(string)<br/>      effect = string<br/>    })), [])<br/>  }))</pre> | <pre>{<br/>  "system": {<br/>    "desired_size": 2,<br/>    "instance_types": [<br/>      "t3.large"<br/>    ],<br/>    "max_size": 4,<br/>    "min_size": 2<br/>  }<br/>}</pre> | no |
| public\_access\_cidrs | CIDRs allowed to reach a public API endpoint. Ignored when endpoint\_public\_access = false. | `list(string)` | `[]` | no |
| tags | Tags applied to every resource. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| cluster\_certificate\_authority\_data | Base64 CA bundle for the cluster. |
| cluster\_endpoint | Kubernetes API endpoint. |
| cluster\_name | Name of the EKS cluster. |
| cluster\_security\_group\_id | Security group EKS created for the control plane and nodes. |
| kms\_key\_arn | KMS key encrypting Kubernetes secrets. |
| node\_role\_arn | IAM role used by managed node groups. |
| oidc\_issuer\_url | OIDC issuer URL of the cluster. |
| oidc\_provider\_arn | ARN of the IAM OIDC provider, for IRSA trust policies. |
<!-- END_TF_DOCS -->
