# terraform-aws-modules

Reusable Terraform modules for AWS. Six modules — VPC, security groups, ALB, RDS, ECS, CloudWatch — each with clean variable interfaces and outputs. Wire them together or use them individually.

Validated with `terraform plan`: 41 resources, 0 errors.

---

## Background

I got tired of copy-pasting the same VPC and ECS configs across projects. Most public Terraform examples are either too simple to actually use in production or buried inside a massive framework with 200 variables. These modules sit in the middle — opinionated enough to be useful, flexible enough to not get in your way.

Each module has three files: `main.tf` for resources, `variables.tf` for inputs, `outputs.tf` for what it exposes to other modules. That's it.

---

## Modules

### `modules/vpc`

VPC with public and private subnets across two AZs. Internet gateway for the public tier, NAT gateway so private subnets can reach the internet without being directly exposed. Route tables wired up correctly.

The public/private split matters. Your load balancer lives in public subnets. Your containers and database live in private subnets. Nothing in private is reachable from the internet — only from within the VPC.

```hcl
module "vpc" {
  source = "./modules/vpc"

  name                 = "myapp"
  cidr_block           = "10.0.0.0/16"
  availability_zones   = ["us-east-1a", "us-east-1b"]
  public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
}
```

**Outputs:** `vpc_id`, `public_subnet_ids`, `private_subnet_ids`, `nat_gateway_id`

---

### `modules/security_groups`

Three security groups with layered access:
- ALB accepts HTTP/HTTPS from `0.0.0.0/0`
- ECS only accepts traffic from the ALB security group
- RDS only accepts port 5432 from the ECS security group

Nothing talks directly to your database except your application. Nothing talks directly to your containers except the load balancer.

```hcl
module "security_groups" {
  source = "./modules/security_groups"

  name   = "myapp"
  vpc_id = module.vpc.vpc_id
}
```

**Outputs:** `alb_security_group_id`, `ecs_security_group_id`, `rds_security_group_id`

---

### `modules/alb`

Application Load Balancer in the public subnets. Target group with configurable health check path and thresholds. HTTP listener on port 80 forwarding to the target group. `lifecycle { create_before_destroy }` on the target group so deployments don't cause downtime.

```hcl
module "alb" {
  source = "./modules/alb"

  name              = "myapp"
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  security_group_id = module.security_groups.alb_security_group_id
  target_port       = 8080
  health_check_path = "/health"
}
```

**Outputs:** `alb_dns_name`, `target_group_arn`, `http_listener_arn`

---

### `modules/rds`

PostgreSQL RDS on Fargate in private subnets. DB subnet group across both AZs, custom parameter group with connection logging enabled, gp3 storage with autoscaling up to 100GB, Performance Insights on by default. Multi-AZ is a toggle — off for dev, on for prod.

```hcl
module "rds" {
  source = "./modules/rds"

  name               = "myapp"
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  security_group_id  = module.security_groups.rds_security_group_id
  db_password        = var.db_password
  instance_class     = "db.t3.micro"
  multi_az           = false
}
```

**Outputs:** `db_endpoint`, `db_host`, `db_port`, `db_name`

---

### `modules/ecs`

ECS Fargate cluster with a service that keeps N tasks running. Task definition with configurable image, CPU, memory, and environment variables. Container logs go to CloudWatch. Deployment circuit breaker enabled — if a new deployment fails health checks, ECS rolls back automatically.

Auto scaling via Application Auto Scaling. Scale up when CPU hits 70%, scale down when it drops below 30%. Cooldown periods configured to avoid flapping.

```hcl
module "ecs" {
  source = "./modules/ecs"

  name               = "myapp"
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  security_group_id  = module.security_groups.ecs_security_group_id
  target_group_arn   = module.alb.target_group_arn
  container_image    = "myapp:latest"
  container_port     = 8080
  desired_count      = 2
  min_capacity       = 1
  max_capacity       = 10
}
```

**Outputs:** `cluster_name`, `service_name`, `task_definition_arn`, `scale_up_policy_arn`, `scale_down_policy_arn`

---

### `modules/cloudwatch`

Seven alarms. ECS CPU high triggers scale up, ECS CPU low triggers scale down. ECS memory high, RDS CPU high, RDS storage low, ALB 5xx errors, ALB p99 latency above 1 second. All publish to an SNS topic — subscribe your email or Slack webhook.

```hcl
module "cloudwatch" {
  source = "./modules/cloudwatch"

  name                    = "myapp"
  ecs_cluster_name        = module.ecs.cluster_name
  ecs_service_name        = module.ecs.service_name
  rds_instance_id         = module.rds.db_instance_id
  alb_arn_suffix          = module.alb.alb_arn
  target_group_arn_suffix = module.alb.target_group_arn
  scale_up_policy_arn     = module.ecs.scale_up_policy_arn
  scale_down_policy_arn   = module.ecs.scale_down_policy_arn
  alarm_email             = "your@email.com"
}
```

**Outputs:** `sns_topic_arn`, all alarm ARNs

---

## Complete example

The `examples/complete` directory wires all six modules together. It's the fastest way to see how the outputs of one module feed into the inputs of the next.

```bash
cd examples/complete
terraform init
terraform plan
terraform apply
```

After apply, `terraform output alb_dns_name` gives you the URL to your application.

---

## Requirements

| Tool | Version |
|------|---------|
| Terraform | >= 1.5.0 |
| AWS Provider | ~> 5.0 |
| AWS CLI | configured |

---

## Layout

terraform-aws-modules/

├── modules/

│   ├── vpc/

│   ├── security_groups/

│   ├── alb/

│   ├── rds/

│   ├── ecs/

│   └── cloudwatch/

└── examples/

└── complete/

---
**Manoj Kumar Pallapothula** — [LinkedIn](https://linkedin.com/in/manojkumarpallapothula) 