# Configure the AWS Provider
provider "aws" {
  region = "eu-central-1"
}

# Terraform Configuration Block - Setup S3 as backend for state-files
terraform {
  backend "s3" {
    bucket         = "jwessel-terraform-states"
    key            = "github-repo/terraform-actions-template/prod/terraform.state"
    region         = "eu-central-1"
    dynamodb_table = "jwessel-terraform-statelock"
  }
}