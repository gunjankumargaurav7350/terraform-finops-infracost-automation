variable "location" {
  type        = string
  description = "Azure region."
  default     = "centralindia"
}

variable "environment" {
  type        = string
  description = "Environment label."
  default     = "dev"
}

variable "resource_groups" {
  type = map(object({
    location = optional(string)
  }))
  description = "Map of Resource Groups."
  default = {
    "rg-finops-workload" = {}
  }
}

variable "app_service_plans" {
  type = map(object({
    resource_group_key = string
    sku_name           = string
  }))
  description = "Map of App Service Plans for FinOps sizing."
  default = {
    "asp-finops-01" = {
      resource_group_key = "rg-finops-workload"
      sku_name           = "B1"
    }
  }
}

variable "storage_accounts" {
  type = map(object({
    resource_group_key = string
    replication_type   = string
  }))
  description = "Map of Storage Accounts."
  default = {
    "stfinopslabs001" = {
      resource_group_key = "rg-finops-workload"
      replication_type   = "LRS"
    }
  }
}

variable "virtual_networks" {
  type = map(object({
    resource_group_key = string
    address_space      = list(string)
    subnets = map(object({
      address_prefixes = list(string)
    }))
  }))
  description = "Map of Virtual Networks."
  default = {
    "vnet-finops-01" = {
      resource_group_key = "rg-finops-workload"
      address_space      = ["10.40.0.0/16"]
      subnets = {
        "snet-compute" = { address_prefixes = ["10.40.1.0/24"] }
      }
    }
  }
}

variable "virtual_machines" {
  type = map(object({
    resource_group_key = string
    vnet_key           = string
    subnet_name        = string
    size               = optional(string, "Standard_D2s_v5")
  }))
  description = "Map of compute VMs tracked by Infracost."
  default = {
    "vm-finops-app-01" = {
      resource_group_key = "rg-finops-workload"
      vnet_key           = "vnet-finops-01"
      subnet_name        = "snet-compute"
      size               = "Standard_D2s_v5"
    }
  }
}
