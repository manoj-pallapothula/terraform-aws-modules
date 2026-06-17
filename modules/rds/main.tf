# ── DB Subnet Group ───────────────────────────────────────────────────────────
# Tells RDS which private subnets to use — needs 2+ AZs for high availability
resource "aws_db_subnet_group" "main" {
  name        = "${var.name}-db-subnet-group"
  subnet_ids  = var.private_subnet_ids
  description = "Subnet group for ${var.name} RDS instance"

  tags = merge(var.tags, {
    Name = "${var.name}-db-subnet-group"
  })
}

# ── DB Parameter Group ────────────────────────────────────────────────────────
# PostgreSQL configuration — connection limits, logging, performance settings
resource "aws_db_parameter_group" "main" {
  name        = "${var.name}-db-params"
  family      = "postgres15"
  description = "Parameter group for ${var.name} PostgreSQL"

  parameter {
    name  = "log_connections"
    value = "1"
  }

  parameter {
    name  = "log_disconnections"
    value = "1"
  }

  parameter {
    name  = "log_duration"
    value = "1"
  }

  parameter {
    name  = "max_connections"
    value = "100"
  }

  tags = merge(var.tags, {
    Name = "${var.name}-db-params"
  })
}

# ── RDS Instance ──────────────────────────────────────────────────────────────
resource "aws_db_instance" "main" {
  identifier = "${var.name}-db"

  # Engine
  engine               = "postgres"
  engine_version       = var.engine_version
  instance_class       = var.instance_class

  # Storage
  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = "gp3"
  storage_encrypted     = true

  # Database
  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  # Network
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [var.security_group_id]
  publicly_accessible    = false
  port                   = 5432

  # High availability
  multi_az = var.multi_az

  # Backups
  backup_retention_period = var.backup_retention_days
  backup_window           = "03:00-04:00"
  maintenance_window      = "Mon:04:00-Mon:05:00"

  # Configuration
  parameter_group_name = aws_db_parameter_group.main.name
  deletion_protection  = var.deletion_protection
  skip_final_snapshot  = true

  # Performance Insights
  performance_insights_enabled = true

  tags = merge(var.tags, {
    Name = "${var.name}-db"
  })
}