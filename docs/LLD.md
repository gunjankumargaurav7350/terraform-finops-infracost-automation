# Low-Level Design (LLD) — Terraform FinOps with Infracost Automation

## 1. Component & File Inventory
| File / Module | Responsibility & Implementation Details |
| :--- | :--- |
| `infracost.yml` & `infracost-usage.yml` | Defines `azure-finops-dev` and `azure-finops-prod` projects with storage GB, read/write ops, and Log Analytics ingestion assumptions. |
| `terraform/main.tf` | Deploys Resource Group, App Service Plan (`B1`/`P1v3`), hardened Storage Account (`LRS`/`GRS`), and Log Analytics Workspace with FinOps `CostCenter` tags. |
| `scripts/check-budget.js` | Exports `evaluateBudget(data, maxMonthlyUsd, maxDiffUsd)` and exits non-zero if monthly cap or PR delta threshold is exceeded. |
| `tests/test-budget.js` & `tests/sample-infracost.json` | Verifies both passing (`$142.50`) and failing (`$750.00` / `+$120.00`) budget scenarios. |

## 2. Detailed Execution Sequence (LLD)
```mermaid
sequenceDiagram
    autonumber
    participant PR as Pull Request
    participant CI as GitHub Actions
    participant TF as Terraform CLI
    participant IC as Infracost CLI
    participant JS as scripts/check-budget.js
    PR->>CI: Trigger finops_gate
    CI->>TF: fmt -check && init -backend=false && validate
    CI->>JS: Run tests/test-budget.js (pass & fail assertions)
    alt INFRACOST_API_KEY configured
        CI->>IC: infracost breakdown --config-file infracost.yml --format json
        IC-->>JS: infracost.json
        JS->>JS: Compare totalMonthlyCost <= maxTotal && diff <= maxDiff
        JS-->>CI: Exit 0 or Exit 1
    end
```

## 3. Pipeline Stage Specification
| Stage | Tooling / Script | Failure / Gate Behavior |
| :--- | :--- | :--- |
| Stage 1 | Checkout & Setup Node/TF | Fails build immediately on non-zero exit code |
| Stage 2 | TF fmt -check & validate | Fails build immediately on non-zero exit code |
| Stage 3 | test-budget.js Unit Tests | Fails build immediately on non-zero exit code |
| Stage 4 | check-budget.js Sample Check | Fails build immediately on non-zero exit code |
| Stage 5 | Infracost CLI (if API Key) | Fails build immediately on non-zero exit code |

## 4. Error Handling & Exit Codes
- `0` — Validation / policy check / execution succeeded cleanly.
- `1` — Configuration syntax error, missing required inputs, or policy threshold breach.
- `2` — Drift or operational alert condition detected (where applicable, e.g., `terraform plan -detailed-exitcode` or failed job audit).

## 5. Dual CI/CD Implementation Files
- **GitHub Actions:** `.github/workflows/infracost.yml`
- **Azure DevOps Pipelines:** `azure-pipelines.yml`
