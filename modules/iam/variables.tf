variable "project_id"       { type = string }
variable "env"              { type = string }
variable "gke_sa_email"     { type = string }
variable "app_assets_bucket"{ type = string }
variable "gke_cluster_name" {
  description = "GKE cluster name — ensures Workload Identity pool exists before binding"
  type        = string
}