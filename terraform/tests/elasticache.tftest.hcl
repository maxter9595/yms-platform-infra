mock_provider "aws" {}

run "redis_encrypted_cluster" {
  command = plan

  module {
    source = "../modules/elasticache"
  }

  variables {
    name               = "yms-dev"
    subnet_ids         = ["subnet-111", "subnet-222"]
    vpc_id             = "vpc-123"
    node_type          = "cache.t3.micro"
    num_cache_clusters = 2
  }

  assert {
    condition     = aws_elasticache_replication_group.this.engine == "redis"
    error_message = "ElastiCache engine should be redis"
  }

  assert {
    condition     = aws_elasticache_replication_group.this.engine_version == "7.1"
    error_message = "ElastiCache should use Redis 7.1"
  }

  assert {
    condition     = tobool(aws_elasticache_replication_group.this.at_rest_encryption_enabled)
    error_message = "At-rest encryption must be enabled"
  }

  assert {
    condition     = tobool(aws_elasticache_replication_group.this.transit_encryption_enabled)
    error_message = "In-transit encryption must be enabled"
  }

  assert {
    condition     = aws_elasticache_replication_group.this.num_cache_clusters == 2
    error_message = "num_cache_clusters should be passed through"
  }

  assert {
    condition     = aws_elasticache_replication_group.this.node_type == "cache.t3.micro"
    error_message = "node_type should be passed through"
  }

  assert {
    condition     = aws_elasticache_subnet_group.this.name == "yms-dev"
    error_message = "Subnet group name should equal var.name"
  }

  assert {
    condition     = aws_security_group.this.name == "yms-dev-redis-sg"
    error_message = "Security group should be named <name>-redis-sg"
  }
}
