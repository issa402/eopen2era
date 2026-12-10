provider "aws" {
  region              = var.aws_region
  allowed_account_ids = [var.target_account_id]

  default_tags {
    tags = merge({
      Application = "Opengear Lighthouse"
      Environment = var.environment
      ManagedBy   = "Terraform"
      Repository  = var.repository_name
    }, var.tags)
  }
}

data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

data "aws_availability_zones" "available" {
  state = "available"
}
