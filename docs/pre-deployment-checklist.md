# Pre-Deployment Checklist

Do not run `terraform apply` until the relevant items are complete and evidenced in the change record or `DECISIONS.md`.

## Architecture and ownership

- [ ] Architecture approved the target AWS account.
- [ ] Architecture approved the Region and failure-domain strategy.
- [ ] The OOB path does not depend solely on the network Lighthouse is meant to recover.
- [ ] Service, cloud, network, security, operations, and backup owners are named.
- [ ] Single-instance/single-AZ availability is accepted, or vendor HA work is complete.
- [ ] RPO and RTO are approved.

## Vendor and licensing

- [ ] Opengear confirmed the exact Lighthouse version.
- [ ] The target AWS account accepted the Marketplace subscription.
- [ ] The exact Region-specific AMI ID was recorded.
- [ ] The Lighthouse license is purchased/available.
- [ ] Opengear approved EC2 sizing using expected nodes, users, sessions, and retention.
- [ ] Opengear approved the root-volume size for the selected AMI.
- [ ] Required outbound destinations/protocols are documented, or open egress is explicitly accepted.
- [ ] Supported upgrade, application backup, restore, and HA procedures are documented.

## Network and DNS

- [ ] IPAM allocated the VPC CIDR.
- [ ] IPAM allocated a subnet CIDR contained within that VPC CIDR.
- [ ] Neither CIDR overlaps company or partner networks.
- [ ] Administrator HTTPS source CIDRs are exact and do not include `0.0.0.0/0`.
- [ ] SSH is disabled or restricted to approved recovery CIDRs.
- [ ] UDP 1194 node sources are known; any `0.0.0.0/0` exception is approved in writing.
- [ ] TCP 8443 is either disabled or its sources and enrollment controls are approved.
- [ ] UDP 8194 is disabled unless Remote IP Access is required.
- [ ] UDP 1195/multi-instance requirements were evaluated.
- [ ] Public FQDN and Route 53 zone ownership are approved.
- [ ] TLS certificate ownership and installation procedure are approved.
- [ ] DNS and NTP servers for Lighthouse are known.

## AWS and Terraform

- [ ] State bucket, state key, state KMS key, locking mechanism, and access role are confirmed.
- [ ] State bucket versioning, public-access block, encryption, and recovery are confirmed.
- [ ] CI/CD or operator uses short-lived credentials, not committed access keys.
- [ ] `aws sts get-caller-identity` matches `target_account_id`.
- [ ] The existing or new EC2 public key is approved; no private key is in the repo.
- [ ] KMS policy supports EBS and AWS Backup use.
- [ ] Required tags, cost center, owner, and change reference are final.
- [ ] Alarm email/on-call endpoint is approved and staffed.
- [ ] Backup retention is approved.
- [ ] AWS service quotas are sufficient.

## Repository hygiene

- [ ] No private keys, passwords, tokens, license data, or credentials are present.
- [ ] Every `REPLACE` and documentation example value has been replaced locally.
- [ ] `terraform.tfvars`, `backend.hcl`, state files, and saved plans are ignored by Git.
- [ ] The AMI ID is pinned; no uncontrolled "latest" selection is used.
- [ ] The code and provider lock file were peer-reviewed.

## Plan gate

- [ ] `terraform fmt -check -recursive` passes.
- [ ] `terraform init -backend=false` or the approved backend initialization passes.
- [ ] `terraform validate` passes.
- [ ] Security/lint scanning passes or exceptions are documented.
- [ ] `terraform plan -out=tfplan` ran in the approved account and state.
- [ ] The saved plan is tied to the reviewed commit and protected as sensitive data.
- [ ] Reviewers understand every add/change/replace/destroy action.
- [ ] No unexpected replacement or destruction exists.
- [ ] Apply approval and change window are recorded.

## Post-deployment readiness

- [ ] Lighthouse application administrator is available.
- [ ] First pilot node/site is selected.
- [ ] Enrollment token handling and manual approval procedure are ready.
- [ ] Syslog/SIEM destination is ready.
- [ ] Application and AWS alarm tests are scheduled.
- [ ] Restore exercise and ISP-off recovery test are scheduled.
