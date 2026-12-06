environment = "dev"

app_service_plans = {
  "asp-finops-01" = {
    resource_group_key = "rg-finops-workload"
    sku_name           = "B1"
  }
}

storage_accounts = {
  "stfinopslabs001" = {
    resource_group_key = "rg-finops-workload"
    replication_type   = "LRS"
  }
}

virtual_machines = {
  "vm-finops-app-01" = {
    resource_group_key = "rg-finops-workload"
    vnet_key           = "vnet-finops-01"
    subnet_name        = "snet-compute"
    size               = "Standard_D2s_v5"
  }
}
