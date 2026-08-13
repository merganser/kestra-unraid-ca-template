#!/bin/bash
set -Eeuo pipefail

image="${1:?image tag required}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

docker run --rm \
  -e PUID=1001 -e PGID=1001 \
  -e POSTGRES_URL="jdbc:postgresql://postgres:5432/kestra" \
  -e POSTGRES_USERNAME="kestra" -e POSTGRES_PASSWORD="pa'ss" \
  -e KESTRA_ADMIN_USERNAME="admin@example.com" -e KESTRA_ADMIN_PASSWORD="change-me" \
  -v "$tmp:/config" "$image" /bin/true

test -s "$tmp/kestra/application.yml"
grep -Fq "base-path: '/config/storage'" "$tmp/kestra/application.yml"
grep -Fq "password: 'pa''ss'" "$tmp/kestra/application.yml"
grep -Fq "type: io.kestra.plugin.scripts" "$tmp/kestra/application.yml"
grep -Fq "type: io.kestra.plugin.core.runner.Process" "$tmp/kestra/application.yml"
test "$(stat -c '%u:%g' "$tmp/kestra/application.yml")" = "1001:1001"

native_tmp="$(mktemp -d)"
docker run --rm \
  -e PUID=1001 -e PGID=1001 -e KESTRA_SCRIPT_RUNNER=native \
  -e POSTGRES_URL="jdbc:postgresql://postgres:5432/kestra" \
  -e POSTGRES_USERNAME="kestra" -e POSTGRES_PASSWORD="pa'ss" \
  -e KESTRA_ADMIN_USERNAME="admin@example.com" -e KESTRA_ADMIN_PASSWORD="change-me" \
  -v "$native_tmp:/config" "$image" /bin/true
! grep -Fq "type: io.kestra.plugin.core.runner.Process" "$native_tmp/kestra/application.yml"
rm -rf "$native_tmp"

if docker run --rm \
  -e PUID=1001 -e PGID=1001 -e KESTRA_SCRIPT_RUNNER=docker \
  "$image" /bin/true 2>"$tmp/docker-runner-error"; then
  echo "Docker runner unexpectedly started without a socket" >&2
  exit 1
fi
grep -Fq "Docker runner selected but /var/run/docker.sock is not mounted" "$tmp/docker-runner-error"

# Exercise the normal server handoff without booting Kestra or requiring PostgreSQL.
# A PATH-injected probe stands in for the upstream launcher and records its
# effective user and arguments.
mkdir -p "$tmp/test-bin"
cat > "$tmp/test-bin/docker-entrypoint.sh" <<'EOF'
#!/bin/sh
{
  id -u
  printf '%s\n' "$@"
} > /config/entrypoint-handoff
EOF
chmod 0755 "$tmp/test-bin/docker-entrypoint.sh"

docker run --rm \
  -e PUID=1001 -e PGID=1001 \
  -e PATH="/test-bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin" \
  -e POSTGRES_URL="jdbc:postgresql://postgres:5432/kestra" \
  -e POSTGRES_USERNAME="kestra" -e POSTGRES_PASSWORD="pa'ss" \
  -e KESTRA_ADMIN_USERNAME="admin@example.com" -e KESTRA_ADMIN_PASSWORD="change-me" \
  -v "$tmp:/config" -v "$tmp/test-bin:/test-bin:ro" \
  "$image" server standalone --worker-thread=128

expected="$(printf '%s\n' 1001 server standalone --worker-thread=128 --config /config/kestra/application.yml)"
test "$(cat "$tmp/entrypoint-handoff")" = "$expected"
