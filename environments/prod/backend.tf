terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.60"
    }
  }

  # Uncomment after running bootstrap/ to enable S3 + DynamoDB state locking
  # backend "s3" {
  #   bucket         = "<your-unique-tf-state-bucket>"
  #   key            = "prod/terraform.tfstate"
  #   region         = "ap-south-1"
  #   dynamodb_table = "terraform-state-locks"
  #   encrypt        = true
  # }
}
