# Repository instructions

This repository is a reference implementation for Opengear Lighthouse on AWS.
It is not an approved production deployment.

## Safety rules

- Never commit credentials, private keys, tokens, real `terraform.tfvars`,
  `backend.hcl`, state files, or saved Terraform plans.
- Keep all example values documentation-safe. Do not publish internal account
  IDs, CIDRs, DNS names, state paths, or security-system addresses.
- Do not run `terraform apply` without explicit change approval.
- Treat account, Region, AMI, sizing, CIDRs, ports, DNS, HA, backup, and recovery
  values as unresolved until recorded as approved in `DECISIONS.md`.
- Do not add Auto Scaling, RDS, ElastiCache, a load balancer, or multi-instance
  behavior unless Opengear confirms that exact design is supported.
- Preserve the wrong-account check, restricted admin rules, IMDSv2, encryption,
  and `prevent_destroy` guardrail.

## Validation

Run from the repository root:

```bash
make check
```

The first deployment must use a reviewed saved plan and a separate human
approval before apply.
