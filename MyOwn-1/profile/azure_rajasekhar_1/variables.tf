variable "vNet_Address_Space" {
  default = "10.0.0.0/16"
  type    = string
}

variable "azure_subscription_details" {
  type        = map(string)
  sensitive   = true
  description = "subscription_id, tenant_id, client_id, client_secret"
}