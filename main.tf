# 1. Resource Group
resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}

# 2. Networking Module
module "networking" {
  source                 = "./modules/networking"
  resource_group_name    = azurerm_resource_group.rg.name
  location               = azurerm_resource_group.rg.location
  vnet_name              = "vnet-landingzone-dev"
  vnet_address_space     = "10.0.0.0/16"
  subnet_endpoints_prefix = "10.0.1.0/24"
  subnet_compute_prefix   = "10.0.2.0/24"
}

# 3. Identity & Key Vault Module
module "identity_security" {
  source              = "./modules/identity_security"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  identity_name       = "id-ai-platform-dev"
  key_vault_name      = "kv-aiplatform-${var.environment}-8a4e86"
  tenant_id           = var.tenant_id
  subnet_id           = module.networking.endpoints_subnet_id
  dns_zone_kv_id      = module.networking.dns_zone_kv_id
}

# 4. Data Lake Module
module "data_lake" {
  source               = "./modules/data_lake"
  resource_group_name  = azurerm_resource_group.rg.name
  location             = azurerm_resource_group.rg.location
  storage_account_name = "stadls${var.environment}01"
  subnet_id            = module.networking.endpoints_subnet_id
  dns_zone_dfs_id      = module.networking.dns_zone_dfs_id
}