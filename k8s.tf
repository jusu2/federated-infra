# ==========================================
# create EKS Cluster
# ==========================================

locals {
  cluster_name = "${var.environment}-task1-cluster"
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = local.cluster_name
  cluster_version = var.eks_cluster_version

  cluster_endpoint_public_access = true

  vpc_id     = aws_vpc.task1.id
  subnet_ids = [aws_subnet.private.id]

  create_cluster_security_group = true
  create_node_security_group    = true

  eks_managed_node_groups = {
    main = {
      desired_size = var.node_group_desired_size
      min_size     = var.node_group_min_size
      max_size     = var.node_group_max_size

      instance_types = var.node_group_instance_types

      subnet_ids = [aws_subnet.private.id]
    }
  }

  tags = {
    Environment = var.environment
    Terraform   = "true"
  }
}