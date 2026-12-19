output "region" {
  description = "AWS deployment region"
  value       = var.region
}

output "cluster_name" {
  description = "Project Bedrock EKS cluster name"
  value       = aws_eks_cluster.bedrock.name
}

output "cluster_endpoint" {
  description = "Project Bedrock EKS cluster endpoint"
  value       = aws_eks_cluster.bedrock.endpoint
}

output "vpc_id" {
  description = "Project Bedrock VPC ID"
  value       = aws_vpc.bedrock.id
}

output "ecr_repository_prefix" {
  description = "Common registry prefix for the Project Bedrock ECR repositories"
  value       = join("/", slice(split("/", aws_ecr_repository.bedrock["frontend"].repository_url), 0, 2))
}

output "redis_endpoint" {
  description = "Redis cache endpoint for the cart service"
  value       = aws_elasticache_cluster.bedrock_cart_redis.cache_nodes[0].address
}

output "redis_secret_name" {
  description = "Secrets Manager name containing the Redis connection string"
  value       = aws_secretsmanager_secret.cart_redis.name
}

output "github_actions_role_arn" {
  description = "IAM role ARN used by GitHub Actions"
  value       = aws_iam_role.bedrock_github_actions.arn
}