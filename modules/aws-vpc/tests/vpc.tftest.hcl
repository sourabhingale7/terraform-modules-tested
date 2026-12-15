mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = { account_id = "123456789012" }
  }
  mock_data "aws_region" {
    defaults = { name = "eu-west-2" }
  }
  mock_data "aws_partition" {
    defaults = { partition = "aws" }
  }
  mock_resource "aws_iam_role" {
    defaults = { arn = "arn:aws:iam::123456789012:role/mock" }
  }
  mock_resource "aws_kms_key" {
    defaults = { arn = "arn:aws:kms:eu-west-2:123456789012:key/mock" }
  }
  mock_resource "aws_cloudwatch_log_group" {
    defaults = { arn = "arn:aws:logs:eu-west-2:123456789012:log-group:mock" }
  }
  mock_data "aws_iam_policy_document" {
    defaults = { json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}" }
  }
}

variables {
  name = "test-vpc"
  azs  = ["eu-west-2a", "eu-west-2b", "eu-west-2c"]
}

run "defaults_create_three_tier_layout" {
  command = plan

  assert {
    condition     = length(aws_subnet.public) == 3 && length(aws_subnet.private) == 3
    error_message = "Expected one public and one private subnet per AZ."
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 1
    error_message = "single NAT mode should create exactly one NAT gateway."
  }

  assert {
    condition     = alltrue([for s in aws_subnet.public : s.map_public_ip_on_launch == false])
    error_message = "Public subnets must not auto-assign public IPs."
  }

  assert {
    condition     = length(aws_flow_log.this) == 1
    error_message = "Flow logs should be on by default."
  }

  assert {
    condition     = aws_kms_key.flow_logs[0].enable_key_rotation == true
    error_message = "Flow log KMS key must rotate."
  }
}

run "subnets_do_not_overlap" {
  command = plan

  assert {
    condition     = length(distinct(concat(output.public_subnet_cidrs, output.private_subnet_cidrs))) == 6
    error_message = "Subnet CIDRs must be unique."
  }
}

run "per_az_nat_for_high_availability" {
  command = plan

  variables {
    nat_gateway_mode = "per_az"
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 3
    error_message = "per_az mode should create one NAT gateway per AZ."
  }
}

run "no_nat_and_no_flow_logs" {
  command = plan

  variables {
    nat_gateway_mode = "none"
    enable_flow_logs = false
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 0 && length(aws_route.private_nat) == 0
    error_message = "none mode should create no NAT gateways or NAT routes."
  }

  assert {
    condition     = length(aws_flow_log.this) == 0
    error_message = "Flow logs should be skipped when disabled."
  }
}

run "eks_discovery_tags" {
  command = plan

  variables {
    kubernetes_cluster_name = "platform"
  }

  assert {
    condition     = aws_subnet.private[0].tags["kubernetes.io/role/internal-elb"] == "1"
    error_message = "Private subnets should carry the internal-elb tag."
  }
}

run "rejects_bad_nat_mode" {
  command = plan

  variables {
    nat_gateway_mode = "two"
  }

  expect_failures = [var.nat_gateway_mode]
}
