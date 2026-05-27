output "gke_cluster_name"{
    description = "Name of the GKE cluster"
    value = module.gke.cluster_name
}

output "gke_cluster_endpoint" {
  description = "GKE cluster API endpoint"
  value = module.gke.cluster_endpoint
  sensitive = true
}

output "db_private_ip" {
  description = "private IP of cloud SQL instance"
  value = module.cloudsql.db_private_ip
}

output "db_connection_name" {
  description = "Cloud SQL connection name(cloud SQL Auth proxy)"
  value = module.cloudsql.db_connection_name
}

output "app_assets_bucket" {
  description = "Name of the app assets GCS bucket"
  value = module.gcs.app_assets_name
}

output "backups_bucket"{
    description = "Name of the backups GCS bucket"
    value = module.gcs.backups_name
}

output "app_sa_email" {
    description = "App workload service account email"
    value = module.iam.app_sa_email
}