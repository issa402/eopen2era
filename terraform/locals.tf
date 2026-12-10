locals {
  availability_zone  = coalesce(var.availability_zone, data.aws_availability_zones.available.names[0])
  vpc_prefix_bits    = tonumber(split("/", var.vpc_cidr)[1])
  subnet_prefix_bits = tonumber(split("/", var.public_subnet_cidr)[1])
  vpc_network_number = sum([
    for index, octet in split(".", cidrhost(var.vpc_cidr, 0)) :
    tonumber(octet) * pow(256, 3 - index)
  ])
  subnet_network_number = sum([
    for index, octet in split(".", cidrhost(var.public_subnet_cidr, 0)) :
    tonumber(octet) * pow(256, 3 - index)
  ])
  key_name      = var.existing_key_name != null ? var.existing_key_name : try(aws_key_pair.lighthouse[0].key_name, null)
  kms_key_arn   = coalesce(var.existing_kms_key_arn, try(aws_kms_key.lighthouse[0].arn, null))
  alarm_actions = var.alarm_email == null ? [] : [aws_sns_topic.lighthouse[0].arn]
}

resource "terraform_data" "input_validation" {
  lifecycle {
    precondition {
      condition     = (var.existing_key_name == null) != (var.ssh_public_key == null)
      error_message = "Set exactly one of existing_key_name or ssh_public_key."
    }

    precondition {
      condition     = !var.enable_enrollment_8443 || length(var.node_enrollment_cidrs) > 0
      error_message = "node_enrollment_cidrs cannot be empty when enable_enrollment_8443 is true."
    }

    precondition {
      condition     = !var.enable_remote_ip_access || length(var.remote_ip_access_cidrs) > 0
      error_message = "remote_ip_access_cidrs cannot be empty when enable_remote_ip_access is true."
    }

    precondition {
      condition     = (var.dns_zone_id == null) == (var.dns_name == null)
      error_message = "Set both dns_zone_id and dns_name, or set neither."
    }

    precondition {
      condition     = !contains(var.node_vpn_cidrs, "0.0.0.0/0") || var.allow_public_node_vpn
      error_message = "Set allow_public_node_vpn=true only after approving a 0.0.0.0/0 exception for UDP/1194."
    }

    precondition {
      condition     = !contains(var.node_enrollment_cidrs, "0.0.0.0/0") || var.allow_public_enrollment
      error_message = "Set allow_public_enrollment=true only after approving a 0.0.0.0/0 exception for TCP/8443."
    }
  }
}
