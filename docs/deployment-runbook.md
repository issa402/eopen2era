# Deployment Runbook

This runbook separates safe preparation, reviewed AWS deployment, and vendor application configuration. Commands are examples; use the approved company pipeline when one exists.

## 1. Prepare approved local inputs

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
cp backend.hcl.example backend.hcl
```

Replace every placeholder. Do not paste secrets, private keys, enrollment tokens, passwords, or license keys into either file.

Before continuing, verify:

```bash
aws sts get-caller-identity
```

The returned account must match the approved `target_account_id`. The Terraform configuration contains a second account guard, but the operator should verify independently.

## 2. Initialize and validate

```bash
terraform init -backend-config=backend.hcl
terraform fmt -check -recursive
terraform validate
```

`init` connects to the authoritative backend and downloads providers. `fmt` checks style. `validate` checks configuration and provider schema. None of these proves that the design is approved.

## 3. Create and review the plan

```bash
terraform plan -out=tfplan
terraform show tfplan
```

Treat a saved plan as sensitive: it may contain infrastructure details or provider data. Do not commit it or attach it to an unrestricted ticket.

Review at minimum:

- Correct account and Region
- Correct Marketplace AMI ID
- Approved VPC/subnet CIDRs
- Exact administrative and node sources
- No unexpected open administrative access
- One expected EC2 instance and EIP
- Correct encryption, backup, logs, DNS, alarms, and tags
- No unexpected replacement or destruction

## 4. Apply the exact reviewed plan

After the recorded approval:

```bash
terraform apply tfplan
```

Do not generate a different plan at apply time unless the new plan is reviewed again.

Record the outputs:

```bash
terraform output
```

Operationally relevant outputs include the instance ID, Elastic IP, optional Lighthouse URL, node VPN endpoint, security group, VPC/subnet IDs, and KMS key ARN.

## 5. Confirm AWS infrastructure

- EC2 status checks pass.
- EIP is associated with the intended instance.
- Route 53 resolves to the EIP if enabled.
- Root EBS volume is encrypted with the approved KMS key.
- Security-group rules match the reviewed plan.
- Flow Logs deliver records if enabled.
- CloudWatch alarms exist.
- SNS recipient confirms the subscription.
- AWS Backup selection and vault are present.
- A post-apply `terraform plan` is clean.

## 6. Configure Lighthouse (not Terraform)

Follow the selected Opengear version's Marketplace instructions.

1. Connect using the vendor-documented `lhadmin` account and approved EC2 key pair.
2. Set the required strong password through the supported procedure.
3. Apply the Lighthouse license.
4. Configure DNS and NTP.
5. Configure the EIP or FQDN as the external endpoint.
6. Install the approved TLS certificate.
7. Configure SAML/SSO, local recovery access, RBAC, and session policy.
8. Enable the TCP 8443 enrollment-only API only if the design uses it.
9. Configure syslog/SIEM forwarding and application alerts.
10. Configure vendor-supported application backup.

Never pass a plaintext password through shell history or Terraform userdata unless the vendor and security teams explicitly approve a protected mechanism.

## 7. Enroll a pilot node

1. Create/rotate the approved enrollment token or bundle.
2. Configure the node with the Lighthouse EIP/FQDN and selected enrollment port.
3. Confirm it appears as pending.
4. Validate identity and manually approve it unless policy explicitly allows auto-approval.
5. Confirm the UDP 1194 VPN is established.
6. Confirm authorized Lighthouse access to one attached test device.
7. Rotate/revoke temporary enrollment material according to policy.

## 8. Acceptance tests

- Web UI works only from approved administrator paths.
- SSH is unavailable or works only from the recovery path.
- Unapproved sources cannot reach administrative services.
- Pilot node remains connected over its intended internet/LTE path.
- Serial console access works during an approved simulated production-network outage.
- Application and infrastructure alarms reach the on-call destination.
- A backup is created and a documented restore test is scheduled.
- The final Terraform plan is clean.

## Stop conditions

Stop and escalate if:

- The authenticated account or Region is wrong.
- The AMI is unavailable or not the approved version.
- Terraform proposes replacement or destruction that was not explicitly reviewed.
- Any administrative port is open to the internet.
- A required security exception has no approver.
- The plan uses placeholder/example values.
- State ownership conflicts with another Terraform state or CloudFormation stack.
- Vendor sizing, license, or backup/HA requirements remain unresolved.
