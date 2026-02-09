// -----------------------------------------------------------------------------
// General
// -----------------------------------------------------------------------------

variable "job_name" {
  description = "The name to use for the job. Defaults to pack name."
  type        = string
  default     = ""
}

variable "region" {
  description = "The region where the job should be placed."
  type        = string
  default     = ""
}

variable "datacenters" {
  description = "A list of datacenters in the region which are eligible for task placement."
  type        = list(string)
  default     = ["*"]
}

// -----------------------------------------------------------------------------
// Dockhand
// -----------------------------------------------------------------------------

variable "dockhand_version" {
  description = "Dockhand Docker image tag."
  type        = string
  default     = "latest"
}

variable "host_data_path" {
  description = "Host path for persistent Dockhand data."
  type        = string
  default     = "/opt/dockhand/data"
}

variable "docker_socket_path" {
  description = "Host path to the Docker socket."
  type        = string
  default     = "/var/run/docker.sock"
}

// -----------------------------------------------------------------------------
// Database
// -----------------------------------------------------------------------------

variable "enable_postgres" {
  description = "Deploy a PostgreSQL sidecar. When false, Dockhand uses its built-in SQLite database."
  type        = bool
  default     = false
}

variable "postgres_version" {
  description = "PostgreSQL Docker image tag (only used when enable_postgres is true)."
  type        = string
  default     = "16-alpine"
}

variable "postgres_user" {
  description = "PostgreSQL username."
  type        = string
  default     = "dockhand"
}

variable "postgres_password" {
  description = "PostgreSQL password. Required when enable_postgres is true."
  type        = string
  default     = ""
}

variable "postgres_db" {
  description = "PostgreSQL database name."
  type        = string
  default     = "dockhand"
}

variable "postgres_host_data_path" {
  description = "Host path for persistent PostgreSQL data."
  type        = string
  default     = "/opt/dockhand/postgres"
}

variable "postgres_url" {
  description = "External PostgreSQL connection URL. When set, no PostgreSQL sidecar is deployed regardless of enable_postgres. Example: postgres://user:pass@host:5432/db"
  type        = string
  default     = ""
}

variable "postgres_cpu" {
  description = "CPU allocation in MHz for the PostgreSQL task."
  type        = number
  default     = 200
}

variable "postgres_memory" {
  description = "Memory allocation in MB for the PostgreSQL task."
  type        = number
  default     = 256
}

// -----------------------------------------------------------------------------
// Service Discovery
// -----------------------------------------------------------------------------

variable "register_service" {
  description = "If true, register services with Nomad for service discovery."
  type        = bool
  default     = true
}

variable "service_name" {
  description = "The service name for Dockhand."
  type        = string
  default     = "dockhand"
}

variable "service_tags" {
  description = "Tags to apply to the Dockhand service."
  type        = list(string)
  default     = ["dockhand", "docker"]
}

variable "traefik_host" {
  description = "Hostname for Traefik routing. Leave empty to disable Traefik tags."
  type        = string
  default     = ""
}

// -----------------------------------------------------------------------------
// Resources
// -----------------------------------------------------------------------------

variable "cpu" {
  description = "CPU allocation in MHz."
  type        = number
  default     = 300
}

variable "memory" {
  description = "Memory allocation in MB."
  type        = number
  default     = 512
}
