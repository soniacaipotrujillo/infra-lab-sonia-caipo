variable "environments" {
  description = "Map of environment configurations"
  type = map(object({
    web_label     = string
    frontend_port = number
    backend_port  = number
    db_port       = number
    db_password   = string
  }))
  default = {
    localhost = {
      web_label     = "WEB01"
      frontend_port = 4001
      backend_port  = 4002
      db_port       = 4003
      db_password   = "postgres"
    }
    dev = {
      web_label     = "WEB02"
      frontend_port = 5001
      backend_port  = 5002
      db_port       = 5003
      db_password   = "postgres"
    }
  }
}
