provider "aws" {
  region = "eu-west-2"
}

module "artifacts" {
  source = "../../"

  bucket_name           = "acme-demo-artifacts-eu-west-2"
  transition_to_ia_days = 60
  force_destroy         = true # demo only

  tags = { Environment = "dev" }
}

output "bucket_arn" {
  description = "ARN of the bucket."
  value       = module.artifacts.bucket_arn
}
