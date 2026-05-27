variable "project_id" {
  description = "GCP project id"
  type= string
}

variable "region" {
  description = "GCP region to deploy resources"
  type = string
  default = "asia-south1"
}

variable "env" {
  description = "Environment name(dev, stagging, prod)"
  type = string
  default = "dev"
}

variable "gke_node_count" {
  description = "Number nodes in GKE node pool"
  type = number
  default = 2
}

variable "db_password" {
  description = "password for Cloud SQL app user"
  type = string
  sensitive = true
}

variable "zone" {
  description = "GCP zone for zonal GKE cluster"
  type        = string
  default     = "asia-south1-a"
}