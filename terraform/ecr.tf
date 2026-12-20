locals {
  ecr_services = [
    "adservice",
    "cartservice",
    "checkoutservice",
    "currencyservice",
    "emailservice",
    "frontend",
    "loadgenerator",
    "paymentservice",
    "productcatalogservice",
    "recommendationservice",
    "shippingservice"
  ]
}

resource "aws_ecr_repository" "bedrock" {
  for_each = toset(local.ecr_services)

  name                 = "project-bedrock/${each.value}"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = "project-bedrock-${each.value}"
  }
}

resource "aws_ecr_lifecycle_policy" "bedrock" {
  for_each = toset(local.ecr_services)

  repository = aws_ecr_repository.bedrock[each.value].name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep only the latest 10 images"

        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = 10
        }

        action = {
          type = "expire"
        }
      }
    ]
  })
}
