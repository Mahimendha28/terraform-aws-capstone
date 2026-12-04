output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_ids" {
  value = module.vpc.public_subnets
}

output "private_subnet_ids" {
  value = module.vpc.private_subnets
}
output "web_url" {
  value = "http://${aws_instance.web.public_ip}"
}
output "alb_url" {
  value = "http://${aws_lb.web.dns_name}"
}

output "db_endpoint" {
  value = aws_db_instance.db.endpoint
}

output "db_secret_arn" {
  description = "Secrets Manager ARN holding the DB password"
  value       = aws_db_instance.db.master_user_secret[0].secret_arn
}