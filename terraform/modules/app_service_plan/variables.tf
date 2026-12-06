variable "name" {
  type        = string
  description = "App Service Plan name."
}

variable "resource_group_name" {
  type        = string
  description = "Resource Group name."
}

variable "location" {
  type        = string
  description = "Azure region."
}

variable "sku_name" {
  type        = string
  description = "App Service Plan SKU."
  default     = "B1"
}

variable "tags" {
  type        = map(string)
  description = "FinOps tags."
  default     = {}
}
