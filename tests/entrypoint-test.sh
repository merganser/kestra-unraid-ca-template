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
test "$(stat -c '%u:%g' "$tmp/kestra/application.yml")" = "1001:1001"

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
