mock_provider "aws" {
  mock_data "aws_partition" {
    defaults = { partition = "aws" }
  }
  mock_data "aws_caller_identity" {
    defaults = { account_id = "123456789012" }
  }
  mock_data "aws_region" {
    defaults = { name = "eu-west-2" }
  }
  mock_data "aws_iam_policy_document" {
    defaults = { json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}" }
  }
  mock_resource "aws_iam_role" {
    defaults = { arn = "arn:aws:iam::123456789012:role/mock" }
  }
  mock_resource "aws_kms_key" {
    defaults = { arn = "arn:aws:kms:eu-west-2:123456789012:key/mock" }
  }
  mock_resource "aws_launch_template" {
    defaults = { id = "lt-0123456789abcdef0", latest_version = 1 }
  }
  mock_resource "aws_eks_cluster" {
    defaults = {
      identity              = [{ oidc = [{ issuer = "https://oidc.eks.eu-west-2.amazonaws.com/id/MOCK" }] }]
      certificate_authority = [{ data = "bW9jaw==" }]
    }
  }
}

mock_provider "tls" {
  mock_data "tls_certificate" {
    defaults = { certificates = [{ sha1_fingerprint = "9e99a48a9960b14926bb7f3b02e22da2b0ab7280" }] }
  }
}

variables {
  cluster_name = "test-eks"
  vpc_id       = "vpc-0123456789abcdef0"
  subnet_ids   = ["subnet-aaaa", "subnet-bbbb"]
}

run "private_endpoint_by_default" {
  command = plan

  assert {
    condition     = aws_eks_cluster.this.vpc_config[0].endpoint_public_access == false
    error_message = "API endpoint must be private by default."
  }

  assert {
    condition     = aws_eks_cluster.this.vpc_config[0].endpoint_private_access == true
    error_message = "Private endpoint access must be on."
  }
}

run "secrets_encrypted_with_rotating_kms_key" {
  command = plan

  assert {
    condition     = contains(aws_eks_cluster.this.encryption_config[0].resources, "secrets")
    error_message = "Kubernetes secrets must use envelope encryption."
  }

  assert {
    condition     = aws_kms_key.secrets.enable_key_rotation
    error_message = "KMS key rotation must be enabled."
  }
}

run "audit_logging_enabled" {
  command = plan

  assert {
    condition     = aws_cloudwatch_log_group.cluster.retention_in_days >= 365
    error_message = "Control plane logs should be kept for at least a year."
  }

  assert {
    condition     = contains(aws_eks_cluster.this.enabled_cluster_log_types, "audit")
    error_message = "Audit logs must be enabled."
  }
}

run "access_entries_not_aws_auth" {
  command = plan

  variables {
    admin_principal_arns = ["arn:aws:iam::123456789012:role/PlatformAdmins"]
  }

  assert {
    condition     = aws_eks_cluster.this.access_config[0].authentication_mode == "API"
    error_message = "Cluster should use access entries (API mode)."
  }

  assert {
    condition     = aws_eks_cluster.this.access_config[0].bootstrap_cluster_creator_admin_permissions == false
    error_message = "The creator should not get hidden admin rights."
  }

  assert {
    condition     = length(aws_eks_access_policy_association.admin) == 1
    error_message = "Admin principal should get one access policy association."
  }
}

run "nodes_enforce_imdsv2_and_encrypted_disks" {
  command = plan

  assert {
    condition     = aws_launch_template.node["system"].metadata_options[0].http_tokens == "required"
    error_message = "IMDSv2 must be required."
  }

  assert {
    condition     = aws_launch_template.node["system"].metadata_options[0].http_put_response_hop_limit == 1
    error_message = "IMDS hop limit should be 1 to block pod access."
  }

  assert {
    condition     = aws_launch_template.node["system"].block_device_mappings[0].ebs[0].encrypted == "true"
    error_message = "Node volumes must be encrypted."
  }
}

run "rejects_world_open_api" {
  command = plan

  variables {
    endpoint_public_access = true
    public_access_cidrs    = ["0.0.0.0/0"]
  }

  expect_failures = [var.public_access_cidrs]
}
