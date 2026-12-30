mock_provider "aws" {}

run "defaults_naming_and_subnets" {
  command = plan

  module {
    source = "../modules/vpc"
  }

  variables {
    name = "yms-dev"
  }

  assert {
    condition     = output.name == "yms-dev"
    error_message = "VPC name should equal var.name"
  }

  assert {
    condition     = output.cidr_block == "10.0.0.0/16"
    error_message = "VPC should use the default CIDR 10.0.0.0/16"
  }

  assert {
    condition     = length(aws_subnet.public) == 3
    error_message = "Expected 3 public subnets (one per AZ)"
  }

  assert {
    condition     = length(aws_subnet.private) == 3
    error_message = "Expected 3 private subnets (one per AZ)"
  }

  assert {
    condition     = aws_vpc.this.tags["Name"] == "yms-dev"
    error_message = "VPC Name tag should equal var.name"
  }
}

run "custom_cidr_and_tags" {
  command = plan

  module {
    source = "../modules/vpc"
  }

  variables {
    name       = "yms-prod"
    cidr_block = "10.2.0.0/16"
    tags = {
      Environment = "prod"
    }
  }

  assert {
    condition     = output.cidr_block == "10.2.0.0/16"
    error_message = "Custom CIDR should be respected"
  }

  assert {
    condition     = aws_vpc.this.tags["Environment"] == "prod"
    error_message = "Custom tags should be merged into the VPC"
  }

  assert {
    condition     = aws_vpc.this.tags["Name"] == "yms-prod"
    error_message = "Name tag should still be set alongside custom tags"
  }
}
