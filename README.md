# Terraform FinOps with Infracost Automation

Brings monthly Azure spend visibility into the Pull Request stage using **Infracost**, backed by a lightweight budget guardrail (`scripts/check-budget.js`) that blocks oversized SKU or storage changes before `terraform apply`.

## Repository Layout

```text
.
├── .github/workflows/infracost.yml
├── azure-pipelines.yml
├── docs/
│   ├── HLD.md
│   ├── LLD.md
│   └── architecture-pipeline-flow.svg
├── infracost-usage.yml
├── infracost.yml
├── scripts/
│   └── check-budget.js
├── terraform/
│   ├── env/
│   │   ├── dev.tfvars
│   │   └── prod.tfvars
│   ├── main.tf
│   ├── outputs.tf
│   ├── variables.tf
│   └── versions.tf
└── tests/
    ├── sample-infracost.json
    └── test-budget.js
```

## Architecture & Pipeline Flow

![Architecture & Pipeline Flow](./docs/architecture-pipeline-flow.svg)

```mermaid
flowchart LR
    TF["Terraform HCL + dev/prod tfvars"] --> IC["infracost breakdown (infracost.yml + usage)"]
    IC --> JSON["infracost.json"]
    JSON --> BG["check-budget.js (maxTotal & maxDiff)"]
    BG -- "Within Budget" --> OK["PR Approved"]
    BG -- "Over Budget" --> BLOCK["Fail Check & Trigger FinOps Review"]
```

## Running Locally

```powershell
# Validate Terraform and budget unit tests offline
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform init -backend=false
terraform -chdir=terraform validate
node tests/test-budget.js

# Run live breakdown when INFRACOST_API_KEY is exported
infracost breakdown --config-file infracost.yml --format json --out-file infracost.json
node scripts/check-budget.js infracost.json 500 100
```

### Module Layout

`terraform/` acts as the **Parent module**, wiring `map(object(...))` inputs via `for_each` to child modules under `terraform/modules/` (`app_service_plan`, `linux_vm`, `log_analytics`, `network`, `resource_group`, `storage_account`). Compute workloads under `modules/linux_vm` default to `Canonical / 0001-com-ubuntu-server-jammy / 22_04-lts-gen2 / latest` on `Standard_D2s_v5` for consistent multi-region image availability.

## Design Docs
- [High-Level Design (HLD)](./docs/HLD.md)
- [Low-Level Design (LLD)](./docs/LLD.md)
