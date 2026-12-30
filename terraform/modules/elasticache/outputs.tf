output "endpoint" {
  description = "ElastiCache primary endpoint"
  value       = aws_elasticache_replication_group.this.primary_endpoint_address
}

output "port" {
  description = "ElastiCache port"
  value       = aws_elasticache_replication_group.this.port
}

output "security_group_id" {
  description = "ElastiCache security group id"
  value       = aws_security_group.this.id
}
