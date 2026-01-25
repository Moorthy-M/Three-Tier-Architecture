data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket = "s3-moorthy-terraform-state"
    key    = "Network/terraform.tfstate"
    region = "ap-south-1"
  }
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

//IAM - Roles and Policies

module "ecs_role" {
  source = "git::https://github.com/Moorthy-M/Terraform-Modules.git//iam/role?ref=iam-v1"

  create_role = var.create_role
  tags        = var.tags
}

module "ecs_policy" {
  source = "git::https://github.com/Moorthy-M/Terraform-Modules.git//iam/policy?ref=iam-v1"

  create_policy = var.create_policy
  tags          = var.tags
}

//ECS 
resource "aws_ecs_cluster" "cluster" {
  name = var.cluster_name

  depends_on = [module.alb]

  tags = merge(var.tags, {
    Name = "${var.cluster_name}-cluster"
  })
}

module "main_service" {

  source = "git::https://github.com/Moorthy-M/Terraform-Modules.git//ecs?ref=ecs-v1"

  cluster_id = aws_ecs_cluster.cluster.id

  task_definition_family = var.task_definition_family
  task_definition_cpu    = var.task_definition_cpu
  task_definition_memory = var.task_definition_memory

  execution_role_arn = module.ecs_role.role_name_arns["executionrole"]
  task_role_arn      = module.ecs_role.role_name_arns["taskrole"]

  container_definitions = var.container_definitions

  service_name          = var.service_name
  service_desired_count = var.service_desired_count
  service_launch_type   = var.service_launch_type

  service_target_group_arn = module.alb.alb_target_group_arn
  service_container_name   = var.service_container_name
  service_container_port   = var.service_container_port

  service_subnets         = data.terraform_remote_state.network.outputs.private_app_subnets
  service_security_groups = [module.alb.alb_sg_id]

  tags = var.tags

  depends_on = [aws_ecs_cluster.cluster, module.ecs_role]
}