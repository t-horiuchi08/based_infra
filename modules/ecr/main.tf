resource "aws_ecr_repository" "app_nginx_repo" {
  name = "${var.environment}-${var.ecr_repo_name}-app-nginx"

  image_tag_mutability = "MUTABLE"
  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = "${var.environment}-${var.ecr_repo_name}-app-nginx"
  }
}
resource "aws_ecr_repository" "app_php_repo" {
  name = "${var.environment}-${var.ecr_repo_name}-app-php"

  image_tag_mutability = "MUTABLE"
  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = "${var.environment}-${var.ecr_repo_name}-app-nginx"
  }
}
resource "aws_ecr_repository" "batch_nginx_repo" {
  name = "${var.environment}-${var.ecr_repo_name}-batch-nginx"

  image_tag_mutability = "MUTABLE"
  image_scanning_configuration {
    scan_on_push = true
  }
  tags = {
    Name = "${var.environment}-${var.ecr_repo_name}-batch-nginx"
  }
}
resource "aws_ecr_repository" "batch_php_repo" {
  name = "${var.environment}-${var.ecr_repo_name}-batch-php"
  image_tag_mutability = "MUTABLE"
  image_scanning_configuration {
    scan_on_push = true
  }
  tags = {
    Name = "${var.environment}-${var.ecr_repo_name}-batch-php"
  }
}

# t-pocket用のリポジトリ
resource "aws_ecr_repository" "t_pocket_nginx_repo" {
  name = "${var.environment}-${var.t_pocket_ecr_repo_name}-nginx"
  image_tag_mutability = "MUTABLE"
  image_scanning_configuration {
    scan_on_push = true
  }
  tags = {
    Name = "${var.environment}-${var.t_pocket_ecr_repo_name}-nginx"
  }
}

resource "aws_ecr_repository" "t_pocket_php_repo" {
  name = "${var.environment}-${var.t_pocket_ecr_repo_name}-php"
  image_tag_mutability = "MUTABLE"
  image_scanning_configuration {
    scan_on_push = true
  }
  tags = {
    Name = "${var.environment}-${var.t_pocket_ecr_repo_name}-php"
  }
}


/**
hp対応
*/
// HP PHP用のECR Repository
resource "aws_ecr_repository" "hp_app_php_repo" {
    name = "${var.environment}-hp-app-php"

    image_tag_mutability = "MUTABLE"
    image_scanning_configuration {
        scan_on_push = true
    }

    tags = {
        Name = "${var.environment}-hp-app-php"
    }
}

// HP Nginx用のECR Repository
resource "aws_ecr_repository" "hp_app_nginx_repo" {
    name = "${var.environment}-hp-app-nginx"

    image_tag_mutability = "MUTABLE"
    image_scanning_configuration {
        scan_on_push = true
    }

    tags = {
        Name = "${var.environment}-hp-app-nginx"
    }
}