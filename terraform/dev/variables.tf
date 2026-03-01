variable "machine_type" { default = "e2-micro" } 
variable "disk_size"    { default = 30 }         
variable "vpc_name"     { default = "vpc-temp" }
variable "subnet_name"  { default = "subnet-temp" }
variable "cidr_block"   { default = "10.0.0.0/28" }
variable "project_id" {}

# Novas definições para os EUA
variable "region" {
  default = "us-central1"
}

variable "zone" {
  default = "us-central1-a"
}