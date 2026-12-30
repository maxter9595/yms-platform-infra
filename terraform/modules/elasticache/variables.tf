variable "name" {
  description = "ElastiCache cluster id"
  type        = string
}

variable "subnet_ids" {
  description = "Private subnets for the cache subnet group"
  type        = list(string)
}

variable "vpc_id" {
  description = "VPC id (for the security group)"
  type        = string
}

variable "node_type" {
  type    = string
  default = "cache.t3.micro"
}

variable "num_cache_clusters" {
  type    = number
  default = 1
}

variable "tags" {
  type    = map(string)
  default = {}
}
