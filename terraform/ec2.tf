data "aws_ami" "lighthouse" {
  most_recent = false
  owners      = [var.lighthouse_ami_owner_id]

  filter {
    name   = "image-id"
    values = [var.lighthouse_ami_id]
  }

  lifecycle {
    postcondition {
      condition     = self.owner_id == var.lighthouse_ami_owner_id
      error_message = "The resolved AMI is not owned by the approved owner ID."
    }

    postcondition {
      condition = anytrue([
        for product_code in self.product_codes :
        product_code.product_code_id == var.lighthouse_marketplace_product_code
      ])
      error_message = "The resolved AMI does not contain the approved Opengear Marketplace product code."
    }
  }
}

resource "aws_key_pair" "lighthouse" {
  count      = var.existing_key_name == null && var.ssh_public_key != null ? 1 : 0
  key_name   = "${var.name}-admin"
  public_key = var.ssh_public_key
  tags       = { Name = "${var.name}-admin" }
}

resource "aws_instance" "lighthouse" {
  ami                         = data.aws_ami.lighthouse.id
  instance_type               = var.instance_type
  availability_zone           = local.availability_zone
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.lighthouse.id]
  key_name                    = local.key_name
  associate_public_ip_address = false
  monitoring                  = true

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "disabled"
  }

  root_block_device {
    encrypted   = true
    kms_key_id  = local.kms_key_arn
    volume_type = "gp3"
    volume_size = var.root_volume_size_gib
  }

  lifecycle {
    # Remove only through an approved decommission or replacement procedure.
    prevent_destroy = true
  }

  tags = {
    Name         = var.name
    Backup       = var.enable_backup ? "daily" : "disabled"
    DataClass    = "PrivilegedManagement"
    ServiceOwner = "Infrastructure Operations"
  }

  depends_on = [aws_route_table_association.public]
}

resource "aws_eip" "lighthouse" {
  domain = "vpc"
  tags   = { Name = "${var.name}-eip" }
}

resource "aws_eip_association" "lighthouse" {
  allocation_id = aws_eip.lighthouse.id
  instance_id   = aws_instance.lighthouse.id
}
