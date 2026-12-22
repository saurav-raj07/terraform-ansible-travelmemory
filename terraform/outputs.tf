output "web_public_ip" {
  value = aws_instance.web.public_ip
}

output "web_private_ip" {
  value = aws_instance.web.private_ip
}

output "database_private_ip" {
  value = aws_instance.database.private_ip
}

output "application_url" {
  value = "http://${aws_instance.web.public_ip}"
}

output "database_password" {
  value     = var.db_password
  sensitive = true
}

