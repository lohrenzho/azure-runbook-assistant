# Azure Runbook Assistant

A read-only incident assistant on Azure. An engineer asks a question like
"payment API is throwing 503s, what do I check?" and gets an answer drawn only
from approved runbooks, with a list of the runbooks it used.

It advises and never changes anything. There are no keys or passwords: every
service signs in to every other service with a managed identity and Azure RBAC.

## How it works

```
Engineer --> Azure Functions (Python, Flex Consumption)
                 |  1. search runbooks (hybrid: keywords + vectors)
                 v
             Azure AI Search  <-- indexer reads runbooks from Blob Storage
                 |                and embeds them with Azure OpenAI
                 |  2. send the best matches + question to the chat model
                 v
             Azure OpenAI (chat model + embedding model)
                 |
                 v
             Answer + cited runbooks

Logs and metrics: Application Insights + Log Analytics
Infrastructure:   Terraform, state kept in an Azure Storage account
```

## Build phases

| Phase | What | Status |
| --- | --- | --- |
| 1. Foundation | Terraform for storage, Azure OpenAI, AI Search, Function app, monitoring, identities and roles | Done (code only, not yet applied) |
| 2. Ingestion | Runbooks, plus a script that creates the search index, skillset and indexer | Next |
| 3. App | The `/ask` function: search, then answer with citations, with unit tests | |
| 4. CI/CD | GitHub Actions with OIDC: lint, tests, validate, security scans, plan, approved apply | |
| 5. Ops | Workbook, alerts, sign-in on the API, budget alert, docs | |

## Repository layout

```
infra/bootstrap/   One-time setup: the storage account that holds Terraform state
infra/             Phase 1 foundation
  versions.tf        Terraform and provider versions, remote state backend
  providers.tf       Azure provider settings
  variables.tf       Inputs you can change
  locals.tf          Names and tags worked out once
  main.tf            Resource group, Log Analytics, Application Insights
  storage.tf         Runbook storage and the Function app's storage
  openai.tf          Azure OpenAI account and two model deployments
  search.tf          Azure AI Search
  function.tf        Function app on the Flex Consumption plan
  roles.tf           Every permission, given to identities (no keys)
  outputs.tf         Useful values printed after apply
```

## Before you run anything

- **Cost.** `search_sku = "free"` keeps phase 1 to a few dollars a month at most.
  `basic` is needed for a fully keyless search setup and costs about $74 a month
  while it exists. Run `terraform destroy` between demos to stop paying.
- **Models.** The default chat model is `gpt-5.4-mini` (version 2026-03-17), because
  Microsoft lists `gpt-4.1-mini` as deprecated. Check that your region offers the
  model before you apply, and change `chat_model` in `terraform.tfvars` if not.
- **Not yet tested on a real subscription.** `terraform validate` passes, but
  nothing here has been applied yet. Expect to fix small things on the first apply.

You need the Azure CLI, Terraform 1.9 or newer, and an Azure subscription where you
can create role assignments (Owner, or Contributor plus User Access Administrator).

## Run it

```bash
az login

# 1. One time only: create the state storage
cd infra/bootstrap
terraform init
terraform apply -var="subscription_id=<your-subscription-id>"
terraform output -raw backend_config > ../backend.hcl

# 2. The foundation
cd ..
cp terraform.tfvars.example terraform.tfvars   # then edit it
terraform init -backend-config=backend.hcl
terraform plan -out=phase1.tfplan
terraform apply phase1.tfplan

# Tear it all down when you're done
terraform destroy
```

## Why it's built this way

- **Keyless.** Storage, Azure OpenAI and Application Insights have key sign-in
  switched off. Each service gets its own managed identity and only the roles it needs.
- **Least privilege.** The API can read the search index and call the models.
  It cannot change the index, the runbooks or anything else.
- **Remote state.** Terraform's record of what exists lives in a versioned storage
  account, so it survives a lost laptop and a pipeline can share it.
- **Pinned versions.** Terraform and provider versions are fixed so a run next month
  behaves like a run today.
