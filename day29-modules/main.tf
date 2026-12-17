terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-southeast-2"
}

module "portfolio_logs" {
  source      = "./modules/secure-bucket"
  bucket_name = "cercy-module-lab-20261217"
}

output "logs_bucket_arn" {
  value = module.portfolio_logs.bucket_arn
}
