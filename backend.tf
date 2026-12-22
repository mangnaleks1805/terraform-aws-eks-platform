terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.80"
    }
  }

  # Optional shared remote state extension (requires pre-created S3 bucket; not provisioned here).
  # Uses Terraform >= 1.10 native S3 lockfiles instead of deprecated DynamoDB locking.
  # backend "s3" {
  #   bucket       = "<unique-tf-state-bucket>"
  #   key          = "eks-platform/terraform.tfstate"
  #   region       = "ap-south-1"
  #   encrypt      = true
  #   use_lockfile = true
  # }
}
