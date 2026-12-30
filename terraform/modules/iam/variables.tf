variable "cluster_name" {
  description = "EKS cluster name (used in the service account namespace scoping)"
  type        = string
}

variable "oidc_provider_arn" {
  description = "EKS OIDC provider ARN"
  type        = string
}

variable "oidc_provider_url" {
  description = "EKS OIDC issuer URL"
  type        = string
}

variable "services" {
  description = "Service names to create IRSA roles for"
  type        = list(string)
  default     = ["orchestrator", "assistant", "gateway"]
}

variable "namespace" {
  description = "Kubernetes namespace for the service accounts"
  type        = string
  default     = "yms"
}

variable "rds_secret_arn" {
  description = "Secrets Manager ARN with DB credentials (granted read access)"
  type        = string
  default     = ""
}

variable "tags" {
  type    = map(string)
  default = {}
}
