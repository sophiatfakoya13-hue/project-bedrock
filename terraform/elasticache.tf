resource "aws_security_group" "bedrock_cache" {
  name        = "bedrock-cache-sg"
  description = "Allow Redis access from the project VPC"
  vpc_id      = aws_vpc.bedrock.id

  ingress {
    description = "Redis access within the VPC"
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "bedrock-cache-sg"
  }
}

resource "aws_elasticache_subnet_group" "bedrock_cache" {
  name        = "bedrock-cache-subnets"
  description = "Private subnets for Project Bedrock Redis"
  subnet_ids  = aws_subnet.private[*].id
}

resource "aws_elasticache_cluster" "bedrock_cart_redis" {
  cluster_id                 = "bedrock-cart-redis"
  engine                     = "redis"
  node_type                  = "cache.t4g.micro"
  num_cache_nodes            = 1
  subnet_group_name          = aws_elasticache_subnet_group.bedrock_cache.name
  security_group_ids         = [aws_security_group.bedrock_cache.id]
  transit_encryption_enabled = false

  tags = {
    Name = "bedrock-cart-redis"
  }
}
