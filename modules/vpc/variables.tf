variable "environment" {
  description = "環境名。"
  type        = string

}
variable "region" {
  description = "AWSリージョン。"
  type        = string
}
variable "vpc_id" {
  description = "既存のVPCのID。"
  type        = string
  default     = ""
}

variable "vpc_name" {
    description = "VPCの名前。"
    type        = string
    default     = ""
}

variable "vpc_cidr" {
  description = "VPCのCIDRブロック。"
  type        = string
}

variable "public_subnet_ids" {
  description = "既存のパブリックサブネットのIDリスト。"
  type        = list(string)
  default     = []
}

variable "public_subnet_names" {
    description = "既存のパブリックサブネットの名前リスト。"
    type        = list(string)
    default     = []

}

variable "public_route_table_ids" {
  description = "既存のパブリックルートテーブルのIDリスト。"
  type        = list(string)
  default     = []
}

variable "public_route_table_names" {
    description = "既存のパブリックルートテーブルの名前リスト。"
    type        = list(string)
    default     = []

}

variable "igw_id" {
  description = "既存のインターネットゲートウェイのID。"
  type        = string
  default     = ""
}

variable "igw_name" {
    description = "インターネットゲートウェイの名前。"
    type        = string
    default     = ""
}

variable "public_subnet_cidrs" {
  description = "A list of CIDR blocks for the public subnets"
  type        = list(string)
}

variable "public_subnet_azs" {
    description = "A list of availability zones for the public subnets"
    type        = list(string)
}

variable "public_subnet_map_public_ip_on_launch" {
    description = "A list of boolean values, whether the instances launched in the public subnets should have public IP addresses"
    type        = bool
}

variable "private_subnet_cidrs" {
  description = "新規作成するプライベートサブネットのCIDRブロックとAZ。"
  type        = list(object({
    cidr = string
    az   = string
    name = string
  }))
  default     = []
}

variable "private_route_table_names" {
  description = "新規作成するプライベートルートテーブルの名前。"
        type        = list(string)
        default     = []
}

variable "nat_instance_primary_network_interface_id" {
    description = "NATインスタンスのプライマリネットワークインターフェースのID。"
    type        = string
}