output "endpoint" {
  description = "RDS endpoint"
  value       = aws_db_instance.this.endpoint
}

output "engine_version" {
  description = "RDS engine version"
  value       = aws_db_instance.this.engine_version
}

output "storage_encrypted" {
  description = "Whether storage encryption is enabled"
  value       = aws_db_instance.this.storage_encrypted
}

output "multi_az" {
  description = "Whether Multi-AZ is enabled"
  value       = aws_db_instance.this.multi_az
}

output "port" {
  description = "RDS port"
  value       = aws_db_instance.this.port
}

output "secret_arn" {
  description = "Secrets Manager secret ARN with the DB credentials"
  value       = aws_secretsmanager_secret.this.arn
}

output "security_group_id" {
  description = "RDS security group id"
  value       = aws_security_group.this.id
}
