Dockhand deployed successfully.

Dashboard: http://<node-ip>:<dynamic-port>
[[ if var "traefik_host" . ]]Traefik route: https://[[ var "traefik_host" . ]]
[[ end ]]
Database: [[ if or (var "enable_postgres" .) (var "postgres_url" .) ]]PostgreSQL[[ else ]]SQLite (built-in)[[ end ]]

Next steps:
  1. Check status: nomad job status [[ coalesce ( var "job_name" .) (meta "pack.name" .) ]]
  2. View logs: nomad alloc logs <alloc-id>

Documentation: https://dockhand.pro/
