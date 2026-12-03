# 1. Resource Group
resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}

# 2. Networking Module
module "networking" {
  source                  = "./modules/networking"
  resource_group_name     = azurerm_resource_group.rg.name
  location                = azurerm_resource_group.rg.location
  vnet_name               = "vnet-landingzone-dev"
  vnet_address_space      = "10.0.0.0/16"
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

# 5. Data Processing Module
module "data_factory" {
  source              = "./modules/data_factory"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  adf_name            = "adf-enterprise-ai-${var.environment}-01"

  # Cross-Module Dependency: Passes the Data Lake ID into ADF
  data_lake_id = module.data_lake.storage_account_id
}

# 6. RBAC Assignment: Grant ADF read/write access to the Data Lake
resource "azurerm_role_assignment" "adf_to_datalake" {
  scope                = module.data_lake.storage_account_id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = module.data_factory.adf_principal_id
}

# 7. Automate the Managed Private Endpoint Approval
resource "null_resource" "approve_mpe" {
  # Wait for the Data Factory module (and the MPE) to be fully created
  depends_on = [module.data_factory]

  # This block executes a local Azure CLI script using your existing login
  provisioner "local-exec" {
    interpreter = ["bash", "-c"]
    command     = <<EOT
      echo "Searching for pending private endpoint connections..."

      # Fetch the dynamic Resource ID of the pending connection on the Storage Account
      CONNECTION_ID=$(az network private-endpoint-connection list \
        --id ${module.data_lake.storage_account_id} \
        --query "[?properties.privateLinkServiceConnectionState.status=='Pending'].id" -o tsv)

      if [ -n "$CONNECTION_ID" ]; then
        echo "Approving connection: $CONNECTION_ID"
        az network private-endpoint-connection approve \
          --id "$CONNECTION_ID" \
          --description "Auto-approved via Terraform local-exec"
      else
        echo "No pending connections found. It may already be approved."
      fi
    EOT
  }
}

# 8. Deploy AI Foundations
module "ai_foundations" {
  source              = "./modules/ai_foundations"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  openai_name         = "oai-enterprise-${var.environment}-01"
  search_name         = "srch-enterprise-${var.environment}-01"

  # Networking links
  subnet_id          = module.networking.endpoints_subnet_id
  dns_zone_openai_id = module.networking.dns_zone_openai_id
  dns_zone_search_id = module.networking.dns_zone_search_id
}

# 9. RBAC: Allow the Q1 Identity to use the OpenAI Model
resource "azurerm_role_assignment" "id_to_openai" {
  scope                = module.ai_foundations.openai_id
  role_definition_name = "Cognitive Services OpenAI User"
  principal_id         = module.identity_security.identity_principal_id # Make sure this is exported from Q1
}

# 10. RBAC: Allow the Q1 Identity to manage Search Data
resource "azurerm_role_assignment" "id_to_search" {
  scope                = module.ai_foundations.search_id
  role_definition_name = "Search Index Data Contributor"
  principal_id         = module.identity_security.identity_principal_id
}

# 11. Deploy Quarter 4: AI Agent Orchestration
module "ai_agents" {
  source              = "./modules/ai_agents"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  foundry_name        = "aif-enterprise-${var.environment}-01"

  endpoints_subnet_id = module.networking.endpoints_subnet_id
  agents_subnet_id    = module.networking.subnet_agents_id
  dns_zone_foundry_id = module.networking.dns_zone_foundry_id
  dns_zone_cosmos_id  = module.networking.dns_zone_cosmos_id
  data_lake_id        = module.data_lake.data_lake_id
}