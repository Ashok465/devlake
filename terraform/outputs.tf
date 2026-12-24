output "alb_dns_name" {
  value = aws_lb.main.dns_name
}

output "devlake_config_ui_url" {
  description = "DevLake Config UI URL"
  value       = "http://${aws_lb.main.dns_name}"

}

output "ec2_public_ip" {
  value = aws_instance.devlake.public_ip

}