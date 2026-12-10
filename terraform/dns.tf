resource "aws_route53_record" "lighthouse" {
  count   = var.dns_zone_id != null && var.dns_name != null ? 1 : 0
  zone_id = var.dns_zone_id
  name    = var.dns_name
  type    = "A"
  ttl     = 60
  records = [aws_eip.lighthouse.public_ip]
}
