resource "azurerm_container_registry" "this" {
  name                          = local.name
  resource_group_name           = var.resource_group_name
  location                      = var.location
  zone_redundancy_enabled       = var.zone_redundancy_enabled
  tags                          = local.tags
  sku                           = "Premium"
  admin_enabled                 = false
  public_network_access_enabled = false
  network_rule_bypass_option    = "AzureServices"
}
