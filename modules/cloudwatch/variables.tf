variable "name" {
  description = "Name prefix for all resources"
  type        = string
}

variable "ecs_cluster_name" {
  description = "Name of the ECS cluster to monitor"
  type        = string
}

variable "ecs_service_name" {
  description = "Name of the ECS service to monitor"
  type        = string
}

variable "rds_instance_id" {
  description = "ID of the RDS instance to monitor"
  type        = string
}

variable "alb_arn_suffix" {
  description = "ARN suffix of the ALB for CloudWatch metrics"
  type        = string
}

variable "target_group_arn_suffix" {
  description = "ARN suffix of the target group"
  type        = string
}

variable "scale_up_policy_arn" {
  description = "ARN of the ECS scale up policy"
  type        = string
}

variable "scale_down_policy_arn" {
  description = "ARN of the ECS scale down policy"
  type        = string
}

variable "alarm_email" {
  description = "Email address to send alarm notifications"
  type        = string
  default     = ""
}

variable "cpu_high_threshold" {
  description = "CPU % that triggers scale up alarm"
  type        = number
  default     = 80
}

variable "cpu_low_threshold" {
  description = "CPU % that triggers scale down alarm"
  type        = number
  default     = 20
}

variable "rds_cpu_threshold" {
  description = "RDS CPU % that triggers alarm"
  type        = number
  default     = 80
}

variable "alb_5xx_threshold" {
  description = "ALB 5xx error count that triggers alarm"
  type        = number
  default     = 10
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}