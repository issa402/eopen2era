# AWS and Terraform Glossary

This glossary explains the terms used in this project in plain language.

## Opengear terms

**Lighthouse**
The central software platform used to manage enrolled Opengear console servers and reach equipment connected to them.

**Opengear node / console server**
A physical Opengear appliance at a site. It connects to equipment through serial or management interfaces and establishes a secure tunnel to Lighthouse.

**Out-of-band (OOB) management**
A recovery path that does not rely on the normal production network. A cellular Opengear connection is a common example.

**Enrollment**
The process that establishes trust between an Opengear node and Lighthouse.

**Enrollment token**
A secret used during enrollment. Do not commit it to Git or put it in Terraform variables.

**External endpoint/address**
The stable public IP address or DNS name nodes use to reach Lighthouse.

**Remote IP Access**
An optional Opengear feature that lets an authorized client reach management networks behind enrolled nodes. It uses UDP 8194 and is disabled in this reference unless approved.

## AWS terms

**AMI — Amazon Machine Image**
A bootable template containing the operating system, disk layout, and Lighthouse software. The AMI is the blueprint; the EC2 instance is the running server. AMI IDs are Region-specific. See [AWS AMIs](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/AMIs.html).

**AWS Marketplace subscription**
Permission for an AWS account to launch a vendor's Marketplace AMI. It does not necessarily include the Lighthouse product license; Opengear says to contact Sales for the license.

**EC2 instance**
The virtual server running Lighthouse.

**Instance type**
The EC2 CPU and memory size, such as `m5.xlarge`. The repository example is not approved sizing; Opengear must size the system against nodes, users, sessions, and retention.

**EBS / gp3**
The persistent virtual disk attached to the EC2 instance. `gp3` is the EBS volume type used for the Lighthouse root disk.

**VPC — Virtual Private Cloud**
An isolated AWS network boundary containing subnets, routes, and security controls.

**CIDR**
Notation for an IP address range, such as `10.200.0.0/24`. IPAM/networking must allocate non-overlapping CIDRs.

**Subnet**
A smaller IP range inside a VPC. The reference uses one public subnet for the Lighthouse instance.

**Availability Zone (AZ)**
One isolated data-center location within an AWS Region. A single-AZ deployment is not highly available.

**Region**
An AWS geographic area such as `us-east-1`. The chosen AMI must exist in the chosen Region.

**Internet Gateway (IGW)**
The VPC component used as the route between a public subnet and the internet.

**Route table**
Rules that tell subnet traffic where to go. `0.0.0.0/0 -> IGW` is the default IPv4 internet route.

**Elastic IP (EIP)**
A stable public IPv4 address that can be associated with the EC2 instance.

**Security group**
A stateful virtual firewall attached to the EC2 instance. It permits only approved protocols, ports, and source ranges.

**Route 53**
AWS DNS. An optional A record can map a friendly name to the Elastic IP.

**KMS — Key Management Service**
Manages encryption keys. This stack creates or reuses a key for the root disk and backup vault.

**CloudWatch**
AWS monitoring and log storage. This stack uses it for EC2 status/CPU alarms and optional VPC Flow Logs.

**VPC Flow Logs**
Network metadata describing accepted and rejected connections. They are not packet captures and are not Lighthouse audit logs.

**SNS — Simple Notification Service**
Sends alarm notifications. Email recipients must confirm their subscription.

**AWS Backup**
Creates infrastructure recovery points for EC2/EBS. It is not proof of an application-consistent Lighthouse backup.

**IAM role**
An AWS identity with permissions. The deployment pipeline and AWS Backup need roles. The Lighthouse EC2 instance has no instance role in this reference because no appliance AWS API requirement was proven.

## Terraform terms

**Terraform configuration (`.tf`)**
The desired AWS infrastructure written as code. Terraform combines all `.tf` files in one directory into one module.

**Root module**
The top-level Terraform directory that an operator runs.

**Provider**
The Terraform plugin that communicates with an API. This repository uses the HashiCorp AWS provider.

**Resource block**
Declares an object Terraform should own, such as an EC2 instance or VPC.

**Data source**
Reads an existing object without owning its lifecycle.

**Variable**
An input to the configuration, such as the AMI ID or approved CIDR.

**Local value**
A calculated value used inside the module.

**Output**
A useful value printed after planning or applying, such as the Elastic IP.

**State**
Terraform's mapping between resource addresses in code and real AWS object IDs. State can contain sensitive data and belongs in the approved encrypted remote backend, never in Git.

**Backend**
The location and locking mechanism for Terraform state. The example expects an approved S3 backend and lock configuration.

**Plan**
A preview of proposed actions. Planning reads AWS but does not deploy the stack.

**Apply**
Executes the reviewed plan and changes AWS.

**Import**
Binds an existing AWS object to one Terraform resource address. Import does not make an unsafe configuration correct; the code must first match the live object.

**Drift**
A difference between Terraform configuration/state and live AWS, often caused by console changes.

**`prevent_destroy`**
A Terraform lifecycle guard in `ec2.tf` that blocks a Terraform-planned instance destruction or replacement. It does not stop deletion through the AWS console or another tool.

**`terraform.tfvars`**
The local values for input variables. The real file is intentionally ignored by Git because it is environment-specific and may contain sensitive operational information.

## Security shorthand

**Least privilege** means allowing only the permissions and network sources required.

**`0.0.0.0/0`** means every IPv4 address. It is prohibited for administrative HTTPS/SSH in this project. Using it for node VPN or enrollment requires a documented exception and compensating controls.

**RPO — Recovery Point Objective** means how much data loss is acceptable.

**RTO — Recovery Time Objective** means how long service recovery may take.

**Private-access service** means the approved path through which administrators reach Lighthouse without exposing the administration interface broadly. Confirm its exact design and egress CIDRs with the responsible team.
