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
