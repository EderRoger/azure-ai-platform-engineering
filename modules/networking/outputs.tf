# modules/networking/outputs.tf
output "vnet_id" { value = azurerm_virtual_network.vnet.id }
output "endpoints_subnet_id" { value = azurerm_subnet.snet_endpoints.id }
output "compute_subnet_id" { value = azurerm_subnet.snet_compute.id }
output "dns_zone_dfs_id" { value = azurerm_private_dns_zone.dns_dfs.id }
output "dns_zone_kv_id" { value = azurerm_private_dns_zone.dns_kv.id }
output "dns_zone_openai_id" { value = azurerm_private_dns_zone.dns_openai.id }
output "dns_zone_search_id" { value = azurerm_private_dns_zone.dns_search.id }
output "subnet_agents_id" {
  value = azurerm_subnet.snet_agents.id
}

output "dns_zone_foundry_id" {
  value = azurerm_private_dns_zone.dns_foundry.id
}

output "dns_zone_cosmos_id" {
  value = azurerm_private_dns_zone.dns_cosmos.id
}