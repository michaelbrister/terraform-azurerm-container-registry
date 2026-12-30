module "private_endpoint" {
  source = "git::https://github.com/michaelbrister/terraform-azurerm-private-endpoint.git?ref=v0.1.0"
  count  = var.private_endpoint_enabled ? 1 : 0

  workload            = "cr-${var.workload}"
  environment         = var.environment
  location_short      = var.location_short
  instance            = var.instance
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
  enable_default_tags = var.enable_default_tags

  subnet_id                      = var.private_endpoint_subnet_id
  connection_name                = "psc-${azurerm_container_registry.this.name}"
  private_connection_resource_id = azurerm_container_registry.this.id
  subresource_names              = ["registry"]
  zone_group_name                = "pdz-group-acr"
  private_dns_zone_ids           = var.private_dns_zone_ids
}
