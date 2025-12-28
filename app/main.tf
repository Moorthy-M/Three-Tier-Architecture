data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket = "s3-moorthy-terraform-state"
    key    = "Network/terraform.tfstate"
    region = "ap-south-1"
  }
}

data "aws_key_pair" "ssh_keys" {
  filter {
    name   = "tag:ssh"
    values = ["bastion"]
  }
}

locals {
  asg_sg_ingress = [
    {
      from_port       = 80
      to_port         = 80
      protocol        = "tcp"
      security_groups = [module.alb.alb_sg_id]
    },
    {
      from_port       = 443
      to_port         = 443
      protocol        = "tcp"
      security_groups = [module.alb.alb_sg_id]
    },
    {
      from_port       = 22
      to_port         = 22
      protocol        = "tcp"
      security_groups = [aws_security_group.bastion_sg.id]
    }
  ]
}

// Apllication Load Balancer
module "alb" {
  source = "git::https://github.com/Moorthy-M/Terraform-Modules.git//alb?ref=alb-v1.release"

  alb_name = var.alb_name
  vpc_id   = data.terraform_remote_state.network.outputs.vpc_id
  subnets  = data.terraform_remote_state.network.outputs.public_subnets

  ingress_rules = var.alb_sg_ingress_rules
  egress_rules  = var.alb_sg_egress_rules

  alb_internal               = var.alb_internal
  enable_deletion_protection = var.enable_deletion_protection

  target_port     = var.alb_target_port
  target_protocol = var.alb_target_protocol
  target_type     = var.alb_target_type

  health_check_path     = var.health_check_path
  health_check_protocol = var.health_check_protocol
  health_check_matcher  = var.health_check_matcher
  health_check_interval = var.health_check_interval
  health_check_timeout  = var.health_check_timeout

  tags = var.tags
}

// Launch Template and Auto Sacling
module "ec2" {
  source = "git::https://github.com/Moorthy-M/Terraform-Modules.git//ec2?ref=ec2-v1.0"

  vpc_id        = data.terraform_remote_state.network.outputs.vpc_id
  ingress_rules = concat(local.asg_sg_ingress, var.asg_sg_ingress_rules)
  egress_rules  = var.asg_sg_egress_rules

  ami_name          = var.ami_name
  ami_image_id      = var.ami_image_id
  ami_instance_type = var.ami_instance_type

  root_device_name = var.ec2_root_device_name
  user_data        = var.ec2_user_data
  ec2_key_name     = data.aws_key_pair.ssh_keys.key_name

  asg_name             = var.asg_name
  asg_desired_capacity = var.asg_desired_capacity
  asg_max_size         = var.asg_max_size
  asg_min_size         = var.asg_min_size
  asg_target_group_arn = module.alb.alb_target_group_arn
  asg_vpc_zones        = data.terraform_remote_state.network.outputs.private_app_subnets

  tags = var.tags

  depends_on = [module.alb]
}

// Bastion Resources
resource "aws_security_group" "bastion_sg" {
  name   = "bastion-sg"
  vpc_id = data.terraform_remote_state.network.outputs.vpc_id

  dynamic "ingress" {
    for_each = var.bastion_sg_ingress_rules
    content {
      from_port       = ingress.value.from_port
      to_port         = ingress.value.to_port
      protocol        = ingress.value.protocol
      cidr_blocks     = ingress.value.cidr_blocks
      security_groups = ingress.value.security_groups
      description     = ingress.value.description
    }
  }

  dynamic "egress" {
    for_each = var.bastion_sg_egress_rules
    content {
      from_port       = egress.value.from_port
      to_port         = egress.value.to_port
      protocol        = egress.value.protocol
      cidr_blocks     = egress.value.cidr_blocks
      security_groups = egress.value.security_groups
      description     = egress.value.description
    }
  }

  tags = merge(var.tags, {
    Name = "SG-Bastion"
  })
}

resource "aws_instance" "bastion_host" {
  ami                    = "ami-02b8269d5e85954ef"
  instance_type          = "t3.micro"
  subnet_id              = data.terraform_remote_state.network.outputs.public_subnets[0]
  vpc_security_group_ids = [aws_security_group.bastion_sg.id]

  associate_public_ip_address = true

  key_name = data.aws_key_pair.ssh_keys.key_name

  tags = merge(var.tags, {
    Name = "Bastion-Host"
  })
}