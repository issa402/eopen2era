# Operations and Recovery

## Two operational layers

Operate Lighthouse as two related but distinct layers:

1. **AWS infrastructure:** EC2, EBS, EIP, VPC, security group, DNS, KMS, CloudWatch, Flow Logs, and AWS Backup.
2. **Lighthouse application:** users, SAML/RBAC, certificates, license, nodes, VPN, enrollment, application logs, application backup, and upgrades.

A green EC2 status check does not prove that the Lighthouse application or node VPN is healthy.

## Monitoring baseline

The Terraform reference provides EC2 status-check and high-CPU alarms. Production monitoring should also cover, through vendor-supported methods:

- HTTPS application login/health
- Disk capacity and memory pressure
- Lighthouse services
- Certificate expiration
- License status
- Node VPN connectivity and node count
- Enrollment failures and pending nodes
- Authentication/authorization events
- Backup success/failure
- Syslog/SIEM delivery
- DNS and NTP health

Define severity, owner, notification path, and response for each alarm. An alarm with no staffed destination is not an operational control.

## Routine operations

### Daily

- Review critical application and infrastructure alarms.
- Investigate unexpected node disconnects or authentication events.
- Confirm scheduled backup jobs did not fail.

### Weekly

- Review pending/unknown nodes and administrative changes.
- Confirm log delivery and storage capacity.
- Review security-group or route changes through CloudTrail/change management.

### Monthly or policy cadence

- Review Lighthouse users, roles, SAML mappings, SSH keys, and recovery accounts.
- Review exposed CIDRs and whether broad node/enrollment access can be narrowed.
- Review AWS costs, backup retention, and KMS status.
- Run a read-only Terraform drift plan; never auto-apply drift.
- Review available vendor updates and security advisories.

### Quarterly or approved cadence

- Test a Lighthouse application restore.
- Test AWS infrastructure reconstruction or EBS recovery.
- Exercise the alternate administrative path.
- Run an ISP-off/production-network-off pilot test.
- Confirm RPO/RTO evidence and update the runbook.

## Backup layers

### AWS Backup

Protects EC2/EBS infrastructure recovery points. It can help recreate the virtual disk and instance state but does not guarantee an application-consistent Lighthouse backup.

### Lighthouse application backup

Use the Opengear-supported export/backup process for application configuration and data. Store it in an approved, encrypted, access-controlled location with tested retention.

Both layers are required unless the approved recovery design explicitly proves otherwise.

## Recovery scenarios

### Instance is unhealthy but volume is intact

1. Preserve evidence and confirm the incident scope.
2. Check EC2 system/instance status, console output, networking, and KMS access.
3. Follow the vendor-supported restart/recovery sequence.
4. Do not casually replace the instance; `prevent_destroy` exists to force review.
5. Validate application, VPN, node, and administrator connectivity after recovery.

### Instance or volume is lost

1. Declare the incident and record the recovery point selection.
2. Restore through the approved AWS Backup/EBS procedure.
3. Reassociate or confirm the stable EIP/DNS endpoint as designed.
4. Restore/validate Lighthouse application data using the vendor procedure.
5. Confirm certificates, license, external endpoints, users, and nodes.
6. Run a clean Terraform plan and reconcile only reviewed drift.

### Region is unavailable

The single-Region reference stack does not solve this scenario. Use the pre-approved Opengear-supported cross-Region/multi-instance design. AMIs are Region-specific, and a recovery Region needs an available/subscribed or copied approved image plus infrastructure, state, license, DNS, and application recovery procedures.

### Credentials or enrollment token are exposed

1. Revoke/rotate the exposed credential immediately.
2. Preserve audit evidence and notify Security.
3. Review authentication, enrollment, and node activity for misuse.
4. Search repositories, state, plans, logs, and tickets for copies.
5. Remove the secret from current storage and follow the organization's history-cleaning procedure where required.

## Drift and emergency changes

Terraform does not lock the AWS console. If an emergency change is made:

1. Record who changed what and why.
2. Decide whether the change is approved intent or should be reverted.
3. Update code for approved intent, then review a new plan.
4. Revert through a reviewed plan for rejected drift.
5. Never automatically overwrite critical networking drift.

## Decommission

Decommission requires explicit approval because `prevent_destroy` blocks Terraform destruction of the instance. Before removing that guard:

- Confirm node migration and license disposition.
- Take required final application and infrastructure backups.
- Preserve audit data according to retention policy.
- Remove DNS and access paths in the approved order.
- Confirm EIP, backup, KMS, log, and state-retention requirements.
- Review and apply the final destroy plan under change control.
