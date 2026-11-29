variable "name" {
  type        = string
  description = "Specifies the name of the storage account."

  validation {
    condition     = (length(var.name) >= 3 && length(var.name) <= 24 && can(regex("^[a-z0-9]+$", var.name)))
    error_message = "Azure storage account names must be 3 to 24 characters long, contain only lowercase letters and numbers, and be globally unique across all of Azure"
  }

}

variable "resource_group_name" {
  type        = string
  description = "The name of the resource group in which to create the storage account."
}

variable "location" {
  type        = string
  description = "Specifies the supported Azure location where the resource exists."
  default     = "Central India"
}

variable "account_tier" {
  type        = string
  description = "Defines the Tier to use for this storage account. Valid options are Standard and Premium."
  default     = "Standard"
}

variable "account_replication_type" {
  type        = string
  description = "Defines the type of replication to use for this storage account. Possible values are LRS, GRS, RAGRS, ZRS, GZRS, and RAGZRS."
  default     = "LRS"
}