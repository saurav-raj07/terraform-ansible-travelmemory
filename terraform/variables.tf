variable "aws_region" {
  description = "AWS region where the stack will be created."
  type        = string
  default     = "ap-southeast-2"
}

variable "project_name" {
  type    = string
  default = "travel-memory"
}

variable "environment" {
  type    = string
  default = "assignment"
}

variable "vpc_cidr" {
  type    = string
  default = "10.20.0.0/16"
}

variable "public_subnet_cidr" {
  type    = string
  default = "10.20.1.0/24"
}

variable "private_subnet_cidr" {
  type    = string
  default = "10.20.2.0/24"
}

variable "availability_zone" {
  type    = string
  default = "ap-southeast-2a"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "key_name" {
  description = "Existing EC2 key pair name."
  type        = string
}

variable "public_key_path" {
  description = "Path to the public key used for the EC2 key pair."
  type        = string
}

variable "admin_cidr" {
  description = "Your public IP in CIDR notation, for example 203.0.113.10/32."
  type        = string
}

variable "db_name" {
  type    = string
  default = "travelmemory"
}

variable "db_username" {
  description = "MongoDB application username."
  type        = string
  default     = "traveladmin"
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "app_repository" {
  type    = string
  default = "https://github.com/UnpredictablePrashant/TravelMemory.git"
}

