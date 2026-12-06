environment = "prod"

app_service_plans = {
  "asp-finops-01" = {
    resource_group_key = "rg-finops-workload"
    sku_name           = "P1v3"
  }
}

storage_accounts = {
  "stfinopslabs001" = {
    resource_group_key = "rg-finops-workload"
    replication_type   = "GRS"
  }
}

virtual_machines = {
  "vm-finops-app-01" = {
    resource_group_key = "rg-finops-workload"
    vnet_key           = "vnet-finops-01"
    subnet_name        = "snet-compute"
    size               = "Standard_D4s_v5"
  }
}
