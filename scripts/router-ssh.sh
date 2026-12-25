#!/usr/bin/env bash
# Run a command on the TCS Ground Zero OpenWrt router.
# Reads the password from configs/CREDENTIALS.md; never echoes it.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CRED="$HERE/configs/CREDENTIALS.md"

# Grab the password from the router section only (line starting "- Password:").
PASSWORD="$(awk '/^## TCS Ground Zero router/{flag=1; next} /^## /{flag=0} flag && /^- Password:/{sub(/^- Password:[[:space:]]*/, ""); print; exit}' "$CRED")"
if [ -z "$PASSWORD" ]; then
    echo "router password not found in $CRED" >&2
    exit 1
fi

export SSHPASS="$PASSWORD"
exec sshpass -e ssh -o StrictHostKeyChecking=no -o ConnectTimeout=8 root@192.168.150.1 "$@"
