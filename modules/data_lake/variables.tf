variable "resource_group_name" {
  type        = string
  description = "Name of the resource group."
}

variable "location" {
  type        = string
  description = "Azure region for resources."
}

variable "storage_account_name" {
  type        = string
  description = "Name of ADLS Gen2 Storage Account (globally unique, lowercase alphanumerics only)."
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID where ADLS Private Endpoint will be attached."
}

variable "dns_zone_dfs_id" {
  type        = string
  description = "Resource ID of the Private DNS zone for DFS (Data Lake)."
}