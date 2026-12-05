variable "location" {
  type        = string
  description = "Azure region."
  default     = "centralindia"
}

variable "environment" {
  type        = string
  description = "Environment name (dev or prod)."
  default     = "dev"
}

variable "app_service_sku" {
  type        = string
  description = "Azure App Service Plan SKU."
  default     = "B1"
}

variable "storage_replication" {
  type        = string
  description = "Storage account replication type."
  default     = "LRS"
}
