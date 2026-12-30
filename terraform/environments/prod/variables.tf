variable "region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "prod"
}

variable "vpc_cidr" {
  type    = string
  default = "10.2.0.0/16"
}

variable "availability_zones" {
  type    = list(string)
  default = ["eu-west-1a", "eu-west-1b", "eu-west-1c"]
}

variable "eks_instance_types" {
  type    = list(string)
  default = ["t3.large"]
}

variable "eks_desired_size" {
  type    = number
  default = 3
}

variable "eks_min_size" {
  type    = number
  default = 2
}

variable "eks_max_size" {
  type    = number
  default = 10
}

variable "rds_instance_class" {
  type    = string
  default = "db.t3.small"
}

variable "rds_multi_az" {
  type    = bool
  default = true
}

variable "redis_node_type" {
  type    = string
  default = "cache.t3.small"
}

variable "redis_num_cache_clusters" {
  type    = number
  default = 2
}

variable "namespace" {
  type    = string
  default = "yms"
}

variable "github_org" {
  type    = string
  default = "maxter9595"
}

variable "tags" {
  type    = map(string)
  default = {}
}
