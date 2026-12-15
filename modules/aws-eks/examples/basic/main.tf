provider "aws" {
  region = "eu-west-2"
}

module "vpc" {
  source = "../../../aws-vpc"

  name                    = "eks-demo"
  azs                     = ["eu-west-2a", "eu-west-2b", "eu-west-2c"]
  kubernetes_cluster_name = "eks-demo"
}

module "eks" {
  source = "../../"

  cluster_name = "eks-demo"
  vpc_id       = module.vpc.vpc_id
  subnet_ids   = module.vpc.private_subnet_ids

  node_groups = {
    system = {
      instance_types = ["t3.large"]
      min_size       = 2
      max_size       = 3
      desired_size   = 2
      labels         = { role = "system" }
    }
    spot = {
      instance_types = ["m6i.large", "m5.large"]
      capacity_type  = "SPOT"
      min_size       = 0
      max_size       = 5
      desired_size   = 1
    }
  }

  tags = { Environment = "dev" }
}

output "cluster_name" {
  description = "Cluster name."
  value       = module.eks.cluster_name
}

output "configure_kubectl" {
  description = "Command to configure kubectl."
  value       = "aws eks update-kubeconfig --region eu-west-2 --name ${module.eks.cluster_name}"
}
