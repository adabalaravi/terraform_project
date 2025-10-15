provider "aws" {
  region = var.region
}

module "eks_cluster1_vpc" {
  source = "./modules/vpc"

  vpc_name = "eks-cluster1-vpc"
  vpc_cidr = var.vpc_a_cidr
  tags     = { Project = "istio-multi-cluster" }

  public_subnets = {
    pub1 = { cidr = "10.1.1.0/24", az = "us-west-2a" }
    pub2 = { cidr = "10.1.2.0/24", az = "us-west-2b" }
  }

  private_subnets = {
    priv1 = { cidr = "10.1.11.0/24", az = "us-west-2a" }
    priv2 = { cidr = "10.1.12.0/24", az = "us-west-2b" }
  }
}

module "eks_cluster2_vpc" {
  source = "./modules/vpc"

  vpc_name = "eks-cluster2-vpc"
  vpc_cidr = var.vpc_b_cidr
  tags     = { Project = "istio-multi-cluster" }

  public_subnets = {
    pub1 = { cidr = "10.2.1.0/24", az = "us-west-2a" }
    pub2 = { cidr = "10.2.2.0/24", az = "us-west-2b" }
  }

  private_subnets = {
    priv1 = { cidr = "10.2.11.0/24", az = "us-west-2a" }
    priv2 = { cidr = "10.2.12.0/24", az = "us-west-2b" }
  }
}



###############################
# Security Groups for VPC A
###############################
module "sg_vpc_a" {
  source        = "./modules/security_groups"
  environment   = var.environment
  vpc_id        = module.eks_cluster1_vpc.vpc_id
  vpc_cidr      = var.vpc_a_cidr
  peer_vpc_cidr = var.vpc_b_cidr
  admin_cidrs   = var.admin_cidrs
  name_suffix   = "a"
}

###############################
# Security Groups for VPC B
###############################
module "sg_vpc_b" {
  source        = "./modules/security_groups"
  environment   = var.environment
  vpc_id        = module.eks_cluster2_vpc.vpc_id
  vpc_cidr      = var.vpc_b_cidr
  peer_vpc_cidr = var.vpc_a_cidr
  admin_cidrs   = var.admin_cidrs
  name_suffix   = "b"
}

module "cluster1" {
  source        = "./modules/eks"
  cluster_name  = "cluster-a"
  subnet_ids    = concat(module.eks_cluster1_vpc.private_subnet_ids, module.eks_cluster1_vpc.public_subnet_ids)
  name_suffix   = "a"
  private_subnet = module.eks_cluster1_vpc.private_subnet_ids
} 

module "clusterb" {
  source        = "./modules/eks"
  cluster_name  = "cluster-b"
  subnet_ids    = concat(module.eks_cluster2_vpc.private_subnet_ids, module.eks_cluster2_vpc.public_subnet_ids)
  name_suffix   = "b"
  private_subnet = module.eks_cluster2_vpc.private_subnet_ids
}