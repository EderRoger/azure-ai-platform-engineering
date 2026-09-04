variable "resource_group_name" {
  type        = string
  description = "Main resource group name."
  default     = "rg-enterprise-ai-dev"
}

variable "location" {
  type        = string
  description = "Azure region to deploy resources."
  default     = "eastus"
}

variable "environment" {
  type        = string
  description = "Environment name (dev, staging, prod)."
  default     = "dev"
}

variable "tenant_id" {
  type        = string
  description = "Your Azure AD Tenant ID."
}

variable "subscription_id" {
  type        = string
  description = "Your Azure Subscription ID."
}