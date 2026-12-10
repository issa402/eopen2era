# Architecture and Traffic Flow

## What this system is

Opengear Lighthouse is the central control plane for Opengear console servers installed at remote sites. The console servers connect to routers, switches, firewalls, and other equipment. Lighthouse gives approved engineers one place to reach those devices, including during a production-network outage.

This repository deploys the **AWS infrastructure around Lighthouse**. Opengear supplies the Lighthouse software as an Amazon Machine Image (AMI), and AWS runs that image as an EC2 virtual machine.

## Proposed placement

The preferred enterprise design is a dedicated out-of-band (OOB) management or recovery AWS account. A shared-services account is only a fallback candidate and requires Architecture approval. The Region, account, CIDRs, instance size, and disk size in the examples are proposals—not approved production values.

Avoid making the recovery service depend on the production Transit Gateway, centralized inspection path, or another component it is expected to help recover. Independence is part of the design, not an implementation detail.

## Component diagram

```text
 Administrators
      |
      | HTTPS 443 (SSH 22 only for approved recovery)
      v
 SSO/private-access/recovery path
      |
      v
 Public DNS name -> Elastic IP
                       |
                       v
              +-------------------+
              | AWS security group |
              +-------------------+
                       |
                       v
              Lighthouse EC2 instance
              encrypted gp3 root disk
                       ^
                       |
 Opengear nodes -------+-- UDP 1194: node VPN
 at remote sites       +-- TCP 8443: optional enrollment-only API

 Supporting AWS services:
 - Route 53: optional public name
 - CloudWatch: EC2 alarms and flow-log storage
 - AWS Backup: infrastructure recovery points
 - KMS: EBS and backup encryption
```

## Why the subnet is public

The nodes may connect from internet or LTE carrier networks. The design therefore gives Lighthouse a stable Elastic IP and a subnet route to an Internet Gateway. A public subnet alone does not open every port: the security group still controls permitted inbound traffic.

AWS explains the relationship among the route table, Internet Gateway, public address, and security group in its [Internet Gateway guide](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Internet_Gateway.html).

## Port and flow matrix

| Source | Destination | Protocol/port | Purpose | Default posture |
|---|---|---:|---|---|
| Approved administrators | Lighthouse | TCP 443 | Web UI and REST API | Restricted CIDRs only |
| Approved recovery hosts | Lighthouse | TCP 22 | SSH recovery | Disabled or tightly restricted |
| Enrolled Opengear nodes | Lighthouse | UDP 1194 | OpenVPN node tunnel | Approved node sources; broad access needs an exception |
| Nodes being enrolled | Lighthouse | TCP 8443 | Optional enrollment-only API | Enable only if selected and also enable in Lighthouse |
| IP Access clients | Lighthouse | UDP 8194 | Optional Remote IP Access | Disabled unless required |
| Secondary Lighthouse | Lighthouse | UDP 1195 | Vendor multi-instance VPN | Not included in this single-instance design |
| Lighthouse | Internet/services | Various | DNS, NTP, licensing, updates, replies | Open egress until vendor matrix is confirmed |

Opengear's AWS documentation lists TCP 443, optional TCP 22, UDP 1194, optional UDP 1195, and optional TCP 8443. See the [Opengear AWS installation documentation](https://resources.opengear.com/lighthouse/manuals/24.06.02/Content/UA/Installation/Cloud/AWS/Installing-in-AWS.htm). Remote IP Access uses UDP 8194 according to the [Opengear IP Access documentation](https://resources.opengear.com/lighthouse/manuals/23.10/Content/Enable_IP_Access_in_Lighthouse.htm).

## Enrollment lifecycle

1. The AWS stack is deployed and Lighthouse is initialized.
2. The public Elastic IP or DNS name is configured as the Lighthouse external endpoint.
3. An enrollment token or approved enrollment method is configured in Lighthouse.
4. A node contacts Lighthouse, normally through the enrollment endpoint.
5. An administrator approves the node according to policy.
6. The enrolled node establishes its ongoing VPN on UDP 1194.
7. Engineers use Lighthouse to reach equipment attached to the node.

Opening TCP 8443 in AWS does not enable the service inside Lighthouse. The alternate enrollment-only API must also be enabled in Lighthouse. See [Opengear session settings](https://resources.opengear.com/lighthouse/manuals/25.07/Content/5_Setting-Up-Lighthouse/Examine-or-Modify-LH-Session-Settings.htm).

## What is deliberately not present

- No load balancer or Auto Scaling Group
- No RDS or ElastiCache
- No configuration-management agent
- No vendor-specific HA topology
- No direct dependency on production transit by default

Opengear documents limitations on AWS database, Redis, and AWS scaling functionality. Do not add those patterns without written vendor support.

## Availability reality

The reference stack creates one instance in one Availability Zone. Backups improve recoverability, but they do not make the appliance highly available. If the required RTO cannot tolerate a rebuild or restore, obtain an Opengear-supported multi-instance/DR design and licensing before production approval.
