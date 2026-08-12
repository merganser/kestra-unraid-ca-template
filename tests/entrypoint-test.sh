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
