output "alb_dns" {
  description = "ALB ka DNS name - browser mein isko open karo"
  value       = "http://${aws_lb.alb.dns_name}"
}
