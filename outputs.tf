output "RUBY_APP_ENDPOINT" {
    value = "http://${module.ec2.alb_dns_name}"
}