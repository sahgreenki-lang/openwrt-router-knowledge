#!/bin/bash
# restore.sh — Push the entire blueprint back to a router (same model, fresh firmware).
#
# Usage:
#   ./restore.sh root@<router-ip>
#
# Prerequisites:
#   - Router has OpenWrt 23.05-SNAPSHOT ipq53xx/generic installed
#   - Router has root SSH enabled
#   - Root password set on router
#   - This script runs from the directory containing the blueprint files
#
# What it does:
#   1) Stops non-critical services
#   2) Pushes each tar.gz into / via tar-over-ssh
#   3) Reinstalls uhttpd certs from base64
#   4) Restarts services
#   5) Verifies boot

set -e

ROUTER="${1:?usage: restore.sh root@<router-ip>}"
HERE="$(cd "$(dirname "$0")" && pwd)"
PASS="${ROUTER_PASS:-<REDACTED>}"
SSHOPTS="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o PubkeyAuthentication=no -o PreferredAuthentications=password -o LogLevel=ERROR"
SSHP="sshpass -p <REDACTED> ssh $SSHOPTS $ROUTER"

echo "==> Pre-flight: verify router reachable"
$SSHP 'uname -a; cat /etc/openwrt_release'

echo
echo "==> Step 1/5: stop non-critical services"
$SSHP '/etc/init.d/uhttpd stop; /etc/init.d/dnsmasq stop; /etc/init.d/firewall stop' 2>/dev/null || true

echo
echo "==> Step 2/5: push blueprint files via tar-over-ssh"

push_tar() {
  local archive="$HERE/$1"
  local target="$2"
  if [ ! -f "$archive" ]; then
    echo "  SKIP $1 (not found)"
    return 0
  fi
  echo "  push $1 -> $target"
  cat "$archive" | $SSHP "tar -xzf - -C $target"
}

push_tar "etc-config.tar.gz"          "/"
push_tar "etc-init.d.tar.gz"          "/"
push_tar "etc-dropbear.tar.gz"        "/"
push_tar "etc-ssl.tar.gz"             "/"
push_tar "etc-firewall.d.tar.gz"      "/"
push_tar "etc-opkg.tar.gz"            "/"
push_tar "opt.tar.gz"                 "/"
push_tar "root-home.tar.gz"           "/"
push_tar "usr-lib-lua-luci.tar.gz"    "/"
push_tar "usr-share-rpcd.tar.gz"      "/"
push_tar "usr-share-luci.tar.gz"      "/"
push_tar "usr-share-ucode.tar.gz"     "/"
push_tar "www.tar.gz"                 "/"

echo
echo "==> Step 3/5: reinstall uhttpd certs"
if [ -f "$HERE/diagnostics/uhttpd.crt.b64" ]; then
  cat "$HERE/diagnostics/uhttpd.crt.b64" | $SSHP 'base64 -d > /etc/uhttpd.crt'
fi
if [ -f "$HERE/diagnostics/uhttpd.key.b64" ]; then
  cat "$HERE/diagnostics/uhttpd.key.b64" | $SSHP 'base64 -d > /etc/uhttpd.key && chmod 600 /etc/uhttpd.key'
fi

echo
echo "==> Step 4/5: restart services"
$SSHP 'for s in network firewall uhttpd dnsmasq dropbear rpcd; do /etc/init.d/$s enable; /etc/init.d/$s restart; done' 2>&1 | head -20

echo
echo "==> Step 5/5: verify boot"
$SSHP 'sleep 3; ubus call service list 2>/dev/null | head -c 500; echo; ip -br addr show; ps | head -5'

echo
echo "==> DONE. Blueprint restored to $ROUTER."