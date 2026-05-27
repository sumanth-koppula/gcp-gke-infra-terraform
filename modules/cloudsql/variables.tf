variable "env"                   { type = string }
variable "region"                { type = string }
variable "network_id"            { type = string }
variable "private_vpc_connection"{ type = string }
variable "db_password"           { 
    type = string  
    sensitive = true 
    }
