output "aws_account_id" {
  value       = data.aws_caller_identity.current.account_id
  description = "Account in which the stack was deployed."
}

output "vpc_id" {
  value = aws_vpc.lighthouse.id
}

output "public_subnet_id" {
  value = aws_subnet.public.id
}

output "security_group_id" {
  value = aws_security_group.lighthouse.id
}

output "instance_id" {
  value = aws_instance.lighthouse.id
}

output "elastic_ip" {
  value = aws_eip.lighthouse.public_ip
}

output "lighthouse_url" {
  value = var.dns_name == null ? "https://${aws_eip.lighthouse.public_ip}" : "https://${var.dns_name}"
}

output "node_vpn_endpoint" {
  value       = var.dns_name == null ? aws_eip.lighthouse.public_ip : var.dns_name
  description = "Stable address to configure as the external network address after initialization."
}

output "kms_key_arn" {
  value = local.kms_key_arn
}
