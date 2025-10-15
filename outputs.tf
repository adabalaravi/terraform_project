output "cluster1_vpc_id" {
  value = module.eks_cluster1_vpc.vpc_id
}

output "cluster2_vpc_id" {
  value = module.eks_cluster2_vpc.vpc_id
}

output "cluster1_private_subnets" {
  value = module.eks_cluster1_vpc.private_subnet_ids
}

output "cluster2_private_subnets" {
  value = module.eks_cluster2_vpc.private_subnet_ids
}

###############################
# Outputs
###############################
output "vpc_a_security_groups" {
  value = module.sg_vpc_a
}

output "vpc_b_security_groups" {
  value = module.sg_vpc_b
}