output "frontend_urls" {
  description = "Frontend access URLs per environment"
  value = {
    for env, cfg in var.environments :
    env => "http://localhost:${cfg.frontend_port}"
  }
}

output "backend_urls" {
  description = "Backend API health check URLs per environment"
  value = {
    for env, cfg in var.environments :
    env => "http://localhost:${cfg.backend_port}/health"
  }
}

output "db_ports" {
  description = "Database host ports per environment"
  value = {
    for env, cfg in var.environments :
    env => cfg.db_port
  }
}
