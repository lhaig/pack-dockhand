job [[ template "job_name" . ]] {
  [[ template "region" . ]]
  datacenters = [[ var "datacenters" . | toStringList ]]
  type        = "service"

  update {
    max_parallel      = 1
    min_healthy_time  = "10s"
    healthy_deadline  = "3m"
    progress_deadline = "10m"
    auto_revert       = true
  }

  migrate {
    max_parallel     = 1
    health_check     = "checks"
    min_healthy_time = "10s"
    healthy_deadline = "5m"
  }

  group "dockhand" {
    count = 1

    restart {
      attempts = 2
      interval = "30m"
      delay    = "15s"
      mode     = "fail"
    }

    network {
      port "http" {
        to = 3000
      }
      [[ if and (var "enable_postgres" .) (not (var "postgres_url" .)) ]]
      port "postgres" {
        to = 5432
      }
      [[ end ]]
    }

    [[ if var "register_service" . ]]
    service {
      name     = "[[ var "service_name" . ]]"
      port     = "http"
      provider = "nomad"

      tags = [[ if var "traefik_host" . ]][
        "dockhand",
        "docker",
        "traefik.enable=true",
        "traefik.http.routers.dockhand.rule=Host(`[[ var "traefik_host" . ]]`)",
        "traefik.http.routers.dockhand.entrypoints=https",
        "traefik.http.routers.dockhand.tls=true",
      ][[ else ]][[ var "service_tags" . | toStringList ]][[ end ]]

      check {
        name     = "alive"
        type     = "http"
        path     = "/"
        interval = "15s"
        timeout  = "3s"
      }
    }
    [[ end ]]

    ephemeral_disk {
      sticky  = true
      migrate = true
      size    = 300
    }

    [[ if and (var "enable_postgres" .) (not (var "postgres_url" .)) ]]
    task "postgres" {
      driver = "docker"

      lifecycle {
        hook    = "prestart"
        sidecar = true
      }

      config {
        image          = "postgres:[[ var "postgres_version" . ]]"
        ports          = ["postgres"]
        auth_soft_fail = true

        volumes = [
          "[[ var "postgres_host_data_path" . ]]:/var/lib/postgresql/data",
        ]
      }

      env {
        POSTGRES_USER     = "[[ var "postgres_user" . ]]"
        POSTGRES_PASSWORD = "[[ var "postgres_password" . ]]"
        POSTGRES_DB       = "[[ var "postgres_db" . ]]"
      }

      resources {
        cpu    = [[ var "postgres_cpu" . ]]
        memory = [[ var "postgres_memory" . ]]
      }
    }
    [[ end ]]

    task "dockhand" {
      driver = "docker"

      config {
        image          = "fnsys/dockhand:[[ var "dockhand_version" . ]]"
        ports          = ["http"]
        auth_soft_fail = true

        volumes = [
          "[[ var "docker_socket_path" . ]]:/var/run/docker.sock",
          "[[ var "host_data_path" . ]]:/app/data",
        ]
      }

      [[ if or (var "enable_postgres" .) (var "postgres_url" .) ]]
      template {
        data        = "DATABASE_URL=[[ template "database_url" . ]]"
        destination = "local/db.env"
        env         = true
      }
      [[ end ]]

      identity {
        env  = true
        file = true
      }

      resources {
        cpu    = [[ var "cpu" . ]]
        memory = [[ var "memory" . ]]
      }
    }
  }
}
