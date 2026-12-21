provider "aws" {
  region = var.aws_region
}

locals {
  name_prefix = "${var.project_name}-${var.environment}"
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

module "vpc" {
  source = "../../modules/vpc"

  name_prefix          = local.name_prefix
  vpc_cidr             = var.vpc_cidr
  azs                  = var.azs
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  cluster_name         = "${local.name_prefix}-eks"
  single_nat_gateway   = false
  tags                 = local.common_tags
}

module "eks" {
  source = "../../modules/eks"

  cluster_name        = "${local.name_prefix}-eks"
  vpc_id              = module.vpc.vpc_id
  private_subnet_ids  = module.vpc.private_subnet_ids
  public_access_cidrs = var.public_access_cidrs
  node_instance_types = ["t3.large"]
  capacity_type       = "ON_DEMAND"
  desired_size        = 3
  min_size            = 3
  max_size            = 10
  tags                = local.common_tags
}

module "rds" {
  source = "../../modules/rds"

  identifier                 = "${local.name_prefix}-postgres"
  vpc_id                     = module.vpc.vpc_id
  private_subnet_ids         = module.vpc.private_subnet_ids
  allowed_security_group_ids = [module.eks.cluster_security_group_id]
  instance_class             = "db.t3.small"
  allocated_storage          = 50
  multi_az                   = true
  tags                       = local.common_tags
}
