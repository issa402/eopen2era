# Opengear Lighthouse on AWS

Terraform reference implementation and onboarding material for hosting the
Opengear Lighthouse virtual appliance on AWS.

> **Status: reference design, not an approved production deployment.** Account,
> Region, AMI, sizing, CIDRs, access sources, DNS, HA, backup, and recovery must
> be approved before `terraform apply`.

## Start here

- Becoming independent with Terraform: [Terraform mastery course](docs/terraform-mastery.md)
- Preparing for a meeting: [meeting preparation](docs/meeting-prep.md)
- Learning the architecture: [architecture and traffic flow](docs/architecture-and-traffic-flow.md)
- Decoding terminology: [AWS and Terraform glossary](docs/aws-and-terraform-glossary.md)
- Understanding every file: [file-by-file guide](docs/file-by-file-guide.md)
- Finding the right owner: [responsibilities and RACI](docs/responsibilities-and-raci.md)
- Checking readiness: [pre-deployment checklist](docs/pre-deployment-checklist.md)
- Deploying after approval: [deployment runbook](docs/deployment-runbook.md)
- Operating and recovering: [operations and recovery](docs/operations-and-recovery.md)
- Recording approvals: [decision ledger](DECISIONS.md)

## What this repository does

The Terraform in [`terraform/`](terraform/) creates the AWS-side environment:

- dedicated VPC, public subnet, Internet Gateway, and route table;
- security rules for approved administration and Opengear node connections;
- one EC2 instance from a pinned Opengear Lighthouse AMI;
- encrypted gp3 root storage and a stable Elastic IP;
- optional public Route 53 record;
- VPC Flow Logs, EC2 alarms, optional email notification, and AWS Backup.

```text
Administrator -> approved path -> TCP 443/22 -> EIP or FQDN
Opengear node  -> Internet/LTE  -> UDP 1194  -> Lighthouse EC2
Node enrollment (optional)      -> TCP 8443  -> Lighthouse EC2
```

An **AMI** is the bootable template containing the operating system and
Lighthouse software. **EC2** is the running virtual server created from that
template.

## What this repository does not do

It does not configure the Lighthouse license, initial password, SAML/SSO,
RBAC, TLS certificates, enrollment tokens, node approvals, serial ports,
application backups, or vendor-specific HA. Those are post-deployment tasks.

Opengear documents limitations for AWS managed databases, Redis, and AWS
scalability features. Do not add RDS, ElastiCache, Auto Scaling, or a load
balancer without confirmation from Opengear for the exact design.

## Safe local validation

Requirements:

- Terraform 1.7 or later
- Internet access to download the HashiCorp AWS provider

```bash
make check
```

This formats-checks the configuration, initializes without the production
backend, validates it, and runs mocked Terraform tests. It does not contact or
modify a production AWS account.

## Approved deployment flow

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
cp backend.hcl.example backend.hcl
# Replace every placeholder through the approval process.

terraform init -backend-config=backend.hcl
terraform fmt -check -recursive
terraform validate
terraform test
terraform plan -out=tfplan
# Review and approve the saved plan before the following command.
terraform apply tfplan
```

Real input files, state, plans, credentials, and private keys are excluded by
`.gitignore` and must never be committed.

## Primary official references

- [Opengear: install Lighthouse in AWS](https://resources.opengear.com/lighthouse/manuals/24.06.02/Content/UA/Installation/Cloud/AWS/Installing-in-AWS.htm)
- [Opengear: current Lighthouse documentation](https://resources.opengear.com/lighthouse/manuals/latest.html)
- [AWS: Amazon Machine Images](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/AMIs.html)
- [AWS: Internet gateways](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Internet_Gateway.html)
- [Terraform: S3 backend](https://developer.hashicorp.com/terraform/language/backend/s3)
