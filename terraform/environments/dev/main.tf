terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "aws" {
  region = var.region
}

module "vpc" {
  source             = "../../modules/vpc"
  name               = "yms-${var.environment}"
  cidr_block         = var.vpc_cidr
  availability_zones = var.availability_zones
  tags               = var.tags
}

module "eks" {
  source         = "../../modules/eks"
  cluster_name   = "yms-${var.environment}"
  subnet_ids     = module.vpc.private_subnet_ids
  instance_types = var.eks_instance_types
  desired_size   = var.eks_desired_size
  min_size       = var.eks_min_size
  max_size       = var.eks_max_size
  tags           = var.tags
}

module "ecr" {
  source           = "../../modules/ecr"
  repository_names = ["orchestrator", "assistant", "gateway"]
  tags             = var.tags
}

module "rds" {
  source         = "../../modules/rds"
  name           = "yms-${var.environment}"
  subnet_ids     = module.vpc.private_subnet_ids
  vpc_id         = module.vpc.vpc_id
  instance_class = var.rds_instance_class
  multi_az       = var.rds_multi_az
  tags           = var.tags
}

module "elasticache" {
  source             = "../../modules/elasticache"
  name               = "yms-${var.environment}"
  subnet_ids         = module.vpc.private_subnet_ids
  vpc_id             = module.vpc.vpc_id
  node_type          = var.redis_node_type
  num_cache_clusters = var.redis_num_cache_clusters
  tags               = var.tags
}

module "iam" {
  source            = "../../modules/iam"
  cluster_name      = module.eks.cluster_name
  oidc_provider_arn = module.eks.oidc_provider_arn
  oidc_provider_url = module.eks.oidc_provider_url
  services          = ["orchestrator", "assistant", "gateway"]
  namespace         = var.namespace
  rds_secret_arn    = module.rds.secret_arn
  tags              = var.tags
}

module "github_oidc" {
  source     = "../../modules/github-oidc"
  github_org = var.github_org
  role_name  = "github-actions-${var.environment}"
  tags       = var.tags
}
