# OpenWRT Router Blueprint — Operational Backup

**Captured:** 2026-08-14 18:38 UTC
**Source router:** GL-BE6500 (IPQ5332) — OpenWrt 23.05-SNAPSHOT, kernel 5.4.213
**Source IP:** Tailscale `100.96.141.9`, LAN `192.168.10.1`, WAN `192.168.4.2`
**SSH password:** `<REDACTED>`
**Capture method:** tar-over-ssh (`cd / && tar -czf - <path>`) + targeted diagnostics

This is a complete blueprint for rebuilding the same router on identical hardware
(or restoring after factory reset / firmware update). Restore with `./restore.sh`
on any GL-BE6500 with identical firmware (OpenWrt 23.05-SNAPSHOT ipq53xx/generic).

---

## Contents

| File / Dir | Size | Description |
|---|---:|---|
| `MANIFEST.md` | — | This file |
| `installed-packages.txt` | 23 KB | `opkg list-installed` output (714 packages) |
| `diagnostics/` | 268 KB | Live runtime state at capture time |
| `etc-config.tar.gz` | 22 KB | `/etc/config/*` (UCI configs) |
| `etc-init.d.tar.gz` | 81 KB | `/etc/init.d/*` (procd service scripts) |
| `etc-dropbear.tar.gz` | 1.4 KB | `/etc/dropbear/*` (SSH host keys) |
| `etc-ssl.tar.gz` | 251 KB | `/etc/ssl/*` (CA bundles, certs) |
| `etc-firewall.d.tar.gz` | 989 B | `/etc/firewall.d/*` (custom firewall scripts) |
| `etc-opkg.tar.gz` | 619 B | `/etc/opkg/*` (package manager config) |
| `opt.tar.gz` | 921 B | `/opt/*` (custom app installs) |
| `root-home.tar.gz` | 474 KB | `/root/*` (admin home, includes SSH keys, configs) |
| `usr-lib-lua-luci.tar.gz` | 154 KB | `/usr/lib/lua/luci/*` (custom LuCI controllers) |
| `usr-share-rpcd.tar.gz` | 6.7 KB | `/usr/share/rpcd/acl.d/*` (LuCI ACL files) |
| `usr-share-luci.tar.gz` | 2.1 KB | `/usr/share/luci/menu.d/*` (LuCI sidebar menus) |
| `usr-share-ucode.tar.gz` | 42 KB | `/usr/share/ucode/*` (modern LuCI JS views) |
| `www.tar.gz` | 3.0 MB | `/www/*` (uhttpd document root, GL-iNet LuCI vendor pages) |
| `uhttpd-certs.tar.gz` | 734 B | `/etc/uhttpd.crt`, `/etc/uhttpd.key` (TLS cert) |
| `root-picea.tar.gz` | 474 KB | `/root/picea/*` (Picea app + dashboards + scripts) |
| `picea-configs.tar.gz` | 5.2 MB | `/etc/init.d/picea*`, `/etc/picea_*`, `/etc/rc.d/*picea*`, `/mnt/picea-*` |

### Picea Dashboards (inside `root-picea.tar.gz` → `root/picea/dashboards/`)

| File | Size | Notes |
|---|---:|---|
| `picea_energy_flow.html` | 245 KB | Main energy flow dashboard (the one MEGA 2 shows) |
| `picea_dashboard_reconstruction.html` | 59 KB | Reconstructed original Service Tool GUI |
| `picea_dp_browser.html` | 1.3 MB | Datapoint browser |
| `picea_expert_system.html` | 134 KB | Expert system / diagnostic |
| `picea_error_codes.html` | 309 KB | Error code reference |
| `picea_service_log_analysis.html` | 251 KB | Service log analyzer |
| `picea_ini_diff.html` | 80 KB | INI config diff tool |
| `picea_default_config_docs.html` | 182 KB | Default config documentation |
| `picea_electron_routes.html` | 79 KB | Original Electron GUI route map |
| `picea_internal_api_docs.html` | 103 KB | Internal API documentation |
| `picea_live_api_tester.html` | 60 KB | Live API testing tool |
| `picea_gesamtuebersicht.html` | 75 KB | Total overview dashboard |
| `c2_control.html` | 55 KB | C2 control panel |
| `mcp_hilfe.html` | 8 KB | MCP help page |
| `PICEA-AGENTS.md` | 2.6 KB | Picea agent notes |

### Picea Application (inside `root-picea.tar.gz` → `root/picea/`)

| File | Size | Purpose |
|---|---:|---|
| `picea_proxy_v2.py` | 30 KB | JSON-RPC 443 ↔ browser proxy (server at :8890 via Tailscale) |
| `picea_web.py` | 30 KB | Static web server serving dashboards on :8891 |
| `picea_lighthouse.py` | 36 KB | Audit / watchdog / fleet reporting |
| `picea_mcp_server.py` | 4 KB | MCP server |
| `backup_install.sh` | 3 KB | Snapshot/backup installer |
| `watchdog.sh` | 500 B | Process monitor |
| `fleet_registry.json` | 1.2 KB | Multi-router registry |
| `lighthouse_audit.log` | 1.8 KB | Recent audit log |
| `KI_COMM_BRIDGE.md` | 2 KB | Communication protocol doc |

## Diagnostics/

| File | What it contains |
|---|---|
| `host.txt` | Hostname, model, kernel, uptime, WAN/LAN IP |
| `inventory.txt` | du -sh of all captured paths |
| `ps.txt` | Process list at capture |
| `listening.txt` | `netstat -tulpn` (listening sockets + owners) |
| `network.txt` | `ip addr`, `ip route`, `ip rule` |
| `nft-ruleset.txt` | Full active nftables ruleset |
| `ubus-service-list.json` | procd-loaded services |
| `ubus-system-info.json` | board, kernel info |
| `ubus-system-board.json` | hardware board info |
| `switch1.txt` | swconfig switch port state |
| `wireless.txt` | `uci show wireless` |
| `iw-dev.txt` | wireless interfaces |
| `iwinfo.txt` | wireless info |
| `mount.txt` | mount table + overlay free space |
| `enabled-init.txt` | all `/etc/init.d/* enabled` |
| `firewall.d.txt` | `/etc/firewall.d/*` listing |
| `gl-bin.txt` | `/usr/bin/gl_*` scripts (vendor-specific) |
| `board.txt` | `/proc/cpuinfo`, `/proc/meminfo`, `/etc/board.json` |
| `dhcp-leases.txt` | active DHCP leases |
| `hosts.txt`, `resolv.conf`, `tz.txt` | DNS/host config |
| `dmesg.txt` | kernel ring buffer at capture |
| `uhttpd.crt.b64`, `uhttpd.key.b64` | TLS cert + key as base64 (alternative to tar) |

## Restore Procedure

### On the same hardware after factory reset:

```bash
# 1) Reset to defaults
ssh root@router 'firstboot -y && reboot'

# 2) Wait for reboot, set root password
ssh root@router 'passwd'

# 3) Reinstall packages (compare to installed-packages.txt)
ssh root@router 'opkg update'
ssh root@router 'opkg install <list-of-packages>'

# 4) Push blueprint files back via tar-over-ssh:
tar -xzf etc-config.tar.gz -C /
tar -xzf etc-init.d.tar.gz -C /
tar -xzf etc-dropbear.tar.gz -C /
tar -xzf etc-ssl.tar.gz -C /
tar -xzf etc-firewall.d.tar.gz -C /
tar -xzf etc-opkg.tar.gz -C /
tar -xzf opt.tar.gz -C /
tar -xzf root-home.tar.gz -C /
tar -xzf usr-lib-lua-luci.tar.gz -C /
tar -xzf usr-share-rpcd.tar.gz -C /
tar -xzf usr-share-luci.tar.gz -C /
tar -xzf usr-share-ucode.tar.gz -C /
tar -xzf www.tar.gz -C /
tar -xzf uhttpd-certs.tar.gz -C /

# 5) Reinstall certificates
base64 -d diagnostics/uhttpd.crt.b64 > /etc/uhttpd.crt
base64 -d diagnostics/uhttpd.key.b64 > /etc/uhttpd.key
chmod 600 /etc/uhttpd.key

# 6) Restart services
for s in network firewall uhttpd dnsmasq dropbear rpcd; do
    /etc/init.d/$s enable
    /etc/init.d/$s restart
done
```

Or use the provided `restore.sh` to push the entire blueprint in one command:

```bash
./restore.sh root@<router-ip>
```

## How This Blueprint Was Captured

```bash
# Each pull uses tar-over-ssh from the router's root:
ssh root@<router> 'cd / && tar -czf - <path>' > <name>.tar.gz

# Diagnostics use simple stdout capture:
ssh root@<router> 'opkg list-installed' > installed-packages.txt
ssh root@<router> 'ps' > diagnostics/ps.txt
ssh root@<router> 'nft list ruleset' > diagnostics/nft-ruleset.txt
# ... etc
```

## Restoration Safety

- **Certs**: uhttpd cert/key are stored in two formats (tarball + base64) for redundancy
- **Dropbear keys**: tarball contains private host keys; restoring gives the router the same fingerprints (existing client known_hosts entries stay valid)
- **Overlay-only changes**: most of `/etc/config/*` lives on overlay; restoring over a fresh image preserves all UCI commits
- **Kernel mismatch**: do NOT restore on a router with different kernel version — `kmod-*` packages may ABI-mismatch

## Known Quirks Captured

- Tailscale installed and running (`tailscale0` interface, mesh with `kiswarmkirouter@gmail.com` tailnet)
- Hardware flow offload enabled (`flow_offloading='1'`, `flow_offloading_hw='1'`)
- gl-sdk4 vendor scripts active (firewall, UI, lua utilities)
- avahi-daemon broadcasting mDNS
- uhttpd bind: `0.0.0.0:8080` and `0.0.0.0:8443` (LAN-accessible)
- nginx on 80/443 (vendor GUI)
- dnsmasq serving DHCP on `br-lan`

## Backup Provenance

- Generated by `/tmp/pull-blueprint3.sh` on this host (Sentinel3kali, hermes_id k97-ts)
- Source router accessible via Tailscale `100.96.141.9`
- Total blueprint size: ~4.4 MB compressed (16 components)
- Raw uncompressed /etc + /www + /opt total: ~6 MB