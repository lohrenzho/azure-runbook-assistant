# Who may do what, with no keys or passwords anywhere.

locals {
  function_principal = azurerm_function_app_flex_consumption.api.identity[0].principal_id
  deployer_principal = data.azurerm_client_config.current.object_id
  search_principal   = try(azurerm_search_service.search.identity[0].principal_id, null)

  base_role_assignments = {
    # The Function app (the API) can only read and ask, never change.
    func_openai = {
      scope     = azurerm_cognitive_account.openai.id
      role      = "Cognitive Services OpenAI User"
      principal = local.function_principal
      type      = "ServicePrincipal"
    }
    func_search = {
      scope     = azurerm_search_service.search.id
      role      = "Search Index Data Reader"
      principal = local.function_principal
      type      = "ServicePrincipal"
    }
    func_storage = {
      scope     = azurerm_storage_account.func.id
      role      = "Storage Blob Data Owner"
      principal = local.function_principal
      type      = "ServicePrincipal"
    }
    func_telemetry = {
      scope     = azurerm_application_insights.main.id
      role      = "Monitoring Metrics Publisher"
      principal = local.function_principal
      type      = "ServicePrincipal"
    }

    # Whoever runs Terraform can upload runbooks and build the index in phase 2.
    deployer_docs = {
      scope     = azurerm_storage_account.docs.id
      role      = "Storage Blob Data Contributor"
      principal = local.deployer_principal
      type      = null
    }
    deployer_search_service = {
      scope     = azurerm_search_service.search.id
      role      = "Search Service Contributor"
      principal = local.deployer_principal
      type      = null
    }
    deployer_search_data = {
      scope     = azurerm_search_service.search.id
      role      = "Search Index Data Contributor"
      principal = local.deployer_principal
      type      = null
    }
    deployer_openai = {
      scope     = azurerm_cognitive_account.openai.id
      role      = "Cognitive Services OpenAI User"
      principal = local.deployer_principal
      type      = null
    }
  }

  # Only paid search tiers have an identity: it reads runbooks and makes embeddings itself.
  search_role_assignments = local.search_has_identity ? {
    search_docs = {
      scope     = azurerm_storage_account.docs.id
      role      = "Storage Blob Data Reader"
      principal = local.search_principal
      type      = "ServicePrincipal"
    }
    search_openai = {
      scope     = azurerm_cognitive_account.openai.id
      role      = "Cognitive Services OpenAI User"
      principal = local.search_principal
      type      = "ServicePrincipal"
    }
  } : {}
}

resource "azurerm_role_assignment" "this" {
  for_each = merge(local.base_role_assignments, local.search_role_assignments)

  scope                = each.value.scope
  role_definition_name = each.value.role
  principal_id         = each.value.principal
  principal_type       = each.value.type
}
