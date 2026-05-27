resource "google_service_account" "gke_sa" {
  account_id   = "${var.env}-gke-sa"
  display_name = "GKE Node Pool Service Account"
}

# Grant roles to GKE SA BEFORE cluster creation
resource "google_project_iam_member" "gke_sa_roles" {
  for_each = toset([
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
    "roles/monitoring.viewer",
    "roles/storage.objectViewer",
    "roles/artifactregistry.reader",
  ])
  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.gke_sa.email}"
}

resource "google_container_cluster" "primary" {
  name     = "${var.env}-gke-cluster"
  location = var.zone  

  remove_default_node_pool = true
  initial_node_count       = 1
  deletion_protection      = false

  network    = var.network_id
  subnetwork = var.gke_subnet_id

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  # Wait for SA roles before creating cluster
  depends_on = [google_project_iam_member.gke_sa_roles]
}

resource "google_container_node_pool" "primary_nodes" {
  name       = "${var.env}-node-pool"
  location   = var.zone
  cluster    = google_container_cluster.primary.name
  node_count = var.node_count

  node_config {
    machine_type    = "e2-medium"
    disk_size_gb    = 30           
    disk_type       = "pd-standard"
    service_account = google_service_account.gke_sa.email
    oauth_scopes    = ["https://www.googleapis.com/auth/cloud-platform"]

    workload_metadata_config {
      mode = "GKE_METADATA"
    }
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }
}