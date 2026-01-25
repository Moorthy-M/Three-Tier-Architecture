//Tags
variable "tags" {
  type = map(string)
}

//Application Load Balancer
variable "alb_name" {
  type = string
}

variable "alb_internal" {
  type    = bool
  default = false
}

variable "enable_deletion_protection" {
  type    = bool
  default = true
}

variable "alb_sg_ingress_rules" {
  type = list(object(
    {
      from_port       = number
      to_port         = number
      protocol        = string
      cidr_blocks     = optional(list(string), [])
      security_groups = optional(list(string), [])
      description     = optional(string, "")
    }
  ))
}

variable "alb_sg_egress_rules" {
  type = list(object(
    {
      from_port       = number
      to_port         = number
      protocol        = string
      cidr_blocks     = optional(list(string), [])
      security_groups = optional(list(string), [])
      description     = optional(string, "")
    }
  ))
}

variable "alb_target_port" {
  type = number
}

variable "alb_target_protocol" {
  type = string
}

variable "alb_target_type" {
  type = string
}

variable "health_check_path" {
  type = string
}

variable "health_check_protocol" {
  type = string
}

variable "health_check_matcher" {
  type = string
}

variable "health_check_interval" {
  type = number
}

variable "health_check_timeout" {
  type = number
}

//IAM - Role
variable "create_role" {
  type = map(object({

    trust = object({
      type        = string
      identifiers = list(string)
    })

    managed_policy    = optional(list(string), [])
    permission_policy = optional(list(string), [])
  }))
}

//IAM - Policy
variable "create_policy" {
  type = map(object({
    sid       = optional(string, null)
    effect    = optional(string, "Allow")
    actions   = list(string)
    resources = list(string)
  }))
}

// Cluster
variable "cluster_name" {
  type    = string
  default = "default"
}

//Task Definition
variable "task_definition_family" {
  type = string
}

variable "task_definition_cpu" {
  type = string
}

variable "task_definition_memory" {
  type = string
}

variable "container_definitions" {
  type = list(any)
}

//Service
variable "service_name" {
  type = string
}

variable "service_launch_type" {
  type = string
}

variable "service_desired_count" {
  type = number
}

variable "service_container_name" {
  type = string
}

variable "service_container_port" {
  type = number
}

variable "service_subnets" {
  type = list(string)
}

variable "service_security_groups" {
  type = list(string)
}

