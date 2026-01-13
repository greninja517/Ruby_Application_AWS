terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.15.0"
    }
  }
}

# Provide default tags for all the resources required by ruby-app
provider "aws" {
  region = "ap-south-1"
  default_tags {
    tags = {
      app = "ruby"
    }
  }
}


