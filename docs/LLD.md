# Low-Level Design — Terraform FinOps with Infracost Automation

## Parent Input Maps (`terraform/variables.tf`)
- `var.resource_groups`, `var.app_service_plans`, `var.storage_accounts`, `var.virtual_networks`, `var.virtual_machines` (`map(object(...))`)

## Child Module Inventory (`terraform/modules/`)
| Child Module | Resources Provisioned | Key Outputs |
| :--- | :--- | :--- |
| `modules/resource_group` | `azurerm_resource_group` | `id`, `name`, `location` |
| `modules/app_service_plan` | `azurerm_service_plan` | `id` |
| `modules/storage_account` | `azurerm_storage_account`, `azurerm_storage_container` | `id`, `container_ids` |
| `modules/network` | `azurerm_virtual_network`, `azurerm_subnet` | `vnet_id`, `subnet_ids` |
| `modules/linux_vm` | `azurerm_network_interface`, `azurerm_linux_virtual_machine` (`Standard_D2s_v5` / `D4s_v5`, Ubuntu 22.04 LTS Gen2) | `vm_id`, `private_ip_address` |

## Execution & Provisioning Sequence
```mermaid
sequenceDiagram
    autonumber
    participant PR as Pull Request
    participant P as Parent & Child Modules
    participant IC as Infracost CLI
    participant BG as check-budget.js
    PR->>P: Load dev.tfvars / prod.tfvars maps
    P->>IC: Estimate App Service + Storage + VM SKUs
    IC->>BG: Verify monthly cap & PR delta
```
