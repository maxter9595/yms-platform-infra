output "endpoint" {
  description = "RDS endpoint"
  value       = aws_db_instance.this.endpoint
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
