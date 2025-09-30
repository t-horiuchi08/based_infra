// VPCの取得
data "aws_vpc" "selected" {
  filter {
    name   = "tag:Name"
    values = [var.vpc_name]
  }
}
// alb用のセキュリティグループを作成する
resource "aws_security_group" "alb_security_group" {
  name = "${var.environment}-${var.alb_name}-sg"
  vpc_id = data.aws_vpc.selected.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.environment}-${var.alb_name}-sg"
  }
}
// ecs用アプリケーションのセキュリティグループを作成する
resource "aws_security_group" "ecs_app_security_group" {
  name = "${var.environment}-${var.ecs_app_sg_name}-sg"
  vpc_id = data.aws_vpc.selected.id

  ingress {
    from_port       = tonumber(var.ecs_container_port__nginx)
    to_port         = tonumber(var.ecs_container_port__nginx)
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_security_group.id]
  }
  ingress {
    from_port       = tonumber(var.ecs_container_port__php_build)
    to_port         = tonumber(var.ecs_container_port__php_build)
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_security_group.id]
  }
  ingress {
    from_port       = tonumber(var.ecs_container_port__php_fpm)
    to_port         = tonumber(var.ecs_container_port__php_fpm)
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_security_group.id]
  }
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.environment}-${var.ecs_app_sg_name}-sg"
  }
}
// ecs用バッチ用のNLBのセキュリティグループを作成する
resource "aws_security_group" "nlb_security_group" {
  name   = "${var.environment}-${var.ecs_batch_sg_name}-nlb-sg"
  vpc_id = data.aws_vpc.selected.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.environment}-${var.ecs_batch_sg_name}-nlb-sg"
  }
}

// ecs用バッチ用のセキュリティグループを作成する
resource "aws_security_group" "ecs_batch_security_group" {
  name   = "${var.environment}-${var.ecs_batch_sg_name}-sg"
  vpc_id = data.aws_vpc.selected.id

  ingress {
    from_port       = tonumber(var.ecs_container_port__nginx)
    to_port         = tonumber(var.ecs_container_port__nginx)
    protocol        = "tcp"
    security_groups = [aws_security_group.nlb_security_group.id]
  }
  ingress {
    from_port       = tonumber(var.ecs_container_port__php_build)
    to_port         = tonumber(var.ecs_container_port__php_build)
    protocol        = "tcp"
    security_groups = [aws_security_group.nlb_security_group.id]
  }
  ingress {
    from_port       = tonumber(var.ecs_container_port__php_fpm)
    to_port         = tonumber(var.ecs_container_port__php_fpm)
    protocol        = "tcp"
    security_groups = [aws_security_group.nlb_security_group.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.environment}-${var.ecs_batch_sg_name}-sg"
  }
}

resource "aws_security_group" "rds_security_group" {
  name = "${var.environment}-${var.rds_name}-sg"
  vpc_id = data.aws_vpc.selected.id

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    security_groups = [
      aws_security_group.ecs_app_security_group.id
    ]
  }
  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    security_groups = [
      aws_security_group.ecs_batch_security_group.id
    ]
  }
  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    security_groups = [
      aws_security_group.t_hp_admin_ecs_security_group.id
    ]
  }
  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    security_groups = [
      aws_security_group.t_hp_front_ecs_security_group.id
    ]
  }
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.environment}-${var.rds_name}-sg"
  }
}
// vpcエンドポイント用のセキュリティグループを作成する
resource "aws_security_group" "vpc_endpoint" {
  name = "${var.environment}-vpc-endpoint-sg"
  vpc_id = data.aws_vpc.selected.id

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    security_groups = [
      aws_security_group.ecs_app_security_group.id,
      aws_security_group.ecs_batch_security_group.id,
      aws_security_group.t_hp_front_ecs_security_group.id,
      aws_security_group.t_hp_admin_ecs_security_group.id
    ]
  }
  ingress {
    from_port   = 587
    to_port     = 587
    protocol    = "tcp"
    security_groups = [
      aws_security_group.ecs_app_security_group.id,
      aws_security_group.ecs_batch_security_group.id,
      aws_security_group.t_hp_front_ecs_security_group.id,
      aws_security_group.t_hp_admin_ecs_security_group.id
    ]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.environment}-vpc-endpoint-sg"
  }
}

// NATインスタンス用のセキュリティグループを作成する
resource "aws_security_group" "nat_instance_sg" {
  name   = "${var.environment}-nat-instance-sg"
  vpc_id = data.aws_vpc.selected.id

  ingress {
    from_port = 80
    to_port = 80
    protocol = "tcp"
    cidr_blocks = var.private_subnet_cidrs
  }
  ingress {
    from_port = 443
    to_port = 443
    protocol = "tcp"
    cidr_blocks = var.private_subnet_cidrs
  }
  egress {
    from_port = 80
    to_port   = 80
    protocol  = "TCP"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port = 443
    to_port   = 443
    protocol  = "TCP"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.environment}-nat-instance-sg"
  }
}
/**
t-hp用
*/
// t-hp front用のALBのセキュリティグループを作成する
resource "aws_security_group" "t_hp_front_alb_security_group" {
  name = "${var.environment}-t-hp-front-alb-sg"
  vpc_id = data.aws_vpc.selected.id

  ingress {
    from_port = 80
    to_port = 80
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port = 443
    to_port = 443
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.environment}-t-hp-front-alb-sg"
  }
}

// t-hp admin用のALBのセキュリティグループを作成する
resource "aws_security_group" "t_hp_admin_alb_security_group" {
  name = "${var.environment}-t-hp-admin-alb-sg"
  vpc_id = data.aws_vpc.selected.id

  ingress {
    from_port = 80
    to_port = 80
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port = 443
    to_port = 443
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.environment}-t-hp-admin-alb-sg"
  }
}

// t-hp front用のecsのセキュリティグループを作成する
resource "aws_security_group" "t_hp_front_ecs_security_group" {
  vpc_id = data.aws_vpc.selected.id
  name = "${var.environment}-t-hp-front-ecs-sg"
  ingress {
    from_port = tonumber(var.ecs_container_port__nginx)
    to_port = tonumber(var.ecs_container_port__nginx)
    protocol = "tcp"
    security_groups = [aws_security_group.t_hp_front_alb_security_group.id]
  }
  ingress {
    from_port = tonumber(var.ecs_container_port__php_build)
    to_port = tonumber(var.ecs_container_port__php_build)
    protocol = "tcp"
    security_groups = [aws_security_group.t_hp_front_alb_security_group.id]
  }
  ingress {
    from_port = tonumber(var.ecs_container_port__php_fpm)
    to_port = tonumber(var.ecs_container_port__php_fpm)
    protocol = "tcp"
    security_groups = [aws_security_group.t_hp_front_alb_security_group.id]
  }
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.environment}-t-hp-front-ecs-sg"
  }
}

// t-hp admin用のecsのセキュリティグループを作成する
resource "aws_security_group" "t_hp_admin_ecs_security_group" {
  vpc_id = data.aws_vpc.selected.id
  name = "${var.environment}-t-hp-admin-ecs-sg"
  ingress {
    from_port = tonumber(var.ecs_container_port__nginx)
    to_port = tonumber(var.ecs_container_port__nginx)
    protocol = "tcp"
    security_groups = [aws_security_group.t_hp_admin_alb_security_group.id]
  }
  ingress {
    from_port = tonumber(var.ecs_container_port__php_build)
    to_port = tonumber(var.ecs_container_port__php_build)
    protocol = "tcp"
    security_groups = [aws_security_group.t_hp_admin_alb_security_group.id]
  }
  ingress {
    from_port = tonumber(var.ecs_container_port__php_fpm)
    to_port = tonumber(var.ecs_container_port__php_fpm)
    protocol = "tcp"
    security_groups = [aws_security_group.t_hp_admin_alb_security_group.id]
  }
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.environment}-t-hp-admin-ecs-sg"
  }
}

// ElastiCache Redis用のセキュリティグループを作成する
resource "aws_security_group" "redis_security_group" {
  name   = "${var.environment}-redis-sg"
  vpc_id = data.aws_vpc.selected.id

  ingress {
    from_port       = 6379
    to_port         = 6379
    protocol        = "tcp"
    security_groups = [
      aws_security_group.ecs_app_security_group.id,
      aws_security_group.t_hp_front_ecs_security_group.id,
      aws_security_group.t_hp_admin_ecs_security_group.id
    ]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.environment}-redis-sg"
  }
}