output "sg_eks_master_id" {
  value = aws_security_group.eks_master.id
}

output "sg_nodes_id" {
  value = aws_security_group.nodes.id
}

output "sg_istio_gw_id" {
  value = aws_security_group.istio_gw.id
}

output "sg_all" {
  value = {
    eks_master = aws_security_group.eks_master.id
    nodes      = aws_security_group.nodes.id
    istio_gw   = aws_security_group.istio_gw.id
  }
}
