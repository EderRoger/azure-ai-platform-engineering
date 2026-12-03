output "foundry_id" { value = azurerm_cognitive_account.foundry_hub.id }
output "cosmos_id" { value = azurerm_cosmosdb_account.agent_state.id }
output "foundry_principal_id" { value = azurerm_cognitive_account.foundry_hub.identity[0].principal_id }