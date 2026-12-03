# 1. Virtual Network
resource "azurerm_virtual_network" "vnet" {
  name                = var.vnet_name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = [var.vnet_address_space]
}

# 2. Subnet for Private Endpoints
resource "azurerm_subnet" "snet_endpoints" {
  name                 = "snet-endpoints"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.subnet_endpoints_prefix]
}

# 3. Subnet for Compute/Integration Runtimes
resource "azurerm_subnet" "snet_compute" {
  name                 = "snet-compute"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.subnet_compute_prefix]
}

# 4. Private DNS Zone for Data Lake (DFS)
resource "azurerm_private_dns_zone" "dns_dfs" {
  name                = "privatelink.dfs.core.windows.net"
  resource_group_name = var.resource_group_name
}

resource "azurerm_private_dns_zone" "dns_kv" {
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = var.resource_group_name
}

# 4. Private DNS Zone for Data Lake (DFS) Link
resource "azurerm_private_dns_zone_virtual_network_link" "dns_dfs_link" {
  name                  = "link-dfs-vnet"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.dns_dfs.name
  virtual_network_id    = azurerm_virtual_network.vnet.id
}

# 5. Private DNS Zone for Key Vault Link
resource "azurerm_private_dns_zone_virtual_network_link" "dns_kv_link" {
  name                  = "link-kv-vnet"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.dns_kv.name
  virtual_network_id    = azurerm_virtual_network.vnet.id
}

# 6. Private DNS Zone for Azure OpenAI
resource "azurerm_private_dns_zone" "dns_openai" {
  name                = "privatelink.openai.azure.com"
  resource_group_name = var.resource_group_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "dns_openai_link" {
  name                  = "link-openai-vnet"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.dns_openai.name
  virtual_network_id    = azurerm_virtual_network.vnet.id
}

# 7. Private DNS Zone for AI Search
resource "azurerm_private_dns_zone" "dns_search" {
  name                = "privatelink.search.windows.net"
  resource_group_name = var.resource_group_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "dns_search_link" {
  name                  = "link-search-vnet"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.dns_search.name
  virtual_network_id    = azurerm_virtual_network.vnet.id
}

# 8. Dedicated Subnet for AI Foundry Agents
resource "azurerm_subnet" "snet_agents" {
  name                 = "snet-agents"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.3.0/24"]

  delegation {
    name = "foundry-agent-delegation"
    service_delegation {
      name    = "Microsoft.App/environments"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }
}

# 9. Private DNS Zone for AI Foundry Services
resource "azurerm_private_dns_zone" "dns_foundry" {
  name                = "privatelink.services.ai.azure.com"
  resource_group_name = var.resource_group_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "dns_foundry_link" {
  name                  = "link-foundry-vnet"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.dns_foundry.name
  virtual_network_id    = azurerm_virtual_network.vnet.id
}

# 10. Private DNS Zone for Cosmos DB (Agent Memory)
resource "azurerm_private_dns_zone" "dns_cosmos" {
  name                = "privatelink.documents.azure.com"
  resource_group_name = var.resource_group_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "dns_cosmos_link" {
  name                  = "link-cosmos-vnet"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.dns_cosmos.name
  virtual_network_id    = azurerm_virtual_network.vnet.id
}