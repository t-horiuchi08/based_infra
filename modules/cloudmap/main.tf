// VPCの取得
data "aws_vpc" "selected" {
  filter {
    name   = "tag:Name"
    values = [var.vpc_name]
  }
}
resource "aws_service_discovery_private_dns_namespace" "my_namespace" {
  name = "${var.environment}.${var.app_name}.internal"
  vpc  = data.aws_vpc.selected.id

  tags = {
    Name = "${var.environment}-${var.app_name}-internal"
  }
}

resource "aws_service_discovery_service" "my_service" {
  name = "${var.environment}-${var.ecs_service_name__app}"
  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.my_namespace.id
    dns_records {
      type = "A"
      ttl  = 60
    }
  }
  health_check_custom_config {
    failure_threshold = 1
  }

  tags = {
    Name = "${var.environment}-${var.ecs_service_name__app}"
  }
}

/**
t-pocket専用
*/
resource "aws_service_discovery_private_dns_namespace" "my_t_pocket_namespace" {
  name = "${var.environment}.${var.t_pocket_app_name}.internal"
  vpc  = data.aws_vpc.selected.id

  tags = {
    Name = "${var.environment}-${var.t_pocket_app_name}-internal"
  }
}

resource "aws_service_discovery_service" "my_t_pocket_service" {
  name = "${var.environment}-${var.ecs_service_name__t_pocket_app}"
  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.my_t_pocket_namespace.id
    dns_records {
      type = "A"
      ttl  = 60
    }
  }
  health_check_custom_config {
    failure_threshold = 1
  }

  tags = {
    Name = "${var.environment}-${var.ecs_service_name__t_pocket_app}"
  }
}
/**
t-hp専用
*/
resource "aws_service_discovery_private_dns_namespace" "my_t_hp_namespace" {
  count = var.environment == "staging" ? 1 : 0
  name = "${var.environment}.${var.t_hp_app_name}.internal"
  vpc  = data.aws_vpc.selected.id

  tags = {
    Name = "${var.environment}-${var.t_hp_app_name}-internal"
  }
}
resource "aws_service_discovery_service" "my_t_hp_service" {
  count = var.environment == "staging" ? 1 : 0
  name = "${var.environment}-t-hp-app-service"
  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.my_t_hp_namespace[0].id
    dns_records {
      type = "A"
      ttl  = 60
    }
  }
  health_check_custom_config {
    failure_threshold = 1
  }

  tags = {
    Name = "${var.environment}-t-hp-app-service"
  }
}