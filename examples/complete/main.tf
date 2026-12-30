provider "azurerm" {
  features {}
}

module "container_registry" {
  source                  = "../.."
  workload                = "orders"
  environment             = "dev"
  location_short          = "eus"
  instance                = "01"
  resource_group_name     = "rg-orders-dev-eus-01"
  location                = "eastus"
  zone_redundancy_enabled = true
  tags                    = { ManagedBy = "platform" }

  private_endpoint_enabled   = true
  private_endpoint_subnet_id = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/virtualNetworks/vnet-orders/subnets/snet-pe"
  private_dns_zone_ids       = ["/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/privateDnsZones/privatelink.azurecr.io"]

}
