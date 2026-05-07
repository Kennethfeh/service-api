terraform {
  required_version = ">= 1.9.0"

  backend "s3" {
    bucket         = "strak-tfstate-333323340430"
    key            = "service-api/dev/terraform.tfstate"
    region         = "ap-northeast-2"
    dynamodb_table = "tfstate-lock"
    encrypt        = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.70"
    }
  }
}
