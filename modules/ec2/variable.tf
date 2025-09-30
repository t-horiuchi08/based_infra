variable "environment" {
  type = string
  description = "The environment name"
}
variable "public_subnet_id" {
  type = string
  description = "The ID of the public subnet"
}
variable "nat_instance_sg_id" {
  type = string
  description = "The ID of the NAT instance security group"
}
variable "public_key" {
  type = string
  description = "The public key"
}
variable "nlb_eip_az_a_id" {
    type = string
    description = "The ID of the NLB EIP in AZ A"
}

variable "nlb_eip_az_c_id" {
    type = string
    description = "The ID of the NLB EIP"
}