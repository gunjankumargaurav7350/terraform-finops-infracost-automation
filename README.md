# Terraform FinOps with Infracost Automation

Shift-left **FinOps Cost Estimation & Budget Guardrails** for Azure Terraform infrastructure using **Infracost**.

## What This Repo Automates
- **Multi-Environment Cost Breakdown (`infracost.yml`):** Estimates `dev` and `prod` costs from Terraform HCL + `infracost-usage.yml`.
- **Budget Guardrail Gate (`scripts/check-budget.js`):** Enforces maximum monthly cost and maximum PR cost delta percentage before merge.
- **CI/CD Integration:** GitHub Actions (`.github/workflows/infracost.yml`) and Azure DevOps (`azure-pipelines.yml`).

## Local Usage
```bash
infracost breakdown --config-file infracost.yml --format json --out-file infracost.json
node scripts/check-budget.js infracost.json 500 20
```

---

## Architecture Documentation (HLD, LLD & Pipeline Design)

> Full specifications: [**High-Level Design (HLD)**](./docs/HLD.md) · [**Low-Level Design (LLD)**](./docs/LLD.md)

<p align="center">
  <img src="./docs/architecture-pipeline-flow.svg" alt="Terraform FinOps with Infracost Automation Architecture &amp; Pipeline Flow" width="100%" />
</p>

### High-Level Design (HLD)
Shift cloud cost governance left into the Pull Request workflow by estimating monthly Azure spend and failing builds that exceed total or delta budget thresholds.

```mermaid
flowchart LR
    TF["Terraform HCL + dev/prod tfvars"] --> IC["Infracost Breakdown (infracost.yml + usage)"]
    IC --> JSON["infracost.json (Total & PR Diff USD)"]
    JSON --> BG["Budget Guardrail Gate (check-budget.js)"]
    BG -- "Within Cap & Delta" --> PASS["PR Cost Check Passed"]
    BG -- "Exceeds Cap or Delta" --> FAIL["Block PR & Flag FinOps Review"]
```

### CI/CD Pipeline Design
```mermaid
flowchart LR
    T["Trigger: Push / PR"] --> V["Terraform fmt & validate"]
    V --> UT["node tests/test-budget.js + sample check"]
    UT --> K{"env.INFRACOST_API_KEY != ''?"}
    K -- "Yes" --> RUN["Setup Infracost -> Breakdown -> check-budget.js"]
    K -- "No" --> DONE["Offline Validation Complete"]
```

### Low-Level Design (LLD)
| Component / File | Technical Responsibility |
| :--- | :--- |
| `infracost.yml` & `infracost-usage.yml` | Defines `azure-finops-dev` and `azure-finops-prod` projects with storage GB, read/write ops, and Log Analytics ingestion assumptions. |
| `terraform/main.tf` | Deploys Resource Group, App Service Plan (`B1`/`P1v3`), hardened Storage Account (`LRS`/`GRS`), and Log Analytics Workspace with FinOps `CostCenter` tags. |
| `scripts/check-budget.js` | Exports `evaluateBudget(data, maxMonthlyUsd, maxDiffUsd)` and exits non-zero if monthly cap or PR delta threshold is exceeded. |
| `tests/test-budget.js` & `tests/sample-infracost.json` | Verifies both passing (`$142.50`) and failing (`$750.00` / `+$120.00`) budget scenarios. |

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
