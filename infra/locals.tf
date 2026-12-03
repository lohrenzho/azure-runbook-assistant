locals {
  name   = "${var.prefix}-${var.environment}"
  suffix = random_string.suffix.result

  # The free search tier cannot have a managed identity.
  search_has_identity = var.search_sku != "free"

  search_index_name = "runbooks"

  tags = merge(
    {
      project     = "azure-runbook-assistant"
      environment = var.environment
      managed_by  = "terraform"
    },
    var.tags,
  )
}
