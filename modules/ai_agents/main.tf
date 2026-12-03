# 1. Azure AI Foundry Project (Hub)
resource "azurerm_cognitive_account" "foundry_hub" {
  name                          = var.foundry_name
  location                      = var.location
  resource_group_name           = var.resource_group_name
  kind                          = "AIServices"
  sku_name                      = "S0"
  custom_subdomain_name         = var.foundry_name
  public_network_access_enabled = false

  identity {
    type = "SystemAssigned"
  }
}

# 2. Private Endpoint for AI Foundry
resource "azurerm_private_endpoint" "pe_foundry" {
  name                = "pe-foundry"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.endpoints_subnet_id

  private_service_connection {
    name                           = "psc-foundry"
    private_connection_resource_id = azurerm_cognitive_account.foundry_hub.id
    is_manual_connection           = false
    subresource_names              = ["account"]
  }

  private_dns_zone_group {
    name                 = "foundry-dns-group"
    private_dns_zone_ids = [var.dns_zone_foundry_id]
  }
}

# 3. Cosmos DB Account for Agent Memory
resource "azurerm_cosmosdb_account" "agent_state" {
  name                          = "cosmos-agent-dev-5740"
  location                      = var.location
  resource_group_name           = var.resource_group_name
  offer_type                    = "Standard"
  kind                          = "GlobalDocumentDB"
  public_network_access_enabled = false
  local_authentication_enabled  = false

  consistency_policy {
    consistency_level = "Session"
  }

  geo_location {
    location          = var.location
    failover_priority = 0
  }
}

# 4. Private Endpoint for Cosmos DB
resource "azurerm_private_endpoint" "pe_cosmos" {
  name                = "pe-cosmos-agent"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.endpoints_subnet_id

  private_service_connection {
    name                           = "psc-cosmos"
    private_connection_resource_id = azurerm_cosmosdb_account.agent_state.id
    is_manual_connection           = false
    subresource_names              = ["Sql"]
  }

  private_dns_zone_group {
    name                 = "cosmos-dns-group"
    private_dns_zone_ids = [var.dns_zone_cosmos_id]
  }
}

# 5. Deploy AI Agent Capability Host (VNet Injected)
resource "azapi_resource" "agent_capability_host" {
  type      = "Microsoft.CognitiveServices/accounts/capabilityHosts@2025-04-01-preview"
  name      = "default"
  parent_id = azurerm_cognitive_account.foundry_hub.id

  body = {
    properties = {
      capabilityHostKind = "Agents"
      customerSubnet     = var.agents_subnet_id
    }
  }

  depends_on = [
    azurerm_cognitive_account.foundry_hub,
    azurerm_private_endpoint.pe_foundry
  ]
}

# 6. Grant Agent Identity access to the Data Lake
resource "azurerm_role_assignment" "agent_storage_access" {
  scope                = var.data_lake_id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_cognitive_account.foundry_hub.identity[0].principal_id
}

# 7. Grant Agent Identity access to Cosmos DB (Data Plane)
resource "azurerm_cosmosdb_sql_role_assignment" "agent_cosmos_data" {
  resource_group_name = var.resource_group_name
  account_name        = azurerm_cosmosdb_account.agent_state.name
  role_definition_id  = "${azurerm_cosmosdb_account.agent_state.id}/sqlRoleDefinitions/00000000-0000-0000-0000-000000000002"
  principal_id        = azurerm_cognitive_account.foundry_hub.identity[0].principal_id
  scope               = azurerm_cosmosdb_account.agent_state.id
}