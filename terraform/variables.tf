variable "tailnet" {
  type        = string
  description = "Tailnet name"
  default     = null
}

variable "operator_oauth_description" {
  type        = string
  description = "Label for the OAuth client used by the Kubernetes operator."
  default     = "ts-fde-kubernetes-operator"
}
