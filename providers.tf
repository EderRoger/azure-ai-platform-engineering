terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azapi = {
      source  = "Azure/azapi"
      version = "~> 2.0"
    }
  }

}

provider "azapi" {
  subscription_id = var.subscription_id
}

# This is the block Terraform is complaining about!
provider "azurerm" {
  # The features block is absolutely required by the AzureRM provider
  features {
    resource_group {
      # Optional: Prevents accidental deletion of resource groups that still contain resources
      prevent_deletion_if_contains_resources = false
    }
    key_vault {
      purge_soft_delete_on_destroy    = true
      recover_soft_deleted_key_vaults = true
    }
  }

  # This tells the provider which subscription to use from your terraform.tfvars
  subscription_id = var.subscription_id
}