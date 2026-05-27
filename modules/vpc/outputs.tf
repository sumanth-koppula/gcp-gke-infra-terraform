output "network_id"   { value = google_compute_network.vpc.id }
output "network_name" { value = google_compute_network.vpc.name }
output "gke_subnet_id" { value = google_compute_subnetwork.gke_subnet.id }
output "db_subnet_id"  { value = google_compute_subnetwork.db_subnet.id }
output "private_vpc_connection" {
  value = google_service_networking_connection.private_vpc_connection.id
}
