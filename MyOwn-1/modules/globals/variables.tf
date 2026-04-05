variable "location_name" {
  default     = "North Europe"
  type        = string
  description = "Azure region for resources."
}

variable "subscription_details" {
  type        = map(string)
  sensitive   = true
  description = "Map with keys: subscription_id, tenant_id, client_id, client_secret. Set via tfvars (not committed) or environment."
}
