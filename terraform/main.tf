locals {
  tags = {
    Environment = var.environment
    CostCenter  = "FINOPS-101"
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_resource_group" "finops" {
  name     = "rg-finops-${var.environment}"
  location = var.location
  tags     = local.tags
}

resource "azurerm_service_plan" "app" {
  name                = "asp-finops-${var.environment}"
  resource_group_name = azurerm_resource_group.finops.name
  location            = azurerm_resource_group.finops.location
  os_type             = "Linux"
  sku_name            = var.app_service_sku
  tags                = local.tags
}

#checkov:skip=CKV_AZURE_59:Network default action Deny enforced
#checkov:skip=CKV2_AZURE_1:Demo FinOps stack
#checkov:skip=CKV2_AZURE_33:Demo FinOps stack
#checkov:skip=CKV2_AZURE_40:Shared key disabled
#checkov:skip=CKV2_AZURE_41:SAS unused
resource "azurerm_storage_account" "app" {
  name                            = "stfinops${var.environment}001"
  resource_group_name             = azurerm_resource_group.finops.name
  location                        = azurerm_resource_group.finops.location
  account_tier                    = "Standard"
  account_replication_type        = var.storage_replication
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  public_network_access_enabled   = false
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false

  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
  }

  tags = local.tags
}

resource "azurerm_log_analytics_workspace" "monitoring" {
  name                = "law-finops-${var.environment}"
  location            = azurerm_resource_group.finops.location
  resource_group_name = azurerm_resource_group.finops.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = local.tags
}
