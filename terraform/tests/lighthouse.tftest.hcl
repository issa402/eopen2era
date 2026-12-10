mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "111122223333"
    }
  }

  mock_data "aws_availability_zones" {
    defaults = {
      names = ["us-east-1a"]
    }
  }

  mock_data "aws_partition" {
    defaults = {
      partition = "aws"
    }
  }

  mock_data "aws_ami" {
    defaults = {
      id       = "ami-0123456789abcdef0"
      owner_id = "111122223333"
      product_codes = [
        {
          product_code_id   = "opengear-test-product"
          product_code_type = "marketplace"
        }
      ]
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"sts:AssumeRole\",\"Principal\":{\"Service\":\"example.amazonaws.com\"}}]}"
    }
  }
}

variables {
  target_account_id                   = "111122223333"
  aws_region                          = "us-east-1"
  availability_zone                   = "us-east-1a"
  lighthouse_ami_id                   = "ami-0123456789abcdef0"
  lighthouse_ami_owner_id             = "111122223333"
  lighthouse_marketplace_product_code = "opengear-test-product"
  instance_type                       = "m5.xlarge"
  root_volume_size_gib                = 60
  existing_key_name                   = "opengear-lighthouse-test"
  vpc_cidr                            = "10.200.0.0/24"
  public_subnet_cidr                  = "10.200.0.0/26"
  admin_https_cidrs                   = ["198.51.100.10/32"]
  node_vpn_cidrs                      = ["198.51.100.0/24"]
  enable_vpc_flow_logs                = false
  enable_backup                       = false
}

run "baseline_configuration_plans" {
  command = plan

  assert {
    condition     = aws_instance.lighthouse.metadata_options[0].http_tokens == "required"
    error_message = "The instance must require IMDSv2 tokens."
  }

  assert {
    condition     = aws_instance.lighthouse.root_block_device[0].encrypted
    error_message = "The Lighthouse root volume must be encrypted."
  }

  assert {
    condition     = aws_eip.lighthouse.domain == "vpc"
    error_message = "Lighthouse must use a stable VPC Elastic IP."
  }
}

run "full_feature_configuration_plans" {
  command = plan

  variables {
    enable_vpc_flow_logs    = true
    enable_backup           = true
    alarm_email             = "alerts@example.com"
    enable_enrollment_8443  = true
    node_enrollment_cidrs   = ["198.51.100.0/24"]
    enable_remote_ip_access = true
    remote_ip_access_cidrs  = ["198.51.100.0/24"]
    dns_zone_id             = "Z0123456789EXAMPLE"
    dns_name                = "lighthouse.example.com"
  }

  assert {
    condition     = length(aws_backup_plan.lighthouse) == 1
    error_message = "Backup resources must be planned when backup is enabled."
  }

  assert {
    condition     = length(aws_flow_log.lighthouse) == 1
    error_message = "Flow logs must be planned when VPC Flow Logs are enabled."
  }
}

run "reject_world_open_admin_https" {
  command = plan

  variables {
    admin_https_cidrs = ["0.0.0.0/0"]
  }

  expect_failures = [var.admin_https_cidrs]
}

run "reject_world_open_ssh" {
  command = plan

  variables {
    admin_ssh_cidrs = ["0.0.0.0/0"]
  }

  expect_failures = [var.admin_ssh_cidrs]
}

run "reject_subnet_outside_vpc" {
  command = plan

  variables {
    public_subnet_cidr = "10.251.0.0/26"
  }

  expect_failures = [aws_vpc.lighthouse]
}

run "require_sources_when_enrollment_is_enabled" {
  command = plan

  variables {
    enable_enrollment_8443 = true
    node_enrollment_cidrs  = []
  }

  expect_failures = [terraform_data.input_validation]
}

run "reject_unacknowledged_public_node_vpn" {
  command = plan

  variables {
    node_vpn_cidrs = ["0.0.0.0/0"]
  }

  expect_failures = [terraform_data.input_validation]
}

run "reject_unacknowledged_public_enrollment" {
  command = plan

  variables {
    enable_enrollment_8443 = true
    node_enrollment_cidrs  = ["0.0.0.0/0"]
  }

  expect_failures = [terraform_data.input_validation]
}

run "require_exactly_one_key_input" {
  command = plan

  variables {
    existing_key_name = null
    ssh_public_key    = null
  }

  expect_failures = [terraform_data.input_validation]
}

run "require_paired_dns_inputs" {
  command = plan

  variables {
    dns_zone_id = "Z0123456789EXAMPLE"
    dns_name    = null
  }

  expect_failures = [terraform_data.input_validation]
}

run "require_remote_ip_sources_when_enabled" {
  command = plan

  variables {
    enable_remote_ip_access = true
    remote_ip_access_cidrs  = []
  }

  expect_failures = [terraform_data.input_validation]
}
