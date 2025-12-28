output "alb_arn" {
  value = module.alb.alb_arn
}

output "ec2_security_group" {
  value = module.ec2.ec2_sg
}