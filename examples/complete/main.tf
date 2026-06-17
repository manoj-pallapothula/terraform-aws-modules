provider "aws" {
  region = var.aws_region
}

locals {
  tags = {
    Project     = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

# ── VPC ───────────────────────────────────────────────────────────────────────
module "vpc" {
  source = "../../modules/vpc"

  name                 = var.name
  cidr_block           = "10.0.0.0/16"
  availability_zones   = ["${var.aws_region}a", "${var.aws_region}b"]
  public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
  enable_nat_gateway   = true
  tags                 = local.tags
}

# ── Security Groups ───────────────────────────────────────────────────────────
module "security_groups" {
  source = "../../modules/security_groups"

  name   = var.name
  vpc_id = module.vpc.vpc_id
  tags   = local.tags
}

# ── ALB ───────────────────────────────────────────────────────────────────────
module "alb" {
  source = "../../modules/alb"

  name              = var.name
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  security_group_id = module.security_groups.alb_security_group_id
  target_port       = var.container_port
  health_check_path = "/health"
  tags              = local.tags
}

# ── RDS ───────────────────────────────────────────────────────────────────────
module "rds" {
  source = "../../modules/rds"

  name               = var.name
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  security_group_id  = module.security_groups.rds_security_group_id
  db_name            = "appdb"
  db_username        = "dbadmin"
  db_password        = var.db_password
  instance_class     = "db.t3.micro"
  allocated_storage  = 20
  multi_az           = false
  tags               = local.tags
}

# ── ECS ───────────────────────────────────────────────────────────────────────
module "ecs" {
  source = "../../modules/ecs"

  name               = var.name
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  security_group_id  = module.security_groups.ecs_security_group_id
  target_group_arn   = module.alb.target_group_arn
  container_image    = var.container_image
  container_port     = var.container_port
  container_cpu      = 256
  container_memory   = 512
  desired_count      = 2
  min_capacity       = 1
  max_capacity       = 10

  environment_variables = {
    DB_HOST     = module.rds.db_host
    DB_PORT     = tostring(module.rds.db_port)
    DB_NAME     = module.rds.db_name
    ENVIRONMENT = var.environment
  }

  tags = local.tags
}

# ── CloudWatch ────────────────────────────────────────────────────────────────
module "cloudwatch" {
  source = "../../modules/cloudwatch"

  name                    = var.name
  ecs_cluster_name        = module.ecs.cluster_name
  ecs_service_name        = module.ecs.service_name
  rds_instance_id         = module.rds.db_instance_id
  alb_arn_suffix          = module.alb.alb_arn
  target_group_arn_suffix = module.alb.target_group_arn
  scale_up_policy_arn     = module.ecs.scale_up_policy_arn
  scale_down_policy_arn   = module.ecs.scale_down_policy_arn
  alarm_email             = var.alarm_email
  cpu_high_threshold      = 80
  cpu_low_threshold       = 20
  tags                    = local.tags
}