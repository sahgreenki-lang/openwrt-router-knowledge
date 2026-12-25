#!/bin/bash
# verify.sh — Open and verify each tar.gz in this blueprint.

set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
echo "Blueprint dir: $HERE"
echo
echo "=== Manifest ==="
ls -la "$HERE"
echo
echo "=== Diagnostics ==="
ls -la "$HERE/diagnostics"
echo
echo "=== Tar contents ==="
for tar in "$HERE"/*.tar.gz; do
  if [ -f "$tar" ]; then
    echo "--- $(basename $tar) ---"
    tar -tzf "$tar" 2>/dev/null | head -10
    local_cnt=$(tar -tzf "$tar" 2>/dev/null | wc -l)
    echo "  ($local_cnt files total)"
  fi
done
echo
echo "=== Restore script check ==="
ls -la "$HERE/restore.sh"
echo
echo "OK"