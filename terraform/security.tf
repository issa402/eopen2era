resource "aws_kms_key" "lighthouse" {
  count                   = var.existing_kms_key_arn == null ? 1 : 0
  description             = "Opengear Lighthouse EBS and backup encryption"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  tags                    = { Name = "${var.name}-ebs-backup" }

  lifecycle {
    # Remove only through an approved decommission and recovery-data review.
    prevent_destroy = true
  }
}

resource "aws_kms_alias" "lighthouse" {
  count         = var.existing_kms_key_arn == null ? 1 : 0
  name          = "alias/${var.name}-ebs-backup"
  target_key_id = aws_kms_key.lighthouse[0].key_id
}

resource "aws_security_group" "lighthouse" {
  name_prefix = "${var.name}-"
  description = "Opengear Lighthouse restricted administration and node tunnels"
  vpc_id      = aws_vpc.lighthouse.id

  lifecycle {
    create_before_destroy = true
  }

  tags = { Name = "${var.name}-sg" }
}

resource "aws_vpc_security_group_ingress_rule" "admin_https" {
  for_each          = var.admin_https_cidrs
  security_group_id = aws_security_group.lighthouse.id
  description       = "Lighthouse Web UI from an approved administration path"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = each.value
}

resource "aws_vpc_security_group_ingress_rule" "admin_ssh" {
  for_each          = var.admin_ssh_cidrs
  security_group_id = aws_security_group.lighthouse.id
  description       = "Lighthouse CLI from an approved recovery path"
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = each.value
}

resource "aws_vpc_security_group_ingress_rule" "node_enrollment" {
  for_each          = var.enable_enrollment_8443 ? var.node_enrollment_cidrs : toset([])
  security_group_id = aws_security_group.lighthouse.id
  description       = "Opengear enrollment-only REST API"
  ip_protocol       = "tcp"
  from_port         = 8443
  to_port           = 8443
  cidr_ipv4         = each.value
}

resource "aws_vpc_security_group_ingress_rule" "node_vpn" {
  for_each          = var.node_vpn_cidrs
  security_group_id = aws_security_group.lighthouse.id
  description       = "Enrolled Opengear node VPN"
  ip_protocol       = "udp"
  from_port         = 1194
  to_port           = 1194
  cidr_ipv4         = each.value
}

resource "aws_vpc_security_group_ingress_rule" "remote_ip_access" {
  for_each          = var.enable_remote_ip_access ? var.remote_ip_access_cidrs : toset([])
  security_group_id = aws_security_group.lighthouse.id
  description       = "Optional Opengear Remote IP Access"
  ip_protocol       = "udp"
  from_port         = 8194
  to_port           = 8194
  cidr_ipv4         = each.value
}

resource "aws_vpc_security_group_egress_rule" "all_ipv4" {
  security_group_id = aws_security_group.lighthouse.id
  description       = "Outbound DNS NTP updates licensing and node responses"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}
