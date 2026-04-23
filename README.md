# Infra_Tareas_2026

Three-tier containerised application (Frontend + Backend + Database) deployed across two isolated environments (**LOCALHOST** and **DEV**) using Docker Compose and Terraform.

---

## Prerequisites

| Tool           | Minimum version |
|----------------|-----------------|
| Docker Engine  | 24.x            |
| Docker Compose | v2.x (plugin)   |
| Terraform      | 1.5.x           |
| Git            | 2.x             |

---

## Repository structure

```
.
├── src/
│   ├── frontend/        # nginx image — WEB_LABEL baked at build time
│   │   └── Dockerfile
│   └── backend/         # Express + pg minimal API
│       ├── Dockerfile
│       ├── index.js
│       └── package.json
├── environments/
│   ├── localhost/       # LOCALHOST: ports 4001 / 4002 / 4003
│   │   ├── .env
│   │   └── docker-compose.yml
│   └── dev/             # DEV: ports 5001 / 5002 / 5003
│       ├── .env
│       └── docker-compose.yml
├── terraform/           # Infrastructure as Code (kreuzwerker/docker provider)
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
├── .gitignore
└── README.md
```

---

## Port mapping

| Environment | Container       | Host port | Service        |
|-------------|-----------------|-----------|----------------|
| LOCALHOST   | web-localhost   | **4001**  | nginx (WEB01)  |
| LOCALHOST   | api-localhost   | **4002**  | Node API       |
| LOCALHOST   | bd-localhost    | **4003**  | PostgreSQL     |
| DEV         | web-dev         | **5001**  | nginx (WEB02)  |
| DEV         | api-dev         | **5002**  | Node API       |
| DEV         | bd-dev          | **5003**  | PostgreSQL     |

---

## Getting started

### 1. Clone the repository

```bash
git clone <repo-url>
cd Infra_Tareas_2026
```

### 2. Run with Docker Compose

#### LOCALHOST environment

```bash
cd environments/localhost
docker compose up --build -d
```

Verify:

```bash
# Frontend — should display "WEB01"
open http://localhost:4001

# API health — should return { "status": "ok", "db": "connected", "env": "localhost" }
curl http://localhost:4002/health
```

Stop:

```bash
docker compose down          # keep volumes
docker compose down -v       # also remove volumes
```

#### DEV environment

```bash
cd environments/dev
docker compose up --build -d
```

Verify:

```bash
# Frontend — should display "WEB02"
open http://localhost:5001

# API health — should return { "status": "ok", "db": "connected", "env": "dev" }
curl http://localhost:5002/health
```

Stop:

```bash
docker compose down
```

---

### 3. Run with Terraform

Terraform manages both environments simultaneously via `for_each`.

```bash
cd terraform

# Download the kreuzwerker/docker provider
terraform init

# Preview changes
terraform plan

# Create all containers, networks, and volumes
terraform apply
```

Check outputs:

```bash
terraform output
```

Destroy everything:

```bash
terraform destroy
```

---

## Gitflow branching strategy

| Branch pattern         | Purpose                           |
|------------------------|-----------------------------------|
| `main`                 | Production-ready releases         |
| `develop`              | Integration branch                |
| `feature/<scope>`      | New features (merge → develop)    |
| `release/<version>`    | Release preparation               |
| `hotfix/<description>` | Emergency production fixes        |

---

## Conventional Commits

All commits follow the [Conventional Commits](https://www.conventionalcommits.org/) specification:

```
<type>(<scope>): <short description>
```

| Type       | When to use                          |
|------------|--------------------------------------|
| `feat`     | New file or capability               |
| `fix`      | Bug fix                              |
| `docs`     | Documentation only                   |
| `chore`    | Maintenance, tooling, release prep   |
| `refactor` | Code change without behaviour change |
| `ci`       | CI/CD pipeline changes               |

---

## Architecture overview

```
LOCALHOST
  web-localhost (nginx · WEB01) :4001 ──► api-localhost (node) :4002 ──► bd-localhost (postgres) :4003
                                           │    localhost-network    │

DEV
  web-dev       (nginx · WEB02) :5001 ──► api-dev       (node) :5002 ──► bd-dev       (postgres) :5003
                                           │      dev-network        │
```
