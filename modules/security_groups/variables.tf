variable "environment" {
  description = "Environment tag"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR"
  type        = string
}

variable "peer_vpc_cidr" {
  description = "Peer VPC CIDR"
  type        = string
}

variable "admin_cidrs" {
  description = "List of CIDRs allowed for admin/API/SSH"
  type        = list(string)
}

variable "name_suffix" {
  description = "Suffix for naming (a or b)"
  type        = string
}