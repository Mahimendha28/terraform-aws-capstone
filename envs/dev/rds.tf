# Which subnets RDS may use: the private ones
resource "aws_db_subnet_group" "db" {
  name       = "${local.name}-db-subnets"
  subnet_ids = module.vpc.private_subnets

  tags = local.tags
}

# Security group for the database
resource "aws_security_group" "db" {
  name        = "${local.name}-db-sg"
  description = "Allow MySQL from the web server only"
  vpc_id      = module.vpc.vpc_id

  tags = local.tags
}

resource "aws_vpc_security_group_ingress_rule" "db_from_web" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = aws_security_group.web.id
  from_port                    = 3306
  to_port                      = 3306
  ip_protocol                  = "tcp"
}

# The database
resource "aws_db_instance" "db" {
  identifier = "${local.name}-db"

  engine         = "mysql"
  instance_class = "db.t3.micro"

  allocated_storage = 20
  db_name           = "appdb"
  username          = "admin"

  # AWS creates the password and keeps it in Secrets Manager
  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.db.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false

  # Lab settings: easy to destroy. Not for real production data.
  skip_final_snapshot = true
  deletion_protection = false

  tags = local.tags
}