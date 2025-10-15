variable "cluster_name" {
  
}
variable "subnet_ids" {
  type = list(string)
}
variable "name_suffix" {
  description = "Suffix for naming (a or b)"
  type        = string
}
variable "private_subnet" {
  type = list(string)
}