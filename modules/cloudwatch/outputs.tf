output "sns_topic_arn" {
  description = "ARN of the SNS alarm topic"
  value       = aws_sns_topic.alarms.arn
}

output "sns_topic_name" {
  description = "Name of the SNS alarm topic"
  value       = aws_sns_topic.alarms.name
}

output "ecs_cpu_high_alarm_arn" {
  description = "ARN of the ECS CPU high alarm"
  value       = aws_cloudwatch_metric_alarm.ecs_cpu_high.arn
}

output "ecs_cpu_low_alarm_arn" {
  description = "ARN of the ECS CPU low alarm"
  value       = aws_cloudwatch_metric_alarm.ecs_cpu_low.arn
}

output "ecs_memory_high_alarm_arn" {
  description = "ARN of the ECS memory high alarm"
  value       = aws_cloudwatch_metric_alarm.ecs_memory_high.arn
}

output "rds_cpu_high_alarm_arn" {
  description = "ARN of the RDS CPU high alarm"
  value       = aws_cloudwatch_metric_alarm.rds_cpu_high.arn
}

output "rds_storage_low_alarm_arn" {
  description = "ARN of the RDS storage low alarm"
  value       = aws_cloudwatch_metric_alarm.rds_storage_low.arn
}

output "alb_5xx_alarm_arn" {
  description = "ARN of the ALB 5xx error alarm"
  value       = aws_cloudwatch_metric_alarm.alb_5xx.arn
}

output "alb_latency_alarm_arn" {
  description = "ARN of the ALB latency alarm"
  value       = aws_cloudwatch_metric_alarm.alb_latency.arn
}