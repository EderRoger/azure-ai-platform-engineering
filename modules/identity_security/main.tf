# 1. Central Managed Identity for App / Platform
resource "azurerm_user_assigned_identity" "platform_identity" {
  name                = var.identity_name
  location            = var.location
  resource_group_name = var.resource_group_name
}

# 2. Azure Key Vault
resource "azurerm_key_vault" "kv" {
  name                        = var.key_vault_name
  location                    = var.location
  resource_group_name         = var.resource_group_name
  tenant_id                   = var.tenant_id
  sku_name                    = "standard"
  enable_rbac_authorization   = true
  public_network_access_enabled = false # Blocked from public internet
  purge_protection_enabled      = false # kept false for dev/test environments, enable in prod
  soft_delete_retention_days    = 7 # kept the minimum for dev/test environments, increase in prod
}

# 3. Private Endpoint for Key Vault
resource "azurerm_private_endpoint" "kv_pe" {
  name                = "pe-${var.key_vault_name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.subnet_id

  private_service_connection {
    name                           = "psc-keyvault"
    private_connection_resource_id = azurerm_key_vault.kv.id
    is_manual_connection           = false
    subresource_names              = ["vault"]
  }

  private_dns_zone_group {
    name                 = "kv-dns-zone-group"
    private_dns_zone_ids = [var.dns_zone_kv_id]
  }
}