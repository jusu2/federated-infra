# Create VPC
resource "aws_vpc" "task1" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name        = "${var.environment}-vpc"
    Environment = var.environment
    Cluster Name = "task1"
  }
}

# Associate a second vpc cidr block for k8s Pods
resource "aws_vpc_ipv4_cidr_block_association" "isolated_cidr_association" {
  vpc_id     = aws_vpc.task1.id
  cidr_block = var.isolated_cidr
}

# Create Internet Gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name        = "${var.environment}-igw"
    Environment = var.environment
  }
}

# ==========================================
# Subnet
# ==========================================

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.task1.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name        = "${var.environment}-public-subnet"
    Environment = var.environment
  }
}

resource "aws_subnet" "lb_subnet" {
  vpc_id                  = aws_vpc.task1.id
  cidr_block              = var.lb_subnet_cidr
  availability_zone       = "us-east-1a"

  tags = {
    Name        = "${var.environment}-lb-subnet"
    Environment = var.environment
  }
}

resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.task1.id
  cidr_block        = var.private_subnet_cidr
  availability_zone = "us-east-1a"

  tags = {
    Name        = "${var.environment}-private-subnet"
    Environment = var.environment
  }
}

# ==========================================
# ELASTIC IP
# ==========================================

resource "aws_eip" "lb_eip" {
  domain = "vpc"

  tags = {
    Name        = "${var.environment}-lb-eip"
    Environment = var.environment
  }
}

# ==========================================
# NAT GATEWAY
# ==========================================

resource "aws_eip" "nat_eip" {
  domain = "vpc"

  tags = {
    Name        = "${var.environment}-nat-eip"
    Environment = var.environment
  }
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public.id

  tags = {
    Name        = "${var.environment}-nat"
    Environment = var.environment
  }
}

# ==========================================
# ROUTE TABLES & ASSOCIATIONS
# ==========================================

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.task1.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }

  tags = {
    Name        = "${var.environment}-public-rt"
    Environment = var.environment
  }
}

resource "aws_route_table" "lb" {
  vpc_id = aws_vpc.task1.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }

  tags = {
    Name        = "${var.environment}-lb-rt"
    Environment = var.environment
  }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.task1.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }

  tags = {
    Name        = "${var.environment}-private-rt"
    Environment = var.environment
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "lb_subnet" {
  subnet_id      = aws_subnet.lb_subnet.id
  route_table_id = aws_route_table.lb.id
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}

# ==========================================
# NLB
# ==========================================

resource "aws_lb" "nlb" {
  name               = "${var.environment}-nlb"
  internal           = false
  load_balancer_type = "network"

  enable_deletion_protection = false

  subnet_mapping {
    subnet_id     = aws_subnet.lb_subnet.id
    allocation_id = aws_eip.lb_eip.id
  }

  tags = {
    Name        = "${var.environment}-nlb"
    Environment = var.environment
  }
}

resource "aws_lb_target_group" "nlb_tg" {
  name        = "${var.environment}-nlb-tg"
  port        = 80
  protocol    = "TCP"
  vpc_id      = aws_vpc.task1.id
  target_type = "ip"

  health_check {
    port     = "80"
    protocol = "TCP"
    interval = 30
  }

  tags = {
    Name        = "${var.environment}-nlb-tg"
    Environment = var.environment
  }
}

resource "aws_lb_listener" "nlb_listener" {
  load_balancer_arn = aws_lb.nlb.arn
  port              = "80"
  protocol          = "TCP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.nlb_tg.arn
  }
}