variable "resource_group_name" {
  type        = string
  description = "Name of the resource group."
}

variable "location" {
  type        = string
  description = "Azure region for resources."
}

variable "identity_name" {
  type        = string
  description = "Name of the User-Assigned Managed Identity."
}

variable "key_vault_name" {
  type        = string
  description = "Name of the Key Vault (must be globally unique, max 24 chars)."
}

variable "tenant_id" {
  type        = string
  description = "Azure Active Directory Tenant ID."
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID where Key Vault Private Endpoint will be attached."
}

variable "dns_zone_kv_id" {
  type        = string
  description = "Resource ID of the Private DNS zone for Key Vault."
}