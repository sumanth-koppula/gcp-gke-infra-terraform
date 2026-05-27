module "vpc" {
  source = "./modules/vpc"
  env = var.env
  region = var.region
  project_id = var.project_id
}

module "gke" {
  source        = "./modules/gke"
  env           = var.env
  region        = var.region
   zone          = var.zone 
  project_id    = var.project_id
  network_id    = module.vpc.network_id
  gke_subnet_id = module.vpc.gke_subnet_id
  node_count    = var.gke_node_count
}

module "cloudsql" {
  source                 = "./modules/cloudsql"
  env                    = var.env
  region                 = var.region
  network_id             = module.vpc.network_id
  private_vpc_connection = module.vpc.private_vpc_connection
  db_password            = var.db_password
}

module "gcs" {
  source     = "./modules/gcs"
  project_id = var.project_id
  region     = var.region
}

module "iam" {
  source            = "./modules/iam"
  project_id        = var.project_id
  env               = var.env
  gke_sa_email      = module.gke.gke_sa_email
  app_assets_bucket = module.gcs.app_assets_name
  gke_cluster_name  = module.gke.cluster_name
}
