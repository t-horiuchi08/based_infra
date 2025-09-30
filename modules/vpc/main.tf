// 既存のVPCを参照する
resource "aws_vpc" "selected" {
  cidr_block = var.vpc_cidr
  enable_dns_support = true   # 追加: DNSサポートを有効化
  enable_dns_hostnames = true
  count = var.vpc_id != "" ? 1 : 0 # VPC IDが指定されている場合のみリソースを作成
  tags = {
    Name = var.vpc_name
  }
}

// 既存のパブリックサブネットを参照するためのリソースブロック
resource "aws_subnet" "public" {
  count = length(var.public_subnet_ids)
  vpc_id = aws_vpc.selected[0].id
  cidr_block = var.public_subnet_cidrs[count.index]
  availability_zone = var.public_subnet_azs[count.index]
  map_public_ip_on_launch = var.public_subnet_map_public_ip_on_launch

  tags = {
    Name = var.public_subnet_names[count.index]
  }
}

// 既存のインターネットゲートウェイを参照するためのリソースブロック
resource "aws_internet_gateway" "selected" {
  count = var.igw_id != "" ? 1 : 0 # インターネットゲートウェイIDが指定されている場合のみリソースを作成
  vpc_id = aws_vpc.selected[0].id
  tags = {
    Name = var.igw_name
  }
}

// 既存のパブリックルートテーブルを参照するためのリソースブロック
resource "aws_route_table" "public" {
  count = length(var.public_route_table_ids)
  vpc_id = aws_vpc.selected[0].id
  tags = {
    Name = var.public_route_table_names[count.index]
  }
}

// 既存パブリックサブネットとルートテーブルの関連付けを明示
resource "aws_route_table_association" "public" {
  count = length(var.public_subnet_ids)
  subnet_id = var.public_subnet_ids[count.index]
  route_table_id = aws_route_table.public[0].id
}

// 新規プライベートサブネットを作成するためのリソースブロック
resource "aws_subnet" "private" {
  count = length(var.private_subnet_cidrs)
  vpc_id            = aws_vpc.selected[0].id
  cidr_block        = var.private_subnet_cidrs[count.index].cidr
  availability_zone = var.private_subnet_cidrs[count.index].az

  tags = {
    Name = var.private_subnet_cidrs[count.index].name
    }
}
// プライベートルートテーブルを作成
resource "aws_route_table" "private" {
  count = length(var.private_subnet_cidrs)
  vpc_id = aws_vpc.selected[0].id

  tags = {
    Name = var.private_route_table_names[count.index]
  }
}
// プライベートサブネットにNATインスタンスをルーティング
resource "aws_route" "nat_route_az_a" {
  route_table_id         = aws_route_table.private[0].id
  destination_cidr_block = "0.0.0.0/0"
  network_interface_id   = var.nat_instance_primary_network_interface_id
}
resource "aws_route" "nat_route_az_c" {
  route_table_id         = aws_route_table.private[1].id
  destination_cidr_block = "0.0.0.0/0"
  network_interface_id   = var.nat_instance_primary_network_interface_id
}

// プライベートサブネットとルートテーブルの関連付け
resource "aws_route_table_association" "private" {
  count = length(var.private_subnet_cidrs)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}

resource "aws_vpc_endpoint" "ssm" {
  vpc_id       = aws_vpc.selected[0].id
  service_name = "com.amazonaws.${var.region}.ssm"
  vpc_endpoint_type = "Interface"
  subnet_ids = aws_subnet.private[*].id
  security_group_ids = [data.aws_security_group.vpc_endpoint.id]
  private_dns_enabled = true
  tags = {
    Name = "${var.environment}-ssm-endpoint"
  }
}

resource "aws_vpc_endpoint" "ssmmessages" {
  vpc_id             = aws_vpc.selected[0].id
  service_name       = "com.amazonaws.${var.region}.ssmmessages"
  vpc_endpoint_type  = "Interface"
  subnet_ids         = aws_subnet.private[*].id
  security_group_ids = [data.aws_security_group.vpc_endpoint.id]
  private_dns_enabled = true
  tags = {
    Name = "${var.environment}-ssmmessages-endpoint"
  }
}

// VPCエンドポイント用のセキュリティグループを取得
data "aws_security_group" "vpc_endpoint" {
filter {
  name   = "tag:Name"
  values = ["${var.environment}-vpc-endpoint-sg"]
}
}
// S3エンドポイントを作成
resource "aws_vpc_endpoint" "s3" {
  vpc_id       = aws_vpc.selected[0].id
  service_name = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = aws_route_table.private[*].id
  tags = {
    Name = "${var.environment}-s3-endpoint"
  }
}
resource "aws_vpc_endpoint" "clowdwatch_logs" {
  vpc_id       = aws_vpc.selected[0].id
  service_name = "com.amazonaws.${var.region}.logs"
  vpc_endpoint_type = "Interface"
  subnet_ids = [aws_subnet.private[0].id]
  security_group_ids = [data.aws_security_group.vpc_endpoint.id]
  private_dns_enabled = true
  tags = {
    Name = "${var.environment}-cloudwatch-logs-endpoint"
  }
}
// ECRエンドポイントを作成
resource "aws_vpc_endpoint" "ecr" {
  vpc_id       = aws_vpc.selected[0].id
  service_name = "com.amazonaws.${var.region}.ecr.api"
  vpc_endpoint_type = "Interface"
  subnet_ids = aws_subnet.private[*].id
  security_group_ids = [data.aws_security_group.vpc_endpoint.id]
  private_dns_enabled = true
  tags = {
    Name = "${var.environment}-ecr-endpoint"
  }
}
// ECR Dockerエンドポイントを作成
resource "aws_vpc_endpoint" "ecr_dkr" {
  vpc_id       = aws_vpc.selected[0].id
  service_name = "com.amazonaws.${var.region}.ecr.dkr"
  vpc_endpoint_type = "Interface"
  subnet_ids = aws_subnet.private[*].id
  security_group_ids = [data.aws_security_group.vpc_endpoint.id]
  private_dns_enabled = true
  tags = {
      Name = "${var.environment}-ecr-dkr-endpoint"
  }
}
resource "aws_vpc_endpoint" "secrets_manager" {
  vpc_id       = aws_vpc.selected[0].id
  service_name = "com.amazonaws.${var.region}.secretsmanager"
  vpc_endpoint_type = "Interface"
  subnet_ids = aws_subnet.private[*].id
  security_group_ids = [data.aws_security_group.vpc_endpoint.id]
  private_dns_enabled = true
  tags = {
    Name = "${var.environment}-secrets-manager-endpoint"
  }
}
// SES VPCエンドポイント
resource "aws_vpc_endpoint" "ses" {
  vpc_id             = aws_vpc.selected[0].id
  service_name       = "com.amazonaws.${var.region}.email-smtp"
  vpc_endpoint_type  = "Interface"
  subnet_ids         = aws_subnet.private[*].id
  security_group_ids = [data.aws_security_group.vpc_endpoint.id]
  private_dns_enabled = true
  tags = {
    Name = "${var.environment}-ses-endpoint"
  }
}
// SQS VPCエンドポイント
resource "aws_vpc_endpoint" "sqs" {
  vpc_id             = aws_vpc.selected[0].id
  service_name       = "com.amazonaws.${var.region}.sqs"
  vpc_endpoint_type  = "Interface"
  subnet_ids         = aws_subnet.private[*].id
  security_group_ids = [data.aws_security_group.vpc_endpoint.id]
  private_dns_enabled = true
  tags = {
    Name = "${var.environment}-sqs-endpoint"
  }
}

