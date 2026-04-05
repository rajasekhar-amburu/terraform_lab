variable "subscription_id" {
  type        = string
  description = "Azure subscription ID."
}

variable "tenant_id" {
  type        = string
  description = "Azure AD tenant ID."
}

variable "client_id" {
  type        = string
  description = "Azure service principal client ID."
}

variable "client_secret" {
  type        = string
  sensitive   = true
  description = "Azure service principal client secret."
}

variable "admin_password" {
  type        = string
  sensitive   = true
  description = "Windows VM administrator password."
}

variable "number_of_subnets" {
  type    = number
  default = 3
  validation {
    condition     = var.number_of_subnets < 5
    error_message = "No of subnets should be less than 5"
  }
}

variable "number_of_ips" {
  type    = number
  default = 3
}

variable "number_of_nics" {
  type    = number
  default = 3
}

variable "number_of_vms" {
  type    = number
  default = 3
}
