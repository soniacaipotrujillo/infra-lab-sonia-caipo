terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
  required_version = ">= 1.5.0"
}

provider "docker" {}

# ── Networks ─────────────────────────────────────────────────────────────────

resource "docker_network" "env_network" {
  for_each = var.environments
  name     = "${each.key}-network"
}

# ── Volumes & Database containers ────────────────────────────────────────────

resource "docker_volume" "db_data" {
  for_each = var.environments
  name     = "${each.key}-db-data"
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_container" "database" {
  for_each = var.environments

  name  = "bd-${each.key}"
  image = docker_image.postgres.image_id

  ports {
    internal = 5432
    external = each.value.db_port
  }

  env = [
    "POSTGRES_DB=appdb",
    "POSTGRES_USER=postgres",
    "POSTGRES_PASSWORD=${each.value.db_password}",
  ]

  networks_advanced {
    name = docker_network.env_network[each.key].name
  }

  volumes {
    volume_name    = docker_volume.db_data[each.key].name
    container_path = "/var/lib/postgresql/data"
  }

  restart = "unless-stopped"
}

# ── Backend image & containers ────────────────────────────────────────────────

resource "docker_image" "backend" {
  name = "infra-tareas-api:latest"
  build {
    context    = "${path.module}/../src/backend"
    dockerfile = "Dockerfile"
  }
  triggers = {
    dockerfile = filemd5("${path.module}/../src/backend/Dockerfile")
    source     = filemd5("${path.module}/../src/backend/index.js")
  }
}

resource "docker_container" "backend" {
  for_each = var.environments

  name  = "api-${each.key}"
  image = docker_image.backend.image_id

  ports {
    internal = 3000
    external = each.value.backend_port
  }

  env = [
    "PORT=3000",
    "APP_ENV=${each.key}",
    "DB_HOST=bd-${each.key}",
    "DB_PORT=5432",
    "DB_USER=postgres",
    "DB_PASS=${each.value.db_password}",
    "DB_NAME=appdb",
  ]

  networks_advanced {
    name = docker_network.env_network[each.key].name
  }

  depends_on = [docker_container.database]
  restart    = "unless-stopped"
}

# ── Frontend images & containers ──────────────────────────────────────────────

resource "docker_image" "frontend" {
  for_each = var.environments

  name = "infra-tareas-web-${each.key}:latest"
  build {
    context    = "${path.module}/../src/frontend"
    dockerfile = "Dockerfile"
    build_args = {
      WEB_LABEL = each.value.web_label
    }
  }
  triggers = {
    dockerfile = filemd5("${path.module}/../src/frontend/Dockerfile")
    web_label  = each.value.web_label
  }
}

resource "docker_container" "frontend" {
  for_each = var.environments

  name  = "web-${each.key}"
  image = docker_image.frontend[each.key].image_id

  ports {
    internal = 80
    external = each.value.frontend_port
  }

  networks_advanced {
    name = docker_network.env_network[each.key].name
  }

  depends_on = [docker_container.backend]
  restart    = "unless-stopped"
}
