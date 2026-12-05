# High-Level Design — Terraform FinOps with Infracost

## Problem Statement
Cloud cost overruns usually show up weeks after deployment when Azure Consumption Alerts fire. By estimating resource SKUs (`B1` vs `P1v3`, `LRS` vs `GRS`) plus usage-based drivers (storage GB, Log Analytics ingestion GB) during PR review, teams catch expensive changes while they are still one line in a `.tfvars` file.

## Architecture Diagram
![Architecture & Pipeline Flow](./architecture-pipeline-flow.svg)

## Key Design Decisions
1. **Separate Usage File (`infracost-usage.yml`):** Pure HCL only prices fixed hourly SKUs; usage-based Azure meters like Storage capacity and Log Analytics ingestion default to `$0` unless modeled in `infracost-usage.yml`.
2. **Environment Matrix (`infracost.yml`):** Evaluates both `env/dev.tfvars` and `env/prod.tfvars` from a single config file so dev changes do not silently break prod budgets.
3. **Graceful Secret Handling in GitHub Actions:** `finops_gate` maps `INFRACOST_API_KEY` at the job `env:` level and gates CLI execution on `if: env.INFRACOST_API_KEY != ''`, allowing fork PRs and unauthenticated runs to still verify HCL and budget-script tests cleanly.
