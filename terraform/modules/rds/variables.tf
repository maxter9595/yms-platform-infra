variable "name" {
  description = "RDS instance identifier"
  type        = string
}

variable "subnet_ids" {
  description = "Private subnets for the DB subnet group"
  type        = list(string)
}

variable "vpc_id" {
  description = "VPC id (for the security group)"
  type        = string
}

variable "instance_class" {
  type    = string
  default = "db.t3.micro"
}

variable "multi_az" {
  type    = bool
  default = false
}

variable "db_name" {
  type    = string
  default = "yms"
}

variable "tags" {
  type    = map(string)
  default = {}
}
