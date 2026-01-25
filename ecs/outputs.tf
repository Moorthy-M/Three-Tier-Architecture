output "cluster_id" {
  value = aws_ecs_cluster.cluster.id
}

output "task_definition_arn" {
  value = module.main_service.task_definition_arn
}

output "service_name" {
  value = module.main_service.service_name
}

output "service_arn" {
  value = module.main_service.service_arn
}

output "role_name_arns" {
  value = module.ecs_role.role_name_arns
}