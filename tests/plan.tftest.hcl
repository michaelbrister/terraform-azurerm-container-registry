mock_provider "azurerm" {}

variables {
  workload                = "Orders"
  environment             = "dev"
  location_short          = "eus"
  instance                = "01"
  resource_group_name     = "rg-orders-dev-eus-01"
  location                = "eastus"
  zone_redundancy_enabled = true
  tags                    = { ManagedBy = "platform" }
}

run "resolved_name" {
  command = plan
  assert {
    condition     = output.name == "crordersdeveus01"
    error_message = "Failed resolved name check."
  }
}

run "container_registry_settings" {
  command = plan
  assert {
    condition     = azurerm_container_registry.this.sku == "Premium" && !azurerm_container_registry.this.admin_enabled && !azurerm_container_registry.this.public_network_access_enabled && azurerm_container_registry.this.zone_redundancy_enabled
    error_message = "Failed container registry settings check."
  }
}

run "endpoint_disabled_by_default" {
  command = plan
  assert {
    condition     = length(module.private_endpoint) == 0 && output.private_endpoint_id == null
    error_message = "Existing callers should not create a private endpoint by default."
  }
}

run "endpoint_requires_network_inputs" {
  command = plan
  variables {
    private_endpoint_enabled = true
  }
  expect_failures = [var.private_endpoint_subnet_id, var.private_dns_zone_ids]
}

run "endpoint_enabled" {
  command = plan
  variables {
    private_endpoint_enabled   = true
    private_endpoint_subnet_id = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/virtualNetworks/vnet-orders/subnets/snet-pe"
    private_dns_zone_ids       = ["/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/privateDnsZones/privatelink.azurecr.io"]
  }
  assert {
    condition     = one(module.private_endpoint[*].name) == "pep-cr-orders-dev-eus-01"
    error_message = "The private endpoint should retain its existing CAF name."
  }
}
