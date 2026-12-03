resource "azurerm_search_service" "search" {
  name                = "srch-${local.name}-${local.suffix}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  sku                 = var.search_sku

  # Paid tiers: Entra ID only, no keys. Free tier: keys or Entra ID.
  local_authentication_enabled = !local.search_has_identity
  authentication_failure_mode  = local.search_has_identity ? null : "http401WithBearerChallenge"

  dynamic "identity" {
    for_each = local.search_has_identity ? [1] : []
    content {
      type = "SystemAssigned"
    }
  }

  tags = local.tags
}
