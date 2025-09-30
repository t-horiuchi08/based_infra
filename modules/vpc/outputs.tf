output "vpc_id" {
  description = "VPCのID。"
  value       = aws_vpc.selected[0].id
}

output "public_subnet_ids" {
  description = "パブリックサブネットのIDリスト。"
  value       = aws_subnet.public.*.id
}

output "private_subnet_ids" {
  description = "プライベートサブネットのIDリスト。"
  value       = aws_subnet.private.*.id
}
output "public_subnet_names" {
  description = "パブリックサブネットの名前リスト。"
  value       = aws_subnet.public[*].tags.Name
}

output "internet_gateway_id" {
  description = "インターネットゲートウェイのID。"
  value = length(aws_internet_gateway.selected) > 0 ? aws_internet_gateway.selected[0].id : ""
}

output "public_route_table_ids" {
  description = "パブリックルートテーブルのIDリスト。"
  value       = aws_route_table.public[*].id
}
output "public_route_table_names" {
  description = "パブリックルートテーブルの名前リスト。"
  value       = aws_route_table.public[*].tags.Name
}
output "vpc_cidr" {
  description = "The CIDR block of the VPC"
  value       = aws_vpc.selected[0].cidr_block
}

output "public_subnet_azs" {
  description = "The availability zones of the public subnets"
  value = aws_subnet.public.*.availability_zone
}

output "public_subnet_map_public_ip_on_launch" {
  description = "Whether to map public IP on launch for the public subnets"
  value       = aws_subnet.public.*.map_public_ip_on_launch
}

output "public_subnet_cidrs" {
    description = "The CIDR blocks of the public subnets"
    value       = aws_subnet.public.*.cidr_block
}

output "private_subnet_cidrs" {
  value = aws_subnet.private[*].cidr_block
}
