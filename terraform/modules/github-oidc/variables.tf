variable "github_org" {
  description = "GitHub organization / user"
  type        = string
  default     = "maxter9595"
}

variable "repo_pattern" {
  description = "GitHub repo pattern for the OIDC trust (e.g. * for all repos)"
  type        = string
  default     = "*"
}

variable "branch" {
  description = "Branch allowed to assume the role"
  type        = string
  default     = "main"
}

variable "role_name" {
  description = "GitHub Actions IAM role name"
  type        = string
  default     = "github-actions-yms-platform"
}

variable "tags" {
  type    = map(string)
  default = {}
}
