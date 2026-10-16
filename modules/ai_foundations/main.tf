# 1. Azure OpenAI Service
resource "azurerm_cognitive_account" "openai" {
  name                          = var.openai_name
  location                      = var.location
  resource_group_name           = var.resource_group_name
  kind                          = "OpenAI"
  sku_name                      = "S0"
  custom_subdomain_name         = var.openai_name
  public_network_access_enabled = false

  identity {
    type = "SystemAssigned"
  }
}

# 2. Deploy a GPT Model (GPT-4o)
resource "azurerm_cognitive_deployment" "gpt4o" {
  name                 = "gpt-4o"
  cognitive_account_id = azurerm_cognitive_account.openai.id
  
  # ENFORCE THE GUARDRAILS
  rai_policy_name      = azurerm_cognitive_account_rai_policy.enterprise_guardrails.name

  model {
    format  = "OpenAI"
    name    = "gpt-4o"
    version = "2024-11-20"
  }

  sku {
    name     = "Standard"
    capacity = 10 
  }
}

# 3. Azure AI Search Service (Required for RAG)
resource "azurerm_search_service" "search" {
  name                          = var.search_name
  resource_group_name           = var.resource_group_name
  location                      = var.location
  sku                           = "standard" # Standard required for Semantic Ranker
  public_network_access_enabled = false
  local_authentication_enabled  = false # Force Entra ID (RBAC) authentication

  identity {
    type = "SystemAssigned"
  }
}

# 4. Private Endpoint for OpenAI
resource "azurerm_private_endpoint" "pe_openai" {
  name                = "pe-openai"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.subnet_id

  private_service_connection {
    name                           = "psc-openai"
    private_connection_resource_id = azurerm_cognitive_account.openai.id
    is_manual_connection           = false
    subresource_names              = ["account"]
  }

  private_dns_zone_group {
    name                 = "openai-dns-group"
    private_dns_zone_ids = [var.dns_zone_openai_id]
  }
}

# 5. Private Endpoint for AI Search
resource "azurerm_private_endpoint" "pe_search" {
  name                = "pe-search"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.subnet_id

  private_service_connection {
    name                           = "psc-search"
    private_connection_resource_id = azurerm_search_service.search.id
    is_manual_connection           = false
    subresource_names              = ["searchService"]
  }

  private_dns_zone_group {
    name                 = "search-dns-group"
    private_dns_zone_ids = [var.dns_zone_search_id]
  }
}

# 6. Deploy Azure AI Content Safety Resource
resource "azurerm_cognitive_account" "content_safety" {
  name                          = "cs-${var.openai_name}"
  location                      = var.location
  resource_group_name           = var.resource_group_name
  kind                          = "ContentSafety"
  sku_name                      = "S0"
  custom_subdomain_name         = "cs-${var.openai_name}"
  public_network_access_enabled = false

  identity {
    type = "SystemAssigned"
  }
}

# 7. Define the Enterprise Guardrails (RAI Policy)
resource "azurerm_cognitive_account_rai_policy" "enterprise_guardrails" {
  name                 = "strict-enterprise-guardrails"
  cognitive_account_id = azurerm_cognitive_account.openai.id
  base_policy_name     = "Microsoft.Default"

  # Standard Content Filter (e.g., Hate, Violence, Sexual)
  content_filter {
    name               = "Hate"
    filter_enabled     = true
    block_enabled      = true
    severity_threshold = "Low" # Blocks Low, Medium, and High severity
    source             = "Prompt"
  }

  # Prompt Shield: Direct Attacks (Jailbreaks)
  # Prompt Shield: Direct Attacks (Jailbreaks)
  content_filter {
    name               = "Jailbreak"
    filter_enabled     = true
    block_enabled      = true
    severity_threshold = "High" # Required by Terraform, ignored by Azure
    source             = "Prompt"
  }

  # Prompt Shield: Indirect Attacks (Malicious instructions hidden in RAG documents)
  content_filter {
    name               = "Indirect Attack"
    filter_enabled     = true
    block_enabled      = true
    severity_threshold = "High" # Required by Terraform, ignored by Azure
    source             = "Prompt"
  }
}

# 8. Private Endpoint for Content Safety
resource "azurerm_private_endpoint" "pe_content_safety" {
  name                = "pe-contentsafety"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.subnet_id

  private_service_connection {
    name                           = "psc-contentsafety"
    private_connection_resource_id = azurerm_cognitive_account.content_safety.id
    is_manual_connection           = false
    subresource_names              = ["account"]
  }

  private_dns_zone_group {
    name                 = "contentsafety-dns-group"
    # Content safety shares the same cognitive services DNS zone as OpenAI
    private_dns_zone_ids = [var.dns_zone_openai_id] 
  }
}