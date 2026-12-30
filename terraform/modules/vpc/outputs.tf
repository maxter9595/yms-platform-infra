output "vpc_id" {
  description = "VPC id"
  value       = aws_vpc.this.id
}

output "name" {
  description = "VPC name"
  value       = var.name
}

output "cidr_block" {
  description = "VPC CIDR block"
  value       = aws_vpc.this.cidr_block
}

output "public_subnet_ids" {
  description = "Public subnet ids"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "Private subnet ids"
  value       = aws_subnet.private[*].id
}

output "default_security_group_id" {
  description = "Default security group id"
  value       = aws_security_group.default.id
}
