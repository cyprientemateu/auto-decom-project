output "ec2_public_ips" {
  value = [for i in aws_instance.test_instances : i.public_ip]
}

output "rds_endpoint" {
  value = aws_db_instance.test_db.endpoint
}

output "rds_username" {
  value = aws_db_instance.test_db.username
}
