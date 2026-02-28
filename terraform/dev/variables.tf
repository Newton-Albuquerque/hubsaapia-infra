variable "machine_type" { default = "e2-micro" } # Para validação Free Tier
variable "disk_size"    { default = 30 }         # Limite da camada gratuita
variable "vpc_name"     { default = "vpc-temp" }
variable "subnet_name"  { default = "subnet-temp" }
variable "cidr_block"   { default = "10.0.0.0/28" }