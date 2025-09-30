resource "aws_alb" "application_load_balancer" {
  name = "${var.environment}-${var.ecs_app_alb_name}-alb"
  internal = false
  load_balancer_type = "application"
  security_groups = [var.alb_security_group_id]
  subnets = var.public_subnets # パブリックサブネットを参照
  tags = {
    Name = "${var.environment}-${var.ecs_app_alb_name}-alb"
  }
}
resource "aws_alb_target_group" "https_target_group" {
  name     = "${var.environment}-${var.ecs_app_alb_name}-https-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id
  target_type = "ip"

  health_check {
    enabled             = true
    interval            = 30
    path                = "/healthcheck"
    port                = "traffic-port"
    protocol            = "HTTP"
    healthy_threshold   = 3
    unhealthy_threshold = 3
  }
  tags = {
    Name = "${var.environment}-${var.ecs_app_alb_name}-https-tg"
  }
}

# t-pocket用のターゲットグループ
resource "aws_alb_target_group" "t_pocket_target_group" {
  name     = "${var.environment}-t-pocket-https-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id
  target_type = "ip"

  health_check {
    enabled             = true
    interval            = 30
    path                = "/healthcheck"
    port                = "traffic-port"
    protocol            = "HTTP"
    healthy_threshold   = 3
    unhealthy_threshold = 3
  }
  tags = {
    Name = "${var.environment}-t-pocket-https-tg"
  }
}

resource "aws_alb_listener" "http_listener" {
  load_balancer_arn = aws_alb.application_load_balancer.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}
// 管理側のACM証明書を取得
data "aws_acm_certificate" "admin_certificate" {
  domain   = "admin.${var.t_sample_domain_name}"
  statuses = ["ISSUED"]
}
// 顧客側のACM証明書を取得
data "aws_acm_certificate" "app_certificate" {
  domain   = var.t_sample_domain_name
  statuses = ["ISSUED"]
}
// 管理側APIのACM証明書を取得
data "aws_acm_certificate" "admin_api_certificate" {
  domain   = "admin.api.${var.t_sample_domain_name}"
  statuses = ["ISSUED"]
}
// 顧客側APIのACM証明書を取得
data "aws_acm_certificate" "app_api_certificate" {
  domain   = "api.${var.t_sample_domain_name}"
  statuses = ["ISSUED"]
}
resource "aws_alb_listener" "https_listener" {
  load_balancer_arn = aws_alb.application_load_balancer.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn   = data.aws_acm_certificate.app_certificate.arn

  default_action {
    type             = "forward"
    target_group_arn = aws_alb_target_group.https_target_group.arn
  }
}
// 管理側のListener証明書を設定
resource "aws_lb_listener_certificate" "admin_certificate" {
  listener_arn    = aws_alb_listener.https_listener.arn
  certificate_arn = data.aws_acm_certificate.admin_certificate.arn
}
// 顧客側APIのListener証明書を設定
resource "aws_lb_listener_certificate" "app_api_certificate" {
  listener_arn    = aws_alb_listener.https_listener.arn
  certificate_arn = data.aws_acm_certificate.app_api_certificate.arn
}
// 管理側APIのListener証明書を設定
resource "aws_lb_listener_certificate" "admin_api_certificate" {
  listener_arn    = aws_alb_listener.https_listener.arn
  certificate_arn = data.aws_acm_certificate.admin_api_certificate.arn
}
# t-pocketドメイン用の証明書参照
# ACMモジュールではステージング環境のみ証明書が作成される設定なので合わせる
data "aws_acm_certificate" "t_pocket_certificate" {
  domain   = var.t_pocket_domain_name
  statuses = ["ISSUED"]
  most_recent = true
}

# t-pocket用Listener証明書を設定
resource "aws_lb_listener_certificate" "t_pocket_certificate" {
  listener_arn  = aws_alb_listener.https_listener.arn
  certificate_arn = data.aws_acm_certificate.t_pocket_certificate.arn
}

# t-pocket用リスナールール
resource "aws_alb_listener_rule" "t_pocket_rule" {
  listener_arn = aws_alb_listener.https_listener.arn
  priority     = 20

  condition {
    host_header {
      values = [var.t_pocket_domain_name, "*.${var.t_pocket_domain_name}"]
    }
  }

  action {
    type             = "forward"
    target_group_arn = aws_alb_target_group.t_pocket_target_group.arn
  }
}

# 7/13 追記
// Elastic IPの設定
resource "aws_eip" "nlb_eip_az-a" {
  count = var.environment == "staging" ? 1 : 0
  tags = {
    Name = "${var.environment}-${var.ecs_batch_nlb_name}-nlb-a-eip"
  }
}
// Elastic IPの設定
resource "aws_eip" "nlb_eip_az-c" {
  count = var.environment == "staging" ? 1 : 0
  tags = {
    Name = "${var.environment}-${var.ecs_batch_nlb_name}-nlb-c-eip"
  }
}

/**
t-hp用
*/
// t-hp用ALBの作成
resource "aws_alb" "t_hp_front_alb" {
  count = var.environment == "staging" ? 1 : 0
  name = "${var.environment}-t-hp-front-alb"
  internal = false
  load_balancer_type = "application"
  security_groups = [var.t_hp_front_alb_security_group_id]
  subnets = var.public_subnets # パブリックサブネットを参照
  tags = {
    Name = "${var.environment}-t-hp-front-alb"
  }
}
// t-hp用ターゲットグループの作成
resource "aws_alb_target_group" "t_hp_front_target_group" {
  count = var.environment == "staging" ? 1 : 0
  name     = "${var.environment}-t-hp-front-https-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id
  target_type = "ip"

  health_check {
    enabled             = true
    interval            = 30
    path                = "/healthcheck"
    port                = "traffic-port"
    protocol            = "HTTP"
    healthy_threshold   = 3
    unhealthy_threshold = 3
  }
  tags = {
    Name = "${var.environment}-t-hp-front-https-tg"
  }
}

// t-hp front用のhttp_listerを作成
resource "aws_alb_listener" "t_hp_front_http_listener" {
  count = var.environment == "staging" ? 1 : 0
  load_balancer_arn = aws_alb.t_hp_front_alb[0].arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"
    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
  tags = {
    Name = "${var.environment}-t-hp-front-http-listener"
  }
}

// t-hp front用のhttps_listerを作成
resource "aws_alb_listener" "t_hp_front_https_listener" {
  count = var.environment == "staging" ? 1 : 0
  load_balancer_arn = aws_alb.t_hp_front_alb[0].arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn = var.t_hp_front_acm_certificate_arn

  default_action {
    type = "forward"
    target_group_arn = aws_alb_target_group.t_hp_front_target_group[0].arn
  }
  tags = {
    Name = "${var.environment}-t-hp-front-https-listener"
  }
}

// t-hp admin用のalbの作成
resource "aws_alb" "t_hp_admin_alb" {
  count = var.environment == "staging" ? 1 : 0
  name = "${var.environment}-t-hp-admin-alb"
  internal = false
  load_balancer_type = "application"
  security_groups = [var.t_hp_admin_alb_security_group_id]
  subnets = var.public_subnets # パブリックサブネットを参照
  tags = {
    Name = "${var.environment}-t-hp-admin-alb"
  }
}
// t-hp admin用のターゲットグループ
resource "aws_alb_target_group" "t_hp_admin_target_group" {
  count = var.environment == "staging" ? 1 : 0
  name     = "${var.environment}-t-hp-admin-https-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id
  target_type = "ip"

  health_check {
    enabled             = true
    interval            = 30
    path                = "/healthcheck"
    port                = "traffic-port"
    protocol            = "HTTP"
    healthy_threshold   = 3
    unhealthy_threshold = 3
  }
  tags = {
    Name = "${var.environment}-t-hp-admin-https-tg"
  }
}
// t-hp admin用のhttp_listenerを作成
resource "aws_alb_listener" "t_hp_admin_http_listener" {
  count = var.environment == "staging" ? 1 : 0
  load_balancer_arn = aws_alb.t_hp_admin_alb[0].arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
  tags = {
    Name = "${var.environment}-t-hp-admin-http-listener"
  }
}
// t-hp admin用のhttps_listenerを作成
resource "aws_alb_listener" "t_hp_admin_https_listener" {
  count = var.environment == "staging" ? 1 : 0
  load_balancer_arn = aws_alb.t_hp_admin_alb[0].arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn = var.t_hp_admin_acm_certificate_arn

  default_action {
    type = "forward"
    target_group_arn = aws_alb_target_group.t_hp_admin_target_group[0].arn
  }
  tags = {
    Name = "${var.environment}-t-hp-admin-https-listener"
  }
}




