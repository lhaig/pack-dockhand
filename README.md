# Dockhand Nomad Pack

Deploy [Dockhand](https://dockhand.pro/), a self-hosted Docker management platform, to HashiCorp Nomad.

Dockhand provides container operations, stack management, vulnerability scanning, and Git-based deployments through an intuitive web interface. Zero telemetry, no cloud dependencies.

## Features

- Real-time container management (start, stop, restart, remove)
- Docker Compose visual editor and stack management
- Vulnerability scanning (Grype and Trivy)
- Git integration with webhook deployments
- OIDC/SSO and MFA authentication
- SQLite (default) or PostgreSQL database backend

## Prerequisites

1. **Host directories** created on Nomad clients:

```bash
mkdir -p /opt/dockhand/data
# If using PostgreSQL sidecar:
mkdir -p /opt/dockhand/postgres
```

2. **Docker socket** accessible on the host (default: `/var/run/docker.sock`).

## Usage

### Basic deployment (SQLite)

```bash
nomad-pack run dockhand
```

### With Traefik routing

```bash
nomad-pack run dockhand \
  --var traefik_host="dockhand.example.com"
```

### With PostgreSQL sidecar

```bash
nomad-pack run dockhand \
  --var enable_postgres=true \
  --var postgres_password="your-secure-password"
```

### With external PostgreSQL

```bash
nomad-pack run dockhand \
  --var postgres_url="postgres://user:pass@db.example.com:5432/dockhand"
```

### Custom resources

```bash
nomad-pack run dockhand \
  --var cpu=500 \
  --var memory=1024 \
  --var traefik_host="dockhand.example.com" \
  --var enable_postgres=true \
  --var postgres_password="your-secure-password"
```

## Variables

### General

| Variable | Description | Default |
|----------|-------------|---------|
| `job_name` | Override job name | `dockhand` |
| `region` | Nomad region | `""` |
| `datacenters` | Target datacenters | `["*"]` |

### Dockhand

| Variable | Description | Default |
|----------|-------------|---------|
| `dockhand_version` | Docker image tag | `latest` |
| `host_data_path` | Host path for persistent data | `/opt/dockhand/data` |
| `docker_socket_path` | Host path to Docker socket | `/var/run/docker.sock` |

### Database

| Variable | Description | Default |
|----------|-------------|---------|
| `enable_postgres` | Deploy PostgreSQL sidecar | `false` |
| `postgres_version` | PostgreSQL image tag | `16-alpine` |
| `postgres_user` | PostgreSQL username | `dockhand` |
| `postgres_password` | PostgreSQL password | `""` |
| `postgres_db` | PostgreSQL database name | `dockhand` |
| `postgres_host_data_path` | Host path for PostgreSQL data | `/opt/dockhand/postgres` |
| `postgres_url` | External PostgreSQL URL (skips sidecar) | `""` |
| `postgres_cpu` | PostgreSQL CPU (MHz) | `200` |
| `postgres_memory` | PostgreSQL memory (MB) | `256` |

### Service Discovery

| Variable | Description | Default |
|----------|-------------|---------|
| `register_service` | Register with Nomad service discovery | `true` |
| `service_name` | Service name | `dockhand` |
| `service_tags` | Service tags | `["dockhand", "docker"]` |
| `traefik_host` | Hostname for Traefik routing (empty to disable) | `""` |

### Resources

| Variable | Description | Default |
|----------|-------------|---------|
| `cpu` | CPU allocation (MHz) | `300` |
| `memory` | Memory allocation (MB) | `512` |

## Database Modes

The pack supports three database configurations:

| Mode | Config | Description |
|------|--------|-------------|
| **SQLite** | Default (no vars needed) | Built-in, zero config, good for small deployments |
| **PostgreSQL sidecar** | `enable_postgres=true` | Deploys postgres alongside Dockhand in the same group |
| **External PostgreSQL** | `postgres_url="postgres://..."` | Connect to an existing PostgreSQL instance |

When `postgres_url` is set, no sidecar is deployed regardless of `enable_postgres`.

## Architecture

```
                  +---------------------------+
                  |    Nomad Task Group       |
                  |                           |
                  |  +---------------------+  |
                  |  |     Dockhand        |  |
                  |  |   :3000 (web UI)    |  |
                  |  +--------|------------+  |
                  |           |               |
                  |           v               |
                  |  +---------------------+  |
                  |  |  PostgreSQL (opt.)   |  |
                  |  |  :5432 (sidecar)    |  |
                  |  +---------------------+  |
                  +---------------------------+
                         |           |
                         v           v
                  +-----------+  +-----------+
                  | Docker    |  | Data Vol  |
                  | Socket    |  | (host)    |
                  | (host)    |  |           |
                  +-----------+  +-----------+
```

## License

MPL-2.0
