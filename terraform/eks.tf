resource "aws_eks_cluster" "bedrock" {
  name     = "project-bedrock-cluster"
  role_arn = aws_iam_role.eks_cluster.arn
  version  = "1.37"

  upgrade_policy {
    support_type = "STANDARD"
  }

  access_config {
    authentication_mode = "API"
  }

  vpc_config {
    subnet_ids              = aws_subnet.private[*].id
    endpoint_private_access = true
    endpoint_public_access  = true
  }

  enabled_cluster_log_types = [
    "api",
    "audit",
    "authenticator"
  ]

  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy
  ]

  tags = {
    Name = "project-bedrock-cluster"
  }
}

resource "aws_eks_addon" "bedrock" {
  for_each = toset([
    "vpc-cni",
    "coredns",
    "kube-proxy",
    "eks-pod-identity-agent"
  ])

  cluster_name = aws_eks_cluster.bedrock.name
  addon_name   = each.value
}

resource "aws_eks_node_group" "bedrock" {
  cluster_name    = aws_eks_cluster.bedrock.name
  node_group_name = "bedrock-nodes"
  node_role_arn   = aws_iam_role.eks_node.arn
  subnet_ids      = aws_subnet.private[*].id

  instance_types = ["t3.medium"]
  ami_type       = "AL2023_x86_64_STANDARD"

  scaling_config {
    min_size     = 2
    desired_size = 3
    max_size     = 3
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_node_worker,
    aws_iam_role_policy_attachment.eks_node_cni,
    aws_iam_role_policy_attachment.eks_node_registry
  ]

  tags = {
    Name = "bedrock-nodes"
  }
}

resource "aws_eks_pod_identity_association" "bedrock_lbc" {
  cluster_name    = aws_eks_cluster.bedrock.name
  namespace       = "kube-system"
  service_account = "aws-load-balancer-controller"
  role_arn        = aws_iam_role.bedrock_lbc.arn

  depends_on = [
    aws_eks_addon.bedrock
  ]
}