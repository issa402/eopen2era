variable "target_account_id" {
  description = "Approved twelve-digit AWS account ID. This guard prevents accidental deployment to the wrong account."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.target_account_id))
    error_message = "target_account_id must be a 12-digit AWS account ID."
  }
}

variable "aws_region" {
  description = "Approved AWS Region containing the subscribed Marketplace AMI."
  type        = string
}

variable "availability_zone" {
  description = "Optional AZ override. Defaults to the first available AZ in aws_region."
  type        = string
  default     = null
}

variable "name" {
  description = "Name prefix for Lighthouse resources."
  type        = string
  default     = "opengear-lighthouse"
}

variable "environment" {
  description = "Environment tag."
  type        = string
  default     = "prod"
}

variable "repository_name" {
  description = "Repository or stack name recorded in tags."
  type        = string
  default     = "eopen2era"
}

variable "vpc_cidr" {
  description = "IPAM-approved CIDR for the dedicated management VPC."
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0)) && !can(regex(":", var.vpc_cidr))
    error_message = "vpc_cidr must be valid IPv4 CIDR notation."
  }
}

variable "public_subnet_cidr" {
  description = "IPAM-approved public subnet CIDR contained by vpc_cidr."
  type        = string

  validation {
    condition     = can(cidrhost(var.public_subnet_cidr, 0)) && !can(regex(":", var.public_subnet_cidr))
    error_message = "public_subnet_cidr must be valid IPv4 CIDR notation."
  }
}

variable "lighthouse_ami_id" {
  description = "Pinned vendor-approved Opengear Lighthouse AMI ID for aws_region."
  type        = string

  validation {
    condition     = can(regex("^ami-[0-9a-fA-F]+$", var.lighthouse_ami_id))
    error_message = "lighthouse_ami_id must look like ami-0123456789abcdef0."
  }
}

variable "lighthouse_ami_owner_id" {
  description = "Approved AWS account ID that owns the selected Opengear Marketplace AMI. Obtain it with the AMI evidence."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.lighthouse_ami_owner_id))
    error_message = "lighthouse_ami_owner_id must be a 12-digit AWS account ID."
  }
}

variable "lighthouse_marketplace_product_code" {
  description = "Approved AWS Marketplace product code present on the selected Opengear AMI."
  type        = string

  validation {
    condition     = length(trimspace(var.lighthouse_marketplace_product_code)) > 0
    error_message = "lighthouse_marketplace_product_code cannot be empty."
  }
}

variable "instance_type" {
  description = "Vendor-approved EC2 size. The example is not a sizing decision."
  type        = string
}

variable "root_volume_size_gib" {
  description = "Encrypted gp3 root size. Verify the selected AMI minimum and capacity requirements."
  type        = number
  validation {
    condition     = var.root_volume_size_gib >= 53
    error_message = "root_volume_size_gib must be at least 53 GiB for this reference stack."
  }
}

variable "existing_key_name" {
  description = "Existing EC2 key-pair name. Set this or ssh_public_key, never both."
  type        = string
  default     = null
}

variable "ssh_public_key" {
  description = "Optional OpenSSH public key. Never place a private key in Terraform."
  type        = string
  default     = null
  sensitive   = true
}

variable "admin_https_cidrs" {
  description = "Trusted IPv4 sources allowed to reach TCP/443. 0.0.0.0/0 is prohibited."
  type        = set(string)

  validation {
    condition = (
      length(var.admin_https_cidrs) > 0 &&
      !contains(var.admin_https_cidrs, "0.0.0.0/0") &&
      alltrue([for cidr in var.admin_https_cidrs : can(cidrhost(cidr, 0)) && !can(regex(":", cidr))])
    )
    error_message = "Provide valid, restricted admin HTTPS CIDRs; 0.0.0.0/0 is prohibited."
  }
}

variable "admin_ssh_cidrs" {
  description = "Trusted IPv4 sources allowed to reach TCP/22. Empty disables SSH ingress."
  type        = set(string)
  default     = []

  validation {
    condition = (
      !contains(var.admin_ssh_cidrs, "0.0.0.0/0") &&
      alltrue([for cidr in var.admin_ssh_cidrs : can(cidrhost(cidr, 0)) && !can(regex(":", cidr))])
    )
    error_message = "Provide valid, restricted SSH CIDRs; 0.0.0.0/0 is prohibited."
  }
}

variable "node_vpn_cidrs" {
  description = "IPv4 sources allowed to establish the node VPN on UDP/1194. Broad access requires written approval."
  type        = set(string)

  validation {
    condition = (
      length(var.node_vpn_cidrs) > 0 &&
      alltrue([for cidr in var.node_vpn_cidrs : can(cidrhost(cidr, 0)) && !can(regex(":", cidr))])
    )
    error_message = "Provide at least one valid node VPN CIDR."
  }
}

variable "allow_public_node_vpn" {
  description = "Explicit acknowledgement that UDP/1194 may use 0.0.0.0/0 under an approved exception."
  type        = bool
  default     = false
}

variable "enable_enrollment_8443" {
  description = "Expose the optional enrollment-only REST endpoint on TCP/8443. It must also be enabled in Lighthouse."
  type        = bool
  default     = false
}

variable "node_enrollment_cidrs" {
  description = "Approved IPv4 sources for TCP/8443. Required when enrollment 8443 is enabled."
  type        = set(string)
  default     = []

  validation {
    condition     = alltrue([for cidr in var.node_enrollment_cidrs : can(cidrhost(cidr, 0)) && !can(regex(":", cidr))])
    error_message = "Every node enrollment source must be valid IPv4 CIDR notation."
  }
}

variable "allow_public_enrollment" {
  description = "Explicit acknowledgement that TCP/8443 may use 0.0.0.0/0 under an approved exception."
  type        = bool
  default     = false
}

variable "enable_remote_ip_access" {
  description = "Open UDP/8194 for optional Opengear Remote IP Access."
  type        = bool
  default     = false
}

variable "remote_ip_access_cidrs" {
  description = "Approved IPv4 sources for UDP/8194."
  type        = set(string)
  default     = []

  validation {
    condition     = alltrue([for cidr in var.remote_ip_access_cidrs : can(cidrhost(cidr, 0)) && !can(regex(":", cidr))])
    error_message = "Every Remote IP Access source must be valid IPv4 CIDR notation."
  }
}

variable "dns_zone_id" {
  description = "Optional Route 53 public hosted-zone ID. Set with dns_name."
  type        = string
  default     = null
}

variable "dns_name" {
  description = "Optional stable public FQDN. Set with dns_zone_id."
  type        = string
  default     = null
}

variable "existing_kms_key_arn" {
  description = "Optional approved KMS key ARN for EBS and AWS Backup."
  type        = string
  default     = null
}

variable "enable_vpc_flow_logs" {
  description = "Create VPC Flow Logs in CloudWatch Logs."
  type        = bool
  default     = true
}

variable "flow_log_retention_days" {
  description = "CloudWatch retention for VPC Flow Logs."
  type        = number
  default     = 90
}

variable "enable_backup" {
  description = "Create daily AWS Backup recovery points. This does not replace a Lighthouse application backup."
  type        = bool
  default     = true
}

variable "backup_retention_days" {
  description = "AWS Backup recovery-point retention."
  type        = number
  default     = 35
}

variable "alarm_email" {
  description = "Optional email endpoint for SNS alarms. The recipient must confirm the subscription."
  type        = string
  default     = null
}

variable "cpu_alarm_threshold" {
  description = "CPU percentage that triggers the high-CPU alarm."
  type        = number
  default     = 80
}

variable "tags" {
  description = "Additional organization-required tags."
  type        = map(string)
  default     = {}
}
