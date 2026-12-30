variable "repository_names" {
  description = "ECR repository names (orchestrator, assistant, gateway)"
  type        = list(string)
  default     = ["orchestrator", "assistant", "gateway"]
}

variable "tags" {
  type    = map(string)
  default = {}
}
