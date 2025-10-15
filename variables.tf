variable "region" {
  type    = string
  default = "us-west-2"
}

variable "environment" {
  description = "Environment name"
  default     = "dev"
}

variable "admin_cidrs" {
  description = "Admin IPs allowed for API/SSH access"
  type        = list(string)
  default     = ["122.177.247.179/32"]
}


variable "vpc_a_cidr" {
  description = "CIDR for VPC A"
  type        = string
  default = "10.1.0.0/16"
}

variable "vpc_b_cidr" {
  description = "CIDR for VPC B"
  type        = string
  default = "10.2.0.0/16"
}
