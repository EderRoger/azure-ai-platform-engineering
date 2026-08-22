variable "resource_group_name" {
  type        = string
  description = "Name of the resource group."
}

variable "location" {
  type        = string
  description = "Azure region for resources."
}

variable "vnet_name" {
  type        = string
  description = "Name of the Virtual Network."
  default     = "vnet-landingzone-dev"
}

variable "vnet_address_space" {
  type        = string
  description = "CIDR block for the VNet."
  default     = "10.0.0.0/16"
}

variable "subnet_endpoints_prefix" {
  type        = string
  description = "CIDR block for Private Endpoints subnet."
  default     = "10.0.1.0/24"
}

variable "subnet_compute_prefix" {
  type        = string
  description = "CIDR block for Compute subnet."
  default     = "10.0.2.0/24"
}