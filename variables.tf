variable "aws_region" {
  description = "AWS region for the VPC and EKS cluster"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project prefix for resource naming"
  type        = string
  default     = "platform"
}

variable "environment" {
  description = "Environment label (e.g., dev)"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.10.0.0/16"
}

variable "azs" {
  description = "Availability Zones for subnets"
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b"]
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs (IGW & NAT Gateway)"
  type        = list(string)
  default     = ["10.10.1.0/24", "10.10.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDRs (EKS control plane ENIs & worker nodes)"
  type        = list(string)
  default     = ["10.10.11.0/24", "10.10.12.0/24"]
}

variable "cluster_version" {
  description = "Supported Amazon EKS Kubernetes version"
  type        = string
  default     = "1.36"
}

variable "single_nat_gateway" {
  description = "Use one NAT Gateway to reduce cost (false creates one per AZ)"
  type        = bool
  default     = true
}
