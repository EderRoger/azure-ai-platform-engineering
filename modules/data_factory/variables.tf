variable "resource_group_name" {
  type        = string
  description = "Name of the resource group."
}

variable "location" {
  type        = string
  description = "Azure region for resources."
}

variable "adf_name" {
  type        = string
  description = "Name of the Azure Data Factory."
}

variable "data_lake_id" {
  type        = string
  description = "The Azure Resource ID of the ADLS Gen2 Storage Account."
}