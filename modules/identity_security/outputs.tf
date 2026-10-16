output "identity_principal_id" {
  description = "The principal ID of the managed identity used by the platform."
  value       = azurerm_user_assigned_identity.platform_identity.principal_id
}