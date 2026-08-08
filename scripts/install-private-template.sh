#!/bin/bash
set -euo pipefail

SOURCE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/templates/kestra.xml"
DEST_DIR="/boot/config/plugins/community.applications/private/kestra"
DEST="${DEST_DIR}/kestra.xml"

if [[ $EUID -ne 0 ]]; then
  echo "Run this script as root on Unraid."
  exit 1
fi

mkdir -p "$DEST_DIR"
cp "$SOURCE" "$DEST"

echo "Installed private Community Applications template:"
echo "  $DEST"
echo
echo "Open the Unraid Apps tab and look for the Private category."
