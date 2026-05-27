terraform {
  backend "gcs" {
    bucket = "devops-p4-tfstate"
    prefix = "terraform/state"
    
  }
}