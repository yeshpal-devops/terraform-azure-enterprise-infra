variable "subscription_id" {
  description = "Dedicated sandbox subscription ID; never hard-code a real value."
  type        = string
  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.subscription_id))
    error_message = "Use a valid sandbox subscription UUID."
  }
}

variable "storage_name" {
  description = "Globally unique storage account name."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_name))
    error_message = "Use 3-24 lower-case letters or digits."
  }
}

variable "location" {
  description = "Azure region approved for the sandbox."
  type        = string
  default     = "eastus"
}
