# GCP Infrastructure — Terraform (DevOps P4)

Terraform project that provisions a production-style GCP environment using modular IaC. Covers networking, Kubernetes, managed database, object storage, and IAM — all wired together with a remote GCS backend.

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────┐
│                    GCP Project                      │
│                                                     │
│  ┌──────────────────────────────────────────────┐   │
│  │                  VPC (vpc module)            │   │
│  │                                              │   │
│  │  ┌─────────────────┐  ┌──────────────────┐  │   │
│  │  │  GKE Subnet     │  │   DB Subnet      │  │   │
│  │  │  10.0.1.0/24    │  │   10.0.2.0/24    │  │   │
│  │  │  Pods: 10.1/16  │  │  (Private Google │  │   │
│  │  │  Svcs: 10.2/20  │  │   Access)        │  │   │
│  │  └────────┬────────┘  └────────┬─────────┘  │   │
│  │           │                    │             │   │
│  │    ┌──────▼──────┐    ┌────────▼──────────┐  │   │
│  │    │ GKE Cluster │    │  Cloud SQL        │  │   │
│  │    │ (gke module)│    │  PostgreSQL 15    │  │   │
│  │    │             │    │  (cloudsql module)│  │   │
│  │    │ Workload    │    │  Private IP only  │  │   │
│  │    │ Identity ───┼────┼──► appuser DB     │  │   │
│  │    └──────┬──────┘    └───────────────────┘  │   │
│  │           │                                  │   │
│  └───────────┼──────────────────────────────────┘   │
│              │                                       │
│    ┌─────────▼──────────┐  ┌──────────────────────┐ │
│    │  IAM (iam module)  │  │  GCS (gcs module)    │ │
│    │  app-sa            │  │  app-assets bucket   │ │
│    │  ├─ cloudsql.client│  │  backups bucket      │ │
│    │  └─ storage.admin  │  │  (30-day lifecycle)  │ │
│    └────────────────────┘  └──────────────────────┘ │
│                                                     │
│  Remote State: GCS bucket (devops-p4-tfstate)       │
└─────────────────────────────────────────────────────┘
```

---

## Modules

| Module | Resources Provisioned |
|---|---|
| `vpc` | Custom VPC, GKE subnet (with Pod/Service secondary ranges), DB subnet, Private Service Networking connection |
| `gke` | GKE Service Account, zonal GKE cluster (Workload Identity enabled), managed node pool (e2-medium) |
| `cloudsql` | PostgreSQL 15 instance (private IP only), `appdb` database, `appuser` SQL user |
| `gcs` | `app-assets` bucket (versioning on), `backups` bucket (30-day auto-delete lifecycle) |
| `iam` | App workload Service Account, Cloud SQL Client + Storage Admin bindings, Workload Identity binding |

---

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.7
- [gcloud CLI](https://cloud.google.com/sdk/docs/install) configured with a project owner / editor account
- GCP APIs enabled on your project:
  - `container.googleapis.com` (GKE)
  - `sqladmin.googleapis.com` (Cloud SQL)
  - `servicenetworking.googleapis.com` (Private VPC peering)
  - `storage.googleapis.com` (GCS)
  - `iam.googleapis.com`

Enable them in one command:
```bash
gcloud services enable \
  container.googleapis.com \
  sqladmin.googleapis.com \
  servicenetworking.googleapis.com \
  storage.googleapis.com \
  iam.googleapis.com
```

- A GCS bucket for Terraform state (referenced in `backend.tf`):
```bash
gcloud storage buckets create gs://devops-p4-tfstate --location=asia-south1
```

---

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/<your-username>/devops-p4-terraform.git
cd devops-p4-terraform
```

### 2. Create your variables file

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and fill in your values — especially `project_id` and `db_password`. This file is **gitignored** and must never be committed.

### 3. Authenticate with GCP

```bash
gcloud auth application-default login
```

### 4. Initialise Terraform

```bash
terraform init
```

### 5. Review the plan

```bash
terraform plan
```

### 6. Apply

```bash
terraform apply
```

---

## Input Variables

| Variable | Description | Default |
|---|---|---|
| `project_id` | GCP project ID | *(required)* |
| `region` | GCP region | `asia-south1` |
| `zone` | GCP zone for the GKE cluster | `asia-south1-a` |
| `env` | Environment name — used in resource naming | `dev` |
| `gke_node_count` | Number of nodes in the GKE node pool | `2` |
| `db_password` | Password for the Cloud SQL `appuser` *(sensitive)* | *(required)* |

---

## Outputs

| Output | Description | Sensitive |
|---|---|---|
| `gke_cluster_name` | Name of the GKE cluster | No |
| `gke_cluster_endpoint` | GKE API server endpoint | **Yes** |
| `db_private_ip` | Private IP of the Cloud SQL instance | No |
| `db_connection_name` | Cloud SQL connection name (for Auth Proxy) | No |
| `app_assets_bucket` | Name of the app assets GCS bucket | No |
| `backups_bucket` | Name of the backups GCS bucket | No |
| `app_sa_email` | App workload Service Account email | No |

---

## Project Structure

```
.
├── main.tf                  # Root module — wires all child modules together
├── variables.tf             # Input variable declarations
├── outputs.tf               # Root-level outputs
├── versions.tf              # Terraform & provider version constraints
├── backend.tf               # Remote GCS state backend config
├── terraform.tfvars.example # Safe variable template (commit this)
├── terraform.tfvars         # Your actual values — GITIGNORED, never commit
│
└── modules/
    ├── vpc/                 # VPC, subnets, private service networking
    ├── gke/                 # GKE cluster, node pool, service account
    ├── cloudsql/            # PostgreSQL instance, database, user
    ├── gcs/                 # App assets + backups buckets
    └── iam/                 # App SA, IAM bindings, Workload Identity
```

---

## Security Notes

- The Cloud SQL instance has **no public IP** — reachable only via private VPC or [Cloud SQL Auth Proxy](https://cloud.google.com/sql/docs/postgres/sql-proxy).
- The GKE cluster uses **Workload Identity** — pods authenticate to GCP as a Service Account without mounted key files.
- The app Service Account follows **least privilege**: only `cloudsql.client` and `storage.objectAdmin` on the specific bucket.
- `db_password` is declared `sensitive = true` in Terraform and must be supplied via `terraform.tfvars` (gitignored) or a secrets manager — never hardcoded.

---

## Teardown

```bash
terraform destroy
```

> ⚠️ This will delete all provisioned resources, including the Cloud SQL instance and GCS buckets (`force_destroy = true`).

---

## Tech Stack

![Terraform](https://img.shields.io/badge/Terraform-1.7+-7B42BC?logo=terraform)
![GCP](https://img.shields.io/badge/Google_Cloud-GKE%20%7C%20CloudSQL%20%7C%20GCS-4285F4?logo=googlecloud)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15-336791?logo=postgresql)
