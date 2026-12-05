# High-Level Design (HLD) — Terraform FinOps with Infracost Automation

## 1. Objective & Scope
Shift cloud cost governance left into the Pull Request workflow by estimating monthly Azure spend and failing builds that exceed total or delta budget thresholds.

## 2. Architecture & Flow Diagram
<p align="center">
  <img src="./architecture-pipeline-flow.svg" alt="Terraform FinOps with Infracost Automation HLD &amp; Pipeline Flow" width="100%" />
</p>

```mermaid
flowchart LR
    TF["Terraform HCL + dev/prod tfvars"] --> IC["Infracost Breakdown (infracost.yml + usage)"]
    IC --> JSON["infracost.json (Total & PR Diff USD)"]
    JSON --> BG["Budget Guardrail Gate (check-budget.js)"]
    BG -- "Within Cap & Delta" --> PASS["PR Cost Check Passed"]
    BG -- "Exceeds Cap or Delta" --> FAIL["Block PR & Flag FinOps Review"]
```

## 3. Actors & System Components
- **Cloud / DevOps Engineer**
- **Infracost CLI & Pricing API**
- **Budget Guardrail Evaluator (`check-budget.js`)**
- **FinOps / Engineering Reviewers**

## 4. Security, Identity & Trust Boundaries
- Multi-environment configuration (`infracost.yml`) evaluates both `dev` and `prod` `.tfvars` alongside `infracost-usage.yml` assumptions.
- Budget threshold checks (`maxMonthlyUsd`, `maxDiffUsd`) run deterministically via `check-budget.js` even offline with unit-tested fixtures.
- API key (`INFRACOST_API_KEY`) is guarded via `env.INFRACOST_API_KEY != ""` so non-secret PRs still validate Terraform and budget logic.

## 5. CI/CD Pipeline Design
```mermaid
flowchart LR
    T["Trigger: Push / PR"] --> V["Terraform fmt & validate"]
    V --> UT["node tests/test-budget.js + sample check"]
    UT --> K{"env.INFRACOST_API_KEY != ''?"}
    K -- "Yes" --> RUN["Setup Infracost -> Breakdown -> check-budget.js"]
    K -- "No" --> DONE["Offline Validation Complete"]
```

## 6. Non-Functional Requirements & Reliability
- **Idempotency:** All Terraform modules and dry-run/validation scripts can be re-executed safely without side effects.
- **Auditability:** Every CI/CD execution logs exit codes, diff summaries, and policy checks in GitHub Actions (`.github/workflows/infracost.yml`) and Azure DevOps (`azure-pipelines.yml`).
- **Portability:** Validated across Linux CI runners (`ubuntu-latest`) and Windows workstations (`PowerShell` + `Git Bash`).
