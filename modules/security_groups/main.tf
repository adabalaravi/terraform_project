locals {
  istio_ports = [15012, 15017, 15443, 15090]
}

##############################
# SG: EKS Master (Control Plane)
##############################
resource "aws_security_group" "eks_master" {
  name        = "sg_eks-master-${var.name_suffix}"
  description = "EKS control plane access"
  vpc_id      = var.vpc_id

  ingress {
    description = "Kubernetes API (443) from admin IPs"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = var.admin_cidrs
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "SG-EKS-MASTER-${upper(var.name_suffix)}"
    Environment = var.environment
  }
}

##############################
# SG: EKS Nodes
##############################
resource "aws_security_group" "nodes" {
  name        = "sg_nodes-${var.name_suffix}"
  description = "EKS nodes internal communication"
  vpc_id      = var.vpc_id

  ingress {
    description = "Node to Node traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    self        = true
  }

  ingress {
    description = "SSH access (optional)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.admin_cidrs
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "SG-NODES-${upper(var.name_suffix)}"
    Environment = var.environment
  }
}

##############################
# SG: Istio East-West Gateway
##############################
resource "aws_security_group" "istio_gw" {
  name        = "sg_istio-ew-gw-${var.name_suffix}"
  description = "Istio east-west gateway SG"
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = local.istio_ports
    content {
      description = "Istio port ${ingress.value} from peer VPC"
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = [var.peer_vpc_cidr]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "SG-ISTIO-EW-GW-${upper(var.name_suffix)}"
    Environment = var.environment
  }
}
