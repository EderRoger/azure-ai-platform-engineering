# 1. ADLS Gen2 Storage Account
resource "azurerm_storage_account" "adls" {
  name                     = var.storage_account_name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"
  is_hns_enabled           = true # Enables Hierarchical Namespace (Data Lake Gen2)

  # SECURITY GUARDRAIL: Block public internet
  public_network_access_enabled = false

  identity {
    type = "SystemAssigned"
  }
}

# 2. Raw Data Container
resource "azurerm_storage_container" "raw" {
  name                  = "raw-data"
  storage_account_id    = azurerm_storage_account.adls.id
  container_access_type = "private"
}

# 3. Private Endpoint for Data Lake (DFS Sub-resource)
resource "azurerm_private_endpoint" "dfs_pe" {
  name                = "pe-adls-dfs"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.subnet_id

  private_service_connection {
    name                           = "psc-adls-dfs"
    private_connection_resource_id = azurerm_storage_account.adls.id
    is_manual_connection           = false
    subresource_names              = ["dfs"] # "dfs" is required for Data Lake Gen2
  }

  private_dns_zone_group {
    name                 = "dfs-dns-zone-group"
    private_dns_zone_ids = [var.dns_zone_dfs_id]
  }
}