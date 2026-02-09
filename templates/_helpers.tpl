[[- /*

# Template Helpers

This file contains Nomad pack template helpers for the Dockhand pack.

*/ -]]

[[- /*

## `job_name` helper

Returns the job name, using the variable if set, otherwise the pack name.

*/ -]]

[[- define "job_name" -]]
[[ coalesce ( var "job_name" .) (meta "pack.name" .) | quote ]]
[[- end -]]

[[- /*

## `region` helper

Conditionally renders the region if set.

*/ -]]

[[ define "region" -]]
[[- if var "region" . -]]
  region = "[[ var "region" . ]]"
[[- end -]]
[[- end -]]

[[- /*

## `database_url` helper

Returns the DATABASE_URL for Dockhand. Uses postgres_url if set, otherwise
constructs it from the sidecar PostgreSQL connection details.

*/ -]]

[[- define "database_url" -]]
[[- if var "postgres_url" . -]]
[[ var "postgres_url" . ]]
[[- else -]]
postgres://[[ var "postgres_user" . ]]:[[ var "postgres_password" . ]]@{{ env "NOMAD_ADDR_postgres" }}/[[ var "postgres_db" . ]]
[[- end -]]
[[- end -]]
