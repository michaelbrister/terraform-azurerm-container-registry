output "id" {
  description = "Id of the container registry."
  value       = azurerm_container_registry.this.id
}

output "name" {
  description = "Name of the container registry."
  value       = azurerm_container_registry.this.name
}

output "login_server" {
  description = "Login server of the container registry."
  value       = azurerm_container_registry.this.login_server
}

output "private_endpoint_id" {
  description = "Private endpoint ID, or null when disabled."
  value       = one(module.private_endpoint[*].id)
}

output "monitor_metric_alert_ids" {
  description = "Monitor metric alert ids."
  value       = { for name, rule in module.monitor_metric_alert : name => rule.id }
}

output "diagnostic_setting_id" {
  description = "Diagnostic setting id."
  value       = one(module.diagnostics[*].id)
}

output "activity_alert_ids" {
  description = "Activity alert ids."
  value       = { for key, rule in module.activity_alert : key => rule.id }
}
