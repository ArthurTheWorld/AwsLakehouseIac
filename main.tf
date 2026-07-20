terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Backend remoto - descomente e ajuste após criar o bucket de state manualmente
  # backend "s3" {
  #   bucket = "seu-bucket-de-state-terraform"
  #   key    = "aws-lakehouse-iac/dev/terraform.tfstate"
  #   region = "us-east-1"
  # }
}

provider "aws" {
  region = var.aws_region
}

data "aws_caller_identity" "current" {}

module "s3" {
  source         = "./modules/s3"
  project_name   = var.project_name
  environment    = var.environment
  account_suffix = substr(data.aws_caller_identity.current.account_id, -6, 6)
}

module "iam" {
  source       = "./modules/iam"
  project_name = var.project_name
  environment  = var.environment
  bucket_arn   = module.s3.bucket_arn
}

module "glue" {
  source        = "./modules/glue"
  project_name  = var.project_name
  environment   = var.environment
  bucket_name   = module.s3.bucket_name
  glue_role_arn = module.iam.glue_role_arn
}

module "secrets" {
  source       = "./modules/secrets"
  project_name = var.project_name
  environment  = var.environment
}
