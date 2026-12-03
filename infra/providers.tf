provider "azurerm" {
  features {
    cognitive_account {
      purge_soft_delete_on_destroy = true
    }
  }

  subscription_id     = var.subscription_id
  storage_use_azuread = true
}

# Who is running Terraform right now (you, or the pipeline's identity).
data "azurerm_client_config" "current" {}
