variable "subscription_id" {
  description = "The Azure subscription to deploy into."
  type        = string
}

variable "location" {
  description = "Azure region for the state storage."
  type        = string
  default     = "eastus2"
}

variable "prefix" {
  description = "Short name used in every resource name. Must match the prefix used in infra/."
  type        = string
  default     = "rbassist"

  validation {
    condition     = can(regex("^[a-z0-9]{3,8}$", var.prefix))
    error_message = "Use 3 to 8 lowercase letters or digits."
  }
}
