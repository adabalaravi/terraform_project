resource "aws_ec2_transit_gateway" "this" {
  description                     = "central-tgw"
  default_route_table_association = "disable"
  default_route_table_propagation = "disable"
  tags = {
    Name    = "central-tgw"
    Project = "istio-multi-cluster"
  }
}

resource "aws_ec2_transit_gateway_route_table" "this" {
  transit_gateway_id = aws_ec2_transit_gateway.this.id
  tags = {
    Name    = "central-tgw-rt"
    Project = "istio-multi-cluster"
  }
}

resource "aws_ec2_transit_gateway_vpc_attachment" "cluster1" {
  transit_gateway_id = aws_ec2_transit_gateway.this.id
  vpc_id             = module.eks_cluster1_vpc.vpc_id
  subnet_ids         = module.eks_cluster1_vpc.private_subnet_ids
  tags = {
    Name    = "tgw-att-eks-cluster1"
    Project = "istio-multi-cluster"
  }
}

resource "aws_ec2_transit_gateway_vpc_attachment" "cluster2" {
  transit_gateway_id = aws_ec2_transit_gateway.this.id
  vpc_id             = module.eks_cluster2_vpc.vpc_id
  subnet_ids         = module.eks_cluster2_vpc.private_subnet_ids
  tags = {
    Name    = "tgw-att-eks-cluster2"
    Project = "istio-multi-cluster"
  }
}

resource "aws_ec2_transit_gateway_route_table_association" "assoc_cluster1" {
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.cluster1.id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.this.id
}

resource "aws_ec2_transit_gateway_route_table_association" "assoc_cluster2" {
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.cluster2.id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.this.id
}

resource "aws_ec2_transit_gateway_route_table_propagation" "prop_cluster1" {
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.cluster1.id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.this.id
}

resource "aws_ec2_transit_gateway_route_table_propagation" "prop_cluster2" {
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.cluster2.id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.this.id
}

resource "aws_route" "cluster1_priv_to_cluster2" {
  for_each               = module.eks_cluster1_vpc.private_route_table_ids
  route_table_id         = each.value
  destination_cidr_block = module.eks_cluster2_vpc.vpc_cidr_block
  transit_gateway_id     = aws_ec2_transit_gateway.this.id
}

resource "aws_route" "cluster2_priv_to_cluster1" {
  for_each               = module.eks_cluster2_vpc.private_route_table_ids
  route_table_id         = each.value
  destination_cidr_block = module.eks_cluster1_vpc.vpc_cidr_block
  transit_gateway_id     = aws_ec2_transit_gateway.this.id
}