# 1. The Data Factory Instance with Managed VNet
resource "azurerm_data_factory" "adf" {
  name                            = var.adf_name
  location                        = var.location
  resource_group_name             = var.resource_group_name
  
  # This single boolean creates the isolated Microsoft Managed VNet
  managed_virtual_network_enabled = true

  # Grants ADF an identity to authenticate with your Data Lake
  identity {
    type = "SystemAssigned"
  }
}

# 2. Azure Integration Runtime (The Compute Engine)
resource "azurerm_data_factory_integration_runtime_azure" "managed_ir" {
  name                    = "ir-managed-vnet"
  data_factory_id         = azurerm_data_factory.adf.id
  location                = var.location
  
  # Forces the compute engine to spin up inside the Managed VNet
  virtual_network_enabled = true
}

# 3. Managed Private Endpoint (The secure bridge to your Data Lake)
resource "azurerm_data_factory_managed_private_endpoint" "pe_adls" {
  name               = "mpe-adls-dfs"
  data_factory_id    = azurerm_data_factory.adf.id
  target_resource_id = var.data_lake_id
  subresource_name   = "dfs" # Connects specifically to the Data Lake API

  depends_on = [azurerm_data_factory_integration_runtime_azure.managed_ir]
}