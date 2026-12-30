mock_provider "aws" {}

run "dev_single_az_encrypted_postgres" {
  command = plan

  module {
    source = "../modules/rds"
  }

  variables {
    name           = "yms-dev"
    subnet_ids     = ["subnet-111", "subnet-222"]
    vpc_id         = "vpc-123"
    instance_class = "db.t3.micro"
    multi_az       = false
  }

  assert {
    condition     = aws_db_instance.this.engine == "postgres"
    error_message = "RDS engine should be postgres"
  }

  assert {
    condition     = aws_db_instance.this.engine_version == "16.4"
    error_message = "RDS should use PostgreSQL 16.4"
  }

  assert {
    condition     = aws_db_instance.this.storage_encrypted == true
    error_message = "Storage encryption must be enabled"
  }

  assert {
    condition     = aws_db_instance.this.multi_az == false
    error_message = "dev should be single-AZ"
  }
}

run "prod_multi_az" {
  command = plan

  module {
    source = "../modules/rds"
  }

  variables {
    name           = "yms-prod"
    subnet_ids     = ["subnet-111", "subnet-222"]
    vpc_id         = "vpc-123"
    instance_class = "db.t3.small"
    multi_az       = true
  }

  assert {
    condition     = aws_db_instance.this.multi_az == true
    error_message = "prod should be multi-AZ"
  }

  assert {
    condition     = aws_db_instance.this.storage_encrypted == true
    error_message = "Storage encryption must be enabled in prod"
  }

  assert {
    condition     = aws_db_instance.this.engine_version == "16.4"
    error_message = "RDS should use PostgreSQL 16.4"
  }
}
