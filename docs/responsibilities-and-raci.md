# Responsibilities and RACI

## Responsibility summary

### Project or service owner

- Coordinates decisions and records owners/evidence in `DECISIONS.md`
- Owns the business requirement and service acceptance
- Coordinates the change window and pilot
- Ensures application configuration and recovery tests are completed

### Cloud/platform team

- Approves or creates the AWS account and deployment role
- Provides the repository, state backend, locking, KMS, and pipeline
- Accepts the Marketplace subscription in the target account
- Reviews Terraform plan/apply and AWS operational controls
- Supplies approved tagging, backup, logging, and notification standards

### Network/IPAM team

- Allocates non-overlapping VPC and subnet CIDRs
- Provides administrator/private-access/bastion public source CIDRs
- Determines node source behavior through internet/LTE carrier NAT
- Approves DNS/FQDN and the independent OOB path
- Validates ports, reachability, and outage behavior with a pilot node

### Security/identity team

- Approves all inbound rules and any broad-source exceptions
- Approves the recovery SSH path, certificate, and logging requirements
- Defines SAML/SSO, RBAC, token handling, and audit expectations
- Confirms administrative access remains possible during the failure scenarios

### Opengear/vendor

- Confirms AMI/version availability and license
- Provides sizing from node/user/session/log requirements
- Confirms supported ports, egress, upgrades, backup/restore, and HA topology
- Supports first-node enrollment and recovery validation

### Operations/NOC

- Owns alarms, runbooks, incident response, patch/upgrade cadence, and restore exercises
- Maintains Lighthouse users, nodes, certificates, and application configuration after handoff
- Confirms SNS subscriptions and log forwarding

## RACI matrix

R = Responsible, A = Accountable, C = Consulted, I = Informed.

| Activity | Service owner | Cloud/platform | Network/IPAM | Security/identity | Opengear | Operations |
|---|---:|---:|---:|---:|---:|---:|
| Approve target AWS account/Region | A | R | C | C | C | I |
| Subscribe to Marketplace AMI | I | R/A | I | I | C | I |
| Purchase/assign Lighthouse license | A/R | I | I | I | C | I |
| Size EC2/storage | A | C | I | I | R | C |
| Allocate VPC/subnet CIDRs | I | C | R/A | C | I | I |
| Approve internet/OOB architecture | A | C | R | R | C | I |
| Approve firewall sources/ports | I | C | R | A | C | I |
| Provide Terraform backend/pipeline | I | R/A | I | C | I | I |
| Review Terraform plan | C | R/A | C | C | I | I |
| Apply approved plan | I | R/A | I | I | I | I |
| Configure Lighthouse application | A | I | C | C | R/C | R |
| Configure SAML/RBAC/certificates | A | I | I | R | C | R |
| Enroll and approve first node | A | I | R | C | C | R |
| Configure alarms/syslog | A | C | I | C | C | R |
| Define/test application backup | A | C | I | C | R/C | R |
| Conduct ISP-off recovery test | A | C | R | C | C | R |
| Approve production acceptance | A | C | C | C | C | R |

## Required named owners before apply

- Service/accountable owner
- Terraform plan/apply operator
- AWS account and state-backend owner
- Network/IPAM approver
- Security exception approver
- Lighthouse application administrator
- Alarm/on-call destination
- Backup and restore-test owner
- Pilot-site engineer
- Opengear support contact

If any of these is unassigned, record the gap rather than assuming a team will pick it up later.
