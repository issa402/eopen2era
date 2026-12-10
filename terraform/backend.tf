terraform {
  # Supply the approved S3 settings at init time:
  # terraform init -backend-config=backend.hcl
  backend "s3" {}
}
