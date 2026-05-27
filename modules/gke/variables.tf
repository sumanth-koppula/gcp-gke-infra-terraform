variable "project_id"    { type = string }
variable "env"           { type = string }
variable "region"        { type = string }
variable "network_id"    { type = string }
variable "gke_subnet_id" { type = string }
variable "node_count"    { 
    type = number  
    default = 2 
    }
variable "zone" {
  description = "GCP zone for zonal GKE cluster"
  type        = string
}