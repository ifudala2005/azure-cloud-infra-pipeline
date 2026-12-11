# Azure Cloud Infrastructure & DevSecOps Pipeline

Production-like cloud infrastructure provisioned on Microsoft Azure using **Terraform (IaC)**, hosting a containerized **FastAPI + PostgreSQL** web application behind an **Nginx** reverse proxy, automated via **GitHub Actions CI/CD**, monitored with **Prometheus & Grafana (Configuration as Code)**, and backed up to **Azure Blob Storage**.

## Architecture

```mermaid
flowchart TD
    Dev[Developer] -->|git push| GHA[GitHub Actions CI/CD]
    User[End User / Admin] -->|HTTP :80| Nginx
    GHA -->|SSH / SCP| VM

    subgraph Azure["Azure Resource Group (belgiumcentral)"]
        subgraph VNet["VNet & NSG (Inbound: 22, 80 only)"]
            subgraph VM["Ubuntu 24.04 LTS VM (Docker Compose)"]
                Nginx["Nginx Reverse Proxy (:80)"]
                API["FastAPI App (:8000)"]
                DB[("PostgreSQL 16 (:5432)")]
                Graf["Grafana (:3000)"]
                Prom["Prometheus (:9090)"]
                Node["Node Exporter (:9100)"]

                Nginx -->|"/"| API
                Nginx -->|"/grafana/"| Graf
                API --> DB
                Graf -->|PromQL| Prom
                Prom -->|scrape /metrics| API
                Prom -->|scrape host| Node
            end
        end
        Blob[("Azure Blob Storage\n(Daily pg_dump Backups)")]
        VM -->|Daily cron backup| Blob
    end
```

## Tech Stack

* **Cloud & IaC:** Microsoft Azure (Resource Group, VNet, Subnet, NSG, Static Public IP, Linux VM, Storage Account & Private Container), Terraform
* **Application & Database:** Python 3.12, FastAPI, SQLAlchemy, PostgreSQL 16 (`alpine`)
* **Reverse Proxy & Containers:** Nginx (`alpine`), Docker, Docker Compose
* **CI/CD Automation:** GitHub Actions (automated SCP file sync, container rebuild, reverse proxy upstream refresh, and `/health` verification)
* **Observability:** Prometheus, Grafana (auto-provisioned datasources and dashboards), Node Exporter, `prometheus-fastapi-instrumentator`
* **Disaster Recovery:** Automated daily `pg_dump` + `gzip` backups uploaded to Azure Blob Storage

## Repository Structure

```text
├── .github/workflows/
│   └── deploy.yml                  # CI/CD pipeline deploying to Azure VM over SSH
├── app/
│   ├── Dockerfile                  # FastAPI container definition
│   ├── main.py                     # REST API endpoints (/health, /notes, /metrics)
│   └── requirements.txt            # Python dependencies
├── docs/
│   ├── grafana-fastapi.png         # Custom FastAPI metrics dashboard screenshot
│   └── grafana-node.png            # Node Exporter host metrics screenshot
├── grafana/provisioning/
│   ├── dashboards/
│   │   ├── dashboards.yml          # Grafana dashboard provider config
│   │   └── fastapi.json            # Custom FastAPI dashboard (Configuration as Code)
│   └── datasources/
│       └── datasource.yml          # Auto-provisioned Prometheus datasource
├── nginx/
│   └── nginx.conf                  # Reverse proxy routing (/ -> API, /grafana/ -> Grafana)
├── prometheus/
│   └── prometheus.yml              # Scrape targets for FastAPI and Node Exporter
├── scripts/                        # Host backup and maintenance scripts
├── terraform/                      # Azure infrastructure definitions (IaC)
└── docker-compose.yml              # Multi-container orchestration & persistent volumes
```

## Observability & Dashboards

Monitoring is provisioned declaratively without manual post-deploy setup:
* **Prometheus** scrapes `/metrics` from the FastAPI service and system telemetry from **Node Exporter** every 15 seconds over the internal Docker network.
* **Grafana** automatically provisions the Prometheus datasource and loads a custom JSON dashboard tracking total API traffic, HTTP status breakdown, per-endpoint request rates, and average latency alongside host CPU/RAM metrics.

### FastAPI Application Metrics
![FastAPI Application Metrics](docs/grafana-fastapi.png)

### Host System Metrics (Node Exporter)
![Node Exporter Metrics](docs/grafana-node.png)

## Key Security & Engineering Practices

* **Minimal Attack Surface:** Azure Network Security Group (NSG) restricts inbound internet traffic strictly to SSH (`22`) and HTTP (`80`). PostgreSQL, FastAPI, Prometheus, and Node Exporter remain isolated inside a private Docker bridge network with no public ports exposed.
* **Sub-Path Reverse Proxying:** Nginx routes `/` to FastAPI and `/grafana/` (including WebSocket headers) to Grafana over a single HTTP entrypoint, eliminating the need to open port `3000` on the firewall.
* **Automated Deployment Healthchecks:** Every push to `main` triggers GitHub Actions to deploy updated configs, rebuild containers, restart Nginx to refresh internal container DNS upstreams, and verify application readiness via `curl` retries against `/health`.
* **Secrets Management:** SSH private keys, database passwords, and Storage SAS tokens are excluded from Git and injected via GitHub Encrypted Secrets or restricted host permissions (`chmod 600`).

## API Endpoints

| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `GET` | `/` | Service status and reverse proxy check |
| `GET` | `/health` | Healthcheck endpoint used by CI/CD pipeline |
| `GET` | `/notes` | Retrieve all notes from PostgreSQL |
| `POST` | `/notes` | Create a new note (`{"title": "example"}`) |
| `GET` | `/metrics` | Prometheus metrics exposition endpoint |
| `GET` | `/grafana/` | Grafana monitoring UI (proxied via Nginx) |