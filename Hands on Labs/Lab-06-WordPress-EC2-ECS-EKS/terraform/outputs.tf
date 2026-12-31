# =============================================================================
# Outputs. scripts/deploy.sh, check.sh and destroy.sh read these.
# =============================================================================

output "ec2_url" {
  description = "WordPress on EC2, straight from the server"
  value       = "http://${aws_instance.wordpress.public_dns}"
}

output "ecs_url" {
  description = "WordPress on ECS, straight from the load balancer"
  value       = "http://${aws_lb.ecs.dns_name}"
}

output "ec2_https_url" {
  description = "WordPress on EC2 through CloudFront"
  value       = "https://${aws_cloudfront_distribution.this["ec2"].domain_name}"
}

output "ecs_https_url" {
  description = "WordPress on ECS through CloudFront"
  value       = "https://${aws_cloudfront_distribution.this["ecs"].domain_name}"
}

output "eks_https_url" {
  description = "WordPress on EKS through CloudFront (empty until the second apply)"
  value       = try("https://${aws_cloudfront_distribution.this["eks"].domain_name}", "")
}

output "cluster_name" {
  description = "EKS cluster"
  value       = aws_eks_cluster.this.name
}

output "ecs_cluster_name" {
  description = "ECS cluster"
  value       = aws_ecs_cluster.this.name
}

output "db_host" {
  description = "Address of the shared database"
  value       = aws_db_instance.this.address
}

output "db_secret_arn" {
  description = "Secret that holds the database password"
  value       = aws_secretsmanager_secret.this["db"].arn
}

output "admin_secret_arn" {
  description = "Secret that holds the WordPress admin login"
  value       = aws_secretsmanager_secret.this["admin"].arn
}

output "file_system_id" {
  description = "Shared EFS file system"
  value       = aws_efs_file_system.this.id
}

output "access_point_id" {
  description = "EFS access point for wp-content"
  value       = aws_efs_access_point.this.id
}
