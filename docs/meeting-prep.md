# Meeting Preparation

## 60-second explanation

> We are deploying Opengear Lighthouse as a vendor-supported virtual appliance in AWS. Opengear supplies a Marketplace AMI, which is the bootable template containing Lighthouse. Terraform creates the dedicated recovery VPC, one EC2 instance, encrypted storage, a stable public IP, restricted firewall rules, DNS, logs, alarms, and backups. Networking must supply the approved CIDRs, administrator sources, node connectivity, DNS, and an independent recovery path. Security must approve the public ports and any broad carrier-address exception. Opengear must confirm the AMI, license, sizing, application backup, and HA design. The current values are proposals, so the immediate objective is to settle decisions and produce a reviewed plan—not blindly apply it.

## The three distinctions to remember

1. **AMI versus EC2:** the AMI is the bootable template; EC2 is the running Lighthouse server.
2. **AWS versus Lighthouse:** Terraform builds AWS infrastructure; administrators configure the Lighthouse application afterward.
3. **Backup versus availability:** backups help recovery; one instance in one AZ is still not highly available.

## Decisions needed in the meeting

| Decision | Proposed/example only | Required owner |
|---|---|---|
| AWS account | Dedicated OOB/recovery account; shared services only as fallback | Architecture/cloud |
| Region | Example uses `us-east-1` | Architecture/Opengear |
| Lighthouse version/AMI | Placeholder AMI | Opengear/cloud |
| License | Not supplied by Terraform | Service owner/Opengear |
| Instance size | Repository example uses `m5.xlarge`; not approved | Opengear/cloud |
| Root disk | Repository example uses 60 GiB; verify the exact AMI minimum | Opengear/cloud |
| VPC/subnet CIDRs | Documentation examples | IPAM/network |
| Admin path | Private-access/bastion/recovery source ranges unknown | Network/security |
| Node VPN sources | May be dynamic carrier addresses | Network/security |
| Enrollment | TCP 8443 proposed | Service/Opengear/security |
| Remote IP Access | Disabled by default | Service/security |
| DNS/TLS | Placeholder FQDN; certificate not automated | Network/security |
| HA/DR | Single instance only | Service/Opengear/architecture |
| State/pipeline | Placeholders | Cloud/platform |
| RPO/RTO and restore | Unknown | Service/operations |

## Questions to ask

1. Which AWS account and Region are approved?
2. Has the target account accepted the Marketplace subscription?
3. What exact Lighthouse release and Region-specific AMI ID are approved?
4. Who owns the license and Opengear support relationship?
5. How many nodes, users, concurrent sessions, and retained logs must the system support?
6. Has Opengear approved the EC2 and storage sizes?
7. What non-overlapping VPC and subnet CIDRs did IPAM allocate?
8. Does the recovery path remain usable when the production network, Transit Gateway, central firewall, private-access service, ISP, or primary identity provider is unavailable?
9. What exact CIDRs may use HTTPS and optional SSH?
10. Do LTE nodes require UDP 1194 from `0.0.0.0/0`, and who approves that exception?
11. Is TCP 8443 required, and what token-rotation/manual-approval controls apply?
12. Is Remote IP Access or multi-instance VPN required?
13. What public FQDN, Route 53 zone, and TLS certificate are approved?
14. What backend, state key, KMS key, lock mechanism, deployment role, and pipeline are authoritative?
15. Who configures SAML/RBAC, recovery accounts, syslog, nodes, and application backup?
16. What are the RPO/RTO and the tested recovery sequence?
17. Is one instance acceptable, or is vendor-supported HA/DR required?
18. Which site/node is the pilot, and who will perform the outage test?

## Answers you should not accept without evidence

- “Use the latest AMI.” Record an exact approved AMI ID and version.
- “Use the shared-services account.” Obtain Architecture approval and explain OOB independence.
- “Open it to the internet; the app is secure.” Record source ranges, exceptions, and compensating controls.
- “AWS Backup covers us.” Require the Lighthouse application backup and restore test.
- “It is highly available because it is in AWS.” One instance in one AZ is not HA.
- “We can add Auto Scaling/RDS later.” Opengear documents AWS platform limitations; obtain vendor support first.
- “Terraform will configure everything.” It does not configure the Lighthouse application.

## Meeting outcome checklist

Leave the meeting with:

- Named decision owners and due dates
- Approved account/Region or a documented escalation
- Marketplace and licensing owner
- Vendor sizing request and expected answer date
- IPAM allocation request/approval
- Port/source matrix and security exception path
- DNS/TLS owner
- State/pipeline owner
- RPO/RTO and HA decision owner
- Pilot node/site and acceptance-test owner
- A clear statement that `terraform apply` is blocked until required approvals are complete

## What success looks like

The next safe milestone is not “the server exists.” It is:

```text
Approved decisions
  -> complete local inputs
  -> formatting and validation pass
  -> reviewed Terraform plan
  -> approved apply
  -> configured Lighthouse
  -> enrolled pilot node
  -> tested recovery path and restore procedure
```
