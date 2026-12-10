# Azure Cloud Infrastructure & Containerized CI/CD Pipeline

End-to-end cloud infrastructure and application deployment project built on **Microsoft Azure**, provisioned with **Terraform (IaC)**, containerized with **Docker Compose**, backed up automatically to **Azure Blob Storage**, and deployed continuously via **GitHub Actions**.

## Architecture

```mermaid
flowchart LR
    Dev[Developer / Git Push] -->|Trigger| GHA[GitHub Actions CI/CD]
    GHA -->|SSH / SCP| VM[Azure Ubuntu VM]
    User[Client HTTP :80] --> NSG[Azure NSG Firewall]
    NSG --> Nginx[Nginx Reverse Proxy]
    Nginx --> API[FastAPI Backend :8000]
    API --> DB[(PostgreSQL 16)]
    DB -->|pg_dump + gzip via Cron| Blob[(Azure Blob Storage)]
```

## Tech Stack

* **Cloud & IaC:** Microsoft Azure (VNet, Subnet, NSG, Public IP, Linux VM, Storage Account), Terraform
* **Containers & Proxy:** Docker, Docker Compose, Nginx (Reverse Proxy)
* **Backend & Database:** Python 3.12, FastAPI, SQLAlchemy, PostgreSQL 16
* **Automation & CI/CD:** GitHub Actions, Bash, Azure CLI, Linux Cron

## Project Structure

```text
├── .github/workflows/deploy.yml  # CI/CD pipeline (build, deploy & healthcheck)
├── app/                          # FastAPI application & Dockerfile
├── nginx/                        # Nginx reverse proxy configuration
├── scripts/backup_db.sh          # Automated PostgreSQL backup to Azure Blob Storage
├── terraform/                    # Infrastructure as Code (Azure resources)
└── docker-compose.yml            # Multi-container orchestration
```

## Key Engineering Highlights

* **Network Isolation:** Only ports `22` (SSH) and `80` (HTTP) are exposed at the Azure NSG layer; the FastAPI service and PostgreSQL database communicate exclusively over an internal Docker bridge network.
* **Automated Off-Site Backups:** Daily cron job executes `pg_dump`, compresses the snapshot with `gzip`, and uploads it to a private `db-backups` container in Azure Blob Storage.
* **Zero-Touch Deployment:** Pushing changes to `main` triggers GitHub Actions to sync configuration files, rebuild containers, prune dangling images, and verify the `/health` endpoint.