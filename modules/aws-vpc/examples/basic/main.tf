provider "aws" {
  region = "eu-west-2"
}

module "vpc" {
  source = "../../"

  name                    = "demo"
  cidr_block              = "10.20.0.0/16"
  azs                     = ["eu-west-2a", "eu-west-2b"]
  nat_gateway_mode        = "single"
  kubernetes_cluster_name = "demo-eks"

  tags = {
    Environment = "dev"
    Owner       = "platform"
  }
}

output "vpc_id" {
  description = "ID of the VPC."
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "Private subnet IDs."
  value       = module.vpc.private_subnet_ids
}
