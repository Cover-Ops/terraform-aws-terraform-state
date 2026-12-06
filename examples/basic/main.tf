# Acme's Terraform state bucket in Mumbai, with S3-native locking.
locals {
  project     = "acme"
  environment = "production"
  owner       = "platform@acme.example"
}

provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = {
      Project     = local.project
      Environment = local.environment
      Owner       = local.owner
      CostCentre  = "engineering"
      ManagedBy   = "terraform"
    }
  }
}

module "terraform_state" {
  source = "../.."
  # After publishing: source = "github.com/Cover-Ops/terraform-aws-terraform-state?ref=v0.1.0"

  project     = local.project
  environment = local.environment
  owner       = local.owner
}

output "backend_config" {
  value = module.terraform_state.backend_config
}
