# File-by-File Guide

## How Terraform reads this repository

Terraform does not execute files in filename order. When run from `terraform/`, it loads all `.tf` files in that directory as one combined root module. The split exists to make ownership and review easier.

Files ending in `.example` are documentation/templates and are not automatically loaded as active configuration. Copy them to their active names only after obtaining approved values.

## Root files

| File | What it does | What you normally change |
|---|---|---|
| `README.md` | Project entry point, safety boundary, quick start, and documentation map | Keep workflow and status current |
| `DECISIONS.md` | Records proposed values, approvals, owners, and unresolved decisions | Update statuses with evidence; do not silently turn proposals into decisions |
| `AGENTS.md` | Instructions for humans and coding agents working in the repo | Update when project workflow changes |
| `.gitignore` | Prevents state, plans, local variables, keys, and generated files from entering Git | Extend when new local artifacts appear |
| `Makefile` | Provides consistent format, validation, and test commands | Keep commands aligned with CI |
| `SECURITY.md` | Defines disclosure and secret-handling boundaries | Keep security contacts/process current |
| `.github/workflows/terraform-checks.yml` | Runs formatting, validation, and mocked tests in CI | Pin and review action/tool upgrades |

## Terraform files in `terraform/`

| File | What it does | What you normally change |
|---|---|---|
| `versions.tf` | Pins supported Terraform and AWS-provider version ranges | Change only through reviewed provider upgrades |
| `backend.tf` | Declares the remote S3 backend without hard-coding company-specific settings | Usually unchanged |
| `backend.hcl.example` | Template for bucket, key, Region, encryption key, lock table, and access role | Copy to `backend.hcl`, then replace every placeholder locally |
| `providers.tf` | Configures AWS Region/default tags and refuses the wrong AWS account | Approved Region, account guard, and tag policy are supplied through variables |
| `variables.tf` | Declares inputs, types, defaults, descriptions, and safety validation | Add validation when new inputs are added |
| `terraform.tfvars.example` | Reviewable example of environment values | Copy to `terraform.tfvars`; replace every example/placeholder |
| `locals.tf` | Calculates selected AZ, SSH key, KMS key, and alarm actions; checks paired inputs | Normally unchanged unless behavior changes |
| `network.tf` | Creates VPC, public subnet, Internet Gateway, route table, and association | Change only after network/IPAM approval |
| `security.tf` | Creates/reuses KMS and creates the security group rules | Approved source CIDRs and feature flags come from variables |
| `ec2.tf` | Pins the AMI, handles an EC2 key pair, launches Lighthouse, encrypts the disk, and attaches an EIP | AMI, size, disk, and key inputs come from tfvars |
| `dns.tf` | Optionally maps a Route 53 A record to the Elastic IP | DNS zone/name supplied through variables |
| `flow-logs.tf` | Optionally sends VPC Flow Logs to CloudWatch Logs with an IAM role | Retention and enablement are inputs |
| `monitoring.tf` | Creates EC2 status/CPU alarms and optional SNS email | Email and threshold are inputs; add application monitoring separately |
| `backup.tf` | Creates backup role, vault, daily plan, retention, and instance selection | Retention and enablement are inputs |
| `outputs.tf` | Prints account, network IDs, instance ID, EIP, URL, endpoint, and KMS key | Add outputs only when consumers need them |
| `imports.tf.example` | Examples for adopting a manually created instance/EIP/security group | Copy selected blocks only after ownership is proven |
| `.terraform.lock.hcl` | Pins the selected provider build and checksums | Commit reviewed provider selections; update deliberately |
| `tests/lighthouse.tftest.hcl` | Mocked plans and security regression tests | Add tests with each new guardrail or behavior |

## The most important input files

### `terraform.tfvars`

Contains the deployment decisions:

- Target AWS account and Region
- Exact Marketplace AMI ID
- EC2 and storage sizing
- VPC/subnet CIDRs
- Administrative and node source CIDRs
- Feature switches for enrollment, Remote IP Access, logs, and backups
- DNS and alarm settings
- Required corporate tags

Never put passwords, private SSH keys, enrollment tokens, license keys, or API tokens in this file.

### `backend.hcl`

Tells `terraform init` where the authoritative state lives and how access/locking works. State is not a backup of Lighthouse; it is Terraform's ownership database.

Never invent the bucket, key, KMS key, role, or lock table. Obtain them from the platform team.

## Files for normal deployment versus adoption

For a new deployment, use the normal `.tf` files and do not copy `imports.tf.example`.

For an existing manual deployment:

1. Prove the current owner of every object.
2. Make configuration match live AWS exactly.
3. Copy only the required import blocks.
4. Require a plan with imports and no unapproved changes/replacements/destroys.
5. Bind each AWS object into exactly one Terraform state.

## What is intentionally outside these files

The Terraform files do not configure Lighthouse license, local users, SAML/SSO, RBAC, certificates, tokens, application backup, syslog, node inventory, or serial ports. Document and automate those only through vendor-supported interfaces and a separately approved design.
