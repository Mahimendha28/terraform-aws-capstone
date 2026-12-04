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