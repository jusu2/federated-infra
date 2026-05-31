variable "aws_region" {
  type        = string
  default     = "us-east-1"
}

variable "vault_address" {
  description = "the vault addr"
  type        = string
}


variable "vault_aws_credential" {
  description = "aws credentials path"
  type        = string
  default     = "secret/prod/aws"
}

variable "environment" {
  type        = string
  default     = "prod"
}

variable "vpc_cidr" {
  description = "default cidr for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "isolated_cidr" {
  description = "for k8s pod"
  type        = string
  default     = "10.100.0.0/16"
}

variable "public_subnet_cidr" {
  description = "for some service add cidr"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "for some private like vpc peering/transit/..."
  type        = string
  default     = "10.0.3.0/24"
}

variable "lb_subnet_cidr" {
  description = "create a ip-pool for loadbalance alone"
  type        = string
  default     = "10.0.2.0/24"
}


variable "eks_cluster_version" {
  description = "k8s version"
  type        = string
  default     = "1.32"
}

variable "node_group_desired_size" {
  description = "desired node"
  type        = number
  default     = 2
}

variable "node_group_min_size" {
  description = "min node"
  type        = number
  default     = 1
}

variable "node_group_max_size" {
  description = "max node"
  type        = number
  default     = 5
}

variable "node_group_instance_types" {
  description = "node flavor"
  type        = list(string)
  default     = ["t3.medium"]
}
