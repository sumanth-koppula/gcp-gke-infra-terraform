# App workload SA — least privilege for Cloud SQL + GCS
resource "google_service_account" "app_sa" {
  account_id   = "${var.env}-app-sa"
  display_name = "App Workload Service Account"
}

resource "google_project_iam_member" "app_sa_cloudsql" {
  project = var.project_id
  role    = "roles/cloudsql.client"
  member  = "serviceAccount:${google_service_account.app_sa.email}"
}

resource "google_storage_bucket_iam_member" "app_sa_gcs" {
  bucket = var.app_assets_bucket
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.app_sa.email}"
}

# Workload Identity binding — depends on GKE cluster existing
resource "google_service_account_iam_member" "workload_identity_binding" {
  service_account_id = google_service_account.app_sa.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[default/app-ksa]"

  depends_on = [var.gke_cluster_name]
}