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

## Step-by-Step Execution Guide

### Prerequisites
- **Node.js** `20+`
- **Terraform** `>= 1.6.0`
- **Infracost CLI** (for live PR cost estimation; `INFRACOST_API_KEY`)
- **Azure CLI** (`az`) if applying workloads

### Execution Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/gunjankumargaurav7350/terraform-finops-infracost-automation.git
   cd terraform-finops-infracost-automation
   ```

2. **Run the budget guardrail unit tests**
   ```bash
   node --check scripts/check-budget.js
   node tests/test-budget.js
   node scripts/check-budget.js tests/sample-infracost.json 500 100
   ```

3. **Validate Parent + Child modules across `dev` and `prod` variable files**
   ```bash
   terraform -chdir=terraform fmt -check -recursive
   terraform -chdir=terraform init -backend=false
   terraform -chdir=terraform validate
   ```

4. **Generate a local Infracost breakdown across environments**
   Set `$env:INFRACOST_API_KEY = "<your-infracost-key>"` (or run `infracost auth login`), then run:
   ```bash
   infracost breakdown --config-file infracost.yml --format json --out-file infracost-out.json
   node scripts/check-budget.js infracost-out.json 500 100
   ```

5. **Deploy Dev or Prod infrastructure via `-var-file` (optional)**
   ```bash
   az login
   terraform -chdir=terraform plan -var-file=env/dev.tfvars -out=dev.tfplan
   terraform -chdir=terraform apply dev.tfplan
   ```

6. **CI/CD Cost Gate & Teardown**
   - Pull requests automatically post monthly cost diffs via [.github/workflows/infracost.yml](./.github/workflows/infracost.yml) and [azure-pipelines.yml](./azure-pipelines.yml).
   - Destroy environment: `terraform -chdir=terraform destroy -var-file=env/dev.tfvars`.

### Module Layout

`terraform/` acts as the **Parent module**, wiring `map(object(...))` inputs via `for_each` to child modules under `terraform/modules/` (`app_service_plan`, `linux_vm`, `log_analytics`, `network`, `resource_group`, `storage_account`). Compute workloads under `modules/linux_vm` default to `Canonical / 0001-com-ubuntu-server-jammy / 22_04-lts-gen2 / latest` on `Standard_D2s_v5` for consistent multi-region image availability.

## Design Docs
- [High-Level Design (HLD)](./docs/HLD.md)
- [Low-Level Design (LLD)](./docs/LLD.md)
