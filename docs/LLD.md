# Low-Level Design — Terraform FinOps with Infracost

## Azure Stack (`terraform/main.tf`)
- `azurerm_resource_group.finops` — tagged with `Environment`, `CostCenter = "FINOPS-101"`, `ManagedBy = "Terraform"`.
- `azurerm_service_plan.app` — Linux plan parameterized via `var.app_service_sku` (`B1` in dev, `P1v3` in prod).
- `azurerm_storage_account.app` — parameterized via `var.storage_replication` (`LRS` in dev, `GRS` in prod), TLS 1.2, private access, shared keys disabled.
- `azurerm_log_analytics_workspace.monitoring` — `PerGB2018`, 30-day retention.

## Budget Guardrail (`scripts/check-budget.js`)
- **Inputs:** `<infracost.json>`, `[maxMonthlyUsd=500]`, `[maxDiffUsd=100]`.
- **Logic:** `evaluateBudget(data, maxMonthlyUsd, maxDiffUsd)` checks `totalMonthlyCost <= maxMonthlyUsd` and `diffTotalMonthlyCost <= maxDiffUsd`. Exits `1` with itemized failure reasons if either threshold is breached.

```mermaid
sequenceDiagram
    autonumber
    participant PR as Pull Request
    participant CI as infracost.yml Workflow
    participant UT as test-budget.js
    participant IC as Infracost CLI
    participant BG as check-budget.js
    PR->>CI: Push / PR
    CI->>CI: terraform fmt -check && validate
    CI->>UT: Verify pass ($142.50) & fail ($750.00) cases
    opt env.INFRACOST_API_KEY != ''
        CI->>IC: infracost breakdown --config-file infracost.yml --format json
        IC-->>BG: infracost.json
        BG-->>CI: Exit 0 (within cap) or Exit 1 (budget exceeded)
    end
```
