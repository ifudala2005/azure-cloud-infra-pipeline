# Azure Cloud Infrastructure & DevSecOps Pipeline

Production-like cloud infrastructure provisioned on Microsoft Azure using **Terraform (IaC)**, hosting a containerized **FastAPI + PostgreSQL** web application behind an **Nginx** reverse proxy, automated via **GitHub Actions CI/CD**, monitored with **Prometheus & Grafana**, and backed up to **Azure Blob Storage**.

## Architecture

```mermaid
flowchart LR
    Dev[Developer] -->|git push| GHA[GitHub Actions CI/CD]
    GHA -->|SSH / SCP| VM

    subgraph Azure["Azure Resource Group (belgiumcentral)"]
        subgraph VNet["VNet & NSG (Ports 22, 80 only)"]
            subgraph VM["Ubuntu 24.04 LTS VM (Docker Compose)"]
                Nginx["Nginx Reverse Proxy (:80)"]
                API["FastAPI App (:8000)"]
                DB[("PostgreSQL 16 (:5432)")]
                Prom["Prometheus (:9090)"]
                Graf["Grafana (:3000)"]
                Node["Node Exporter (:9100)"]

                Nginx -->|"/"| API
                Nginx -->|"/grafana/"| Graf
                API --> DB
                Prom -->|scrape /metrics| API
                Prom -->|scrape host metrics| Node
                Graf -->|PromQL| Prom
            end
        end
        Blob[("Azure Blob Storage\n(Automated DB Backups)")]
        VM -->|Daily cron pg_dump| Blob
    end

    User[End User / Admin] -->|HTTP :80| Nginx