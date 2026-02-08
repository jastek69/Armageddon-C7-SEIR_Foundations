output "db_secret_arn" {
  value = aws_secretsmanager_secret.db_secret.arn
}

output "db_endpoint" {
  value = aws_rds_cluster.taaops_rds_cluster.endpoint
}

output "db_cluster_id" {
  value = aws_rds_cluster_instance.taaops_rds_cluster_instances.*.id
}

output "ec2_instance_profile_name" {
  value = aws_iam_instance_profile.taaops_ec2_instance_profile.name
}

output "ec2_instance_profile_arn" {
  value = aws_iam_instance_profile.taaops_ec2_instance_profile.arn
}

output "ec2_role_name" {
  value = aws_iam_role.taaops_ec2_role.name
}

output "ec2_role_arn" {
  value = aws_iam_role.taaops_ec2_role.arn
}

output "secrets_manager_db_secret_name" {
  value = aws_secretsmanager_secret.db_secret.name
}

output "secrets_manager_db_secret_arn" {
  value = aws_secretsmanager_secret.db_secret.arn
}

output "secrets_manager_db_secret_version_id" {
  value = aws_secretsmanager_secret_version.db_secret_version.version_id
}

output "alb_target_group_arn" {
  value       = aws_lb_target_group.taaops_lb_tg80.arn
  description = "ALB target group ARN."
}

output "cloudwatch_alarms_topic_arn" {
  value       = aws_sns_topic.cloudwatch_alarms.arn
  description = "SNS topic ARN for CloudWatch alarms."
}

output "vpc_id" {
  value       = aws_vpc.taaops_vpc01.id
  description = "VPC ID."
}

output "rds_security_group_name" {
  value       = aws_security_group.taaops_rds_sg.name
  description = "RDS security group name."
}

output "rds_db_instance_id" {
  value       = try(aws_rds_cluster_instance.taaops_rds_cluster_instances[0].id, null)
  description = "First RDS cluster instance ID."
}

output "cloudfront_distribution_id" {
  value = aws_cloudfront_distribution.galactus_cf01.id
}

output "cloudfront_distribution_domain_name" {
  value = aws_cloudfront_distribution.galactus_cf01.domain_name
}

output "app_subdomain" {
  value       = var.app_subdomain
  description = "App hostname prefix."
}

output "app_domain" {
  value       = "${var.app_subdomain}.${var.domain_name}"
  description = "App fully qualified domain name."
}

output "origin_region" {
  value       = data.aws_region.current.name
  description = "Origin region (used for gates)."
}

output "domain_name" {
  value       = var.domain_name
  description = "Apex domain name."
}

output "route53_zone_id" {
  value       = data.aws_route53_zone.main-taaops.zone_id
  description = "Route53 hosted zone ID for the apex domain."
}

output "cloudfront_acm_cert_arn" {
  value       = var.cloudfront_acm_cert_arn
  description = "CloudFront viewer certificate ARN (us-east-1)."
}

output "waf_web_acl_arn" {
  value       = aws_wafv2_web_acl.taaops_cf_waf01.arn
  description = "CloudFront WAF Web ACL ARN."
}

output "cloudfront_waf_id" {
  value       = aws_wafv2_web_acl.taaops_cf_waf01.id
  description = "CloudFront WAF Web ACL ID."
}

output "log_bucket" {
  value       = aws_s3_bucket.alb_logs.bucket
  description = "ALB logs bucket (used for gates)."
}

output "cloudfront_logs_bucket" {
  value       = aws_s3_bucket.cloudfront_logs.bucket
  description = "CloudFront standard logs bucket."
}

output "origin_sg_id" {
  value       = aws_security_group.taaops_alb01_sg443.id
  description = "Origin/ALB security group ID."
}
