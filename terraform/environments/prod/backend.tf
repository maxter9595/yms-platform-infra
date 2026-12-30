terraform {
  backend "s3" {
    bucket         = "yms-platform-tfstate"
    key            = "prod/terraform.tfstate"
    region         = "eu-west-1"
    dynamodb_table = "yms-platform-tfstate-lock"
    encrypt        = true
  }
}
