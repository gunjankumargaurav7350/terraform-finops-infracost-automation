locals {
  tags = {
    Environment = var.environment
    CostCenter  = "FINOPS-101"
    ManagedBy   = "Terraform"
  }
}

module "resource_groups" {
  source   = "./modules/resource_group"
  for_each = var.resource_groups

  name     = "${each.key}-${var.environment}"
  location = coalesce(each.value.location, var.location)
  tags     = local.tags
}

module "app_service_plans" {
  source   = "./modules/app_service_plan"
  for_each = var.app_service_plans

  name                = "${each.key}-${var.environment}"
  resource_group_name = module.resource_groups[each.value.resource_group_key].name
  location            = module.resource_groups[each.value.resource_group_key].location
  sku_name            = each.value.sku_name
  tags                = local.tags
}

module "storage_accounts" {
  source   = "./modules/storage_account"
  for_each = var.storage_accounts

  name                = "${each.key}${var.environment}"
  resource_group_name = module.resource_groups[each.value.resource_group_key].name
  location            = module.resource_groups[each.value.resource_group_key].location
  replication_type    = each.value.replication_type
  container_names     = ["finops-data"]
  tags                = local.tags
}

module "networks" {
  source   = "./modules/network"
  for_each = var.virtual_networks

  vnet_name           = "${each.key}-${var.environment}"
  location            = module.resource_groups[each.value.resource_group_key].location
  resource_group_name = module.resource_groups[each.value.resource_group_key].name
  address_space       = each.value.address_space
  subnets             = each.value.subnets
  tags                = local.tags
}

module "linux_vms" {
  source   = "./modules/linux_vm"
  for_each = var.virtual_machines

  vm_name             = "${each.key}-${var.environment}"
  location            = module.resource_groups[each.value.resource_group_key].location
  resource_group_name = module.resource_groups[each.value.resource_group_key].name
  subnet_id           = module.networks[each.value.vnet_key].subnet_ids[each.value.subnet_name]
  size                = each.value.size
  tags                = local.tags
}
