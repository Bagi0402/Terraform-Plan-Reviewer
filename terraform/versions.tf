terraform {
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Where Terraform remembers what it has built
  backend "s3" {
    bucket       = "tf-plan-reviewer-state-df62d49e"
    key          = "sample/terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = "ap-southeast-2"

  default_tags {
    tags = {
      Project = "terraform-plan-reviewer"
    }
  }
}
