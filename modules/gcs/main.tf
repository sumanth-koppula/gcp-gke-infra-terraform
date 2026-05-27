resource "google_storage_bucket" "app_assets" {
  name          = "${var.project_id}-app-assets"
  location      = var.region
  force_destroy = true

  versioning {
    enabled = true
  }

  uniform_bucket_level_access = true
}

resource "google_storage_bucket" "backups" {
  name          = "${var.project_id}-backups"
  location      = var.region
  force_destroy = true

  lifecycle_rule {
    action    { type = "Delete" }
    condition { age = 30 }  # auto-delete after 30 days
  }

  uniform_bucket_level_access = true
}
