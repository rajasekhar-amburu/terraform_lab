variable "subscription_id" {
  type        = string
  description = "Azure subscription ID (set via tfvars or TF_VAR_subscription_id)."
}

variable "tenant_id" {
  type        = string
  description = "Azure AD tenant ID."
}

variable "client_id" {
  type        = string
  description = "Azure service principal / app registration client ID."
}

variable "client_secret" {
  type        = string
  sensitive   = true
  description = "Azure service principal client secret."
}

variable "admin_password" {
  type        = string
  sensitive   = true
  description = "Windows VM local administrator password."
}
