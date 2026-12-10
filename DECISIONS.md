# Deployment decisions

This file is the approval ledger. Values shown in examples are not decisions.
Update the table through normal review before producing a production plan.

| Decision | Status | Approved value | Owner/evidence |
|---|---|---|---|
| AWS account and account purpose | Unknown | — | Cloud Architecture |
| AWS Region | Unknown | — | Cloud Architecture/Opengear |
| Independent recovery path | Unknown | — | Network Architecture |
| Marketplace subscription | Unknown | — | Cloud Platform/Procurement |
| Lighthouse version and AMI ID | Unknown | — | Opengear/Cloud Platform |
| AMI owner ID and Marketplace product code | Unknown | — | Cloud Platform/Security |
| Lighthouse license | Unknown | — | Procurement/Opengear |
| Instance size | Unknown | — | Opengear/Capacity owner |
| Root-volume size | Unknown | — | Opengear/Operations |
| VPC and subnet CIDRs | Unknown | — | IPAM/Networking |
| Administrator HTTPS sources | Unknown | — | Security/Networking |
| SSH recovery path | Unknown | — | Security/Operations |
| Node VPN sources and exceptions | Unknown | — | Security/Networking |
| TCP/8443 enrollment design | Unknown | — | Opengear/Security |
| Remote IP Access requirement | Unknown | — | Network Operations |
| Public DNS and TLS ownership | Unknown | — | DNS/Security |
| Terraform backend and pipeline | Unknown | — | Cloud Platform |
| Monitoring and log destinations | Unknown | — | Operations/Security |
| Outbound egress and vendor destination matrix | Unknown | — | Opengear/Security |
| Infrastructure and application backup | Unknown | — | Operations/Opengear |
| RPO, RTO, and restore test | Unknown | — | Service owner |
| HA/multi-instance requirement | Unknown | — | Architecture/Opengear |
| Pilot node/site | Unknown | — | Network Operations |
| Production service owner | Unknown | — | Management |

Allowed statuses are `Unknown`, `Proposed`, `Approved`, and `Rejected`.
