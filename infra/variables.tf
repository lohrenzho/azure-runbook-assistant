variable "subscription_id" {
  description = "The Azure subscription to deploy into."
  type        = string
}

variable "location" {
  description = "Azure region for every resource."
  type        = string
  default     = "eastus2"
}

variable "prefix" {
  description = "Short name used in every resource name."
  type        = string
  default     = "rbassist"

  validation {
    condition     = can(regex("^[a-z0-9]{3,8}$", var.prefix))
    error_message = "Use 3 to 8 lowercase letters or digits."
  }
}

variable "environment" {
  description = "Which copy this is, such as dev or prod."
  type        = string
  default     = "dev"
}

variable "search_sku" {
  description = "AI Search tier. free costs nothing but has no managed identity; basic is needed for a fully keyless setup."
  type        = string
  default     = "free"

  validation {
    condition     = contains(["free", "basic", "standard"], var.search_sku)
    error_message = "Use free, basic or standard."
  }
}

variable "chat_model" {
  description = "The model that writes answers."
  type = object({
    name     = string
    version  = string
    capacity = number
  })
  default = {
    name     = "gpt-5.4-mini"
    version  = "2026-03-17"
    capacity = 10
  }
}

variable "embedding_model" {
  description = "The model that turns text into vectors for search."
  type = object({
    name     = string
    version  = string
    capacity = number
  })
  default = {
    name     = "text-embedding-3-small"
    version  = "1"
    capacity = 10
  }
}

variable "tags" {
  description = "Extra tags to put on every resource."
  type        = map(string)
  default     = {}
}
