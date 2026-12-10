# Security policy and deployment boundaries

Do not report public-repository security issues by opening a public issue if the
report contains credentials, internal addresses, account details, or exploitable
deployment information. Contact the repository owner privately instead.

## Never commit

- AWS credentials, SSO caches, tokens, passwords, or private keys
- Real `terraform.tfvars` or `backend.hcl`
- Terraform state or saved plans
- Internal account inventories, CIDRs, DNS names, or security-system addresses
- Lighthouse licenses, enrollment tokens, certificates, or node exports

## Required controls

- Review all Terraform plans before apply.
- Prohibit public TCP/443 and TCP/22 administration.
- Treat public node VPN or enrollment rules as documented exceptions.
- Require IMDSv2, encryption, wrong-account checking, and protected destruction.
- Validate Lighthouse authentication, SSO/RBAC, TLS, logging, backup, and recovery
  separately; this Terraform stack does not configure those application controls.
