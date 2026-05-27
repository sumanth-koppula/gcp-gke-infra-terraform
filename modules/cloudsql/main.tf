resource "google_sql_database_instance" "main" {
 name = "${var.env}-postgres-db-v2"
  database_version = "POSTGRES_15"
  region           = var.region

  depends_on = [var.private_vpc_connection]

  settings {
    tier = "db-f1-micro"  # cheapest tier — fine for portfolio

    ip_configuration {
      ipv4_enabled    = false          # no public IP
      private_network = var.network_id
    }

    backup_configuration {
      enabled = true
    }
  }

  deletion_protection = false  # set true in real production
}

resource "google_sql_database" "app_db" {
  name     = "appdb"
  instance = google_sql_database_instance.main.name
}

resource "google_sql_user" "app_user" {
  name     = "appuser"
  instance = google_sql_database_instance.main.name
  password = var.db_password
}
