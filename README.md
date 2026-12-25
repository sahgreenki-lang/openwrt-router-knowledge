# OpenWrt Router Knowledge — Picea / KISWARM

Consolidated, **sanitized** knowledge about our OpenWrt / GL.iNet router fleet:
provisioning blueprints (GL-BE6500, GL-BE9300), TCS Ground Zero, R-0002 Nordhorn,
Kaarst Starlink site, Tailscale exit nodes, Picea router services, Tuya meter proxy
on OpenWrt, WoL/etherwake, and operational lessons learned.

> **Security:** no passwords, API keys, tokens, JWTs, SSH private keys, device local_keys
> or TLS certificates are stored in this repository. See [SECURITY.md](SECURITY.md).

## Where to start

| Topic | File |
|---|---|
| Overview & topology | [docs/router-setup-complete.md](docs/router-setup-complete.md) |
| GL-BE6500 installation / 3-layer provisioning | [docs/01-openwrt-router-installation.md](docs/01-openwrt-router-installation.md) |
| Layer 1–3 schema | [brain-notes/openwrt-hermes/9e15e0fe-23b5-4fdd-b85d-bbfd3132052d.md](brain-notes/openwrt-hermes/9e15e0fe-23b5-4fdd-b85d-bbfd3132052d.md) |
| Onboarding plan for further routers | [docs/router-onboarding-plan.md](docs/router-onboarding-plan.md) |
| Golden blueprint (tarballs kept offline) | [docs/blueprint-manifest.md](docs/blueprint-manifest.md) |
| GL-BE6500 LuCI / OpenWrt / wireless / API guides | [gl-be6500/](gl-be6500/) |
| R-0002 Nordhorn history + proxy/dashboard backup | [docs/nordhorn-history-readme.md](docs/nordhorn-history-readme.md) |
| Tuya three-phase meter proxy on OpenWrt | [docs/tuya-meter-proxy-handoff.md](docs/tuya-meter-proxy-handoff.md), [docs/master-recovery-openwrt-sections.md](docs/master-recovery-openwrt-sections.md) |
| TCS Ground Zero live UCI snapshot | [live-router/snapshot.txt](live-router/snapshot.txt) |
| SSH helper (reads password from local credentials) | [scripts/router-ssh.sh](scripts/router-ssh.sh) |
| All Central Brain notes (sanitized) | [brain-notes/](brain-notes/) |

## Fleet quick reference (sanitized)

- **TCS Ground Zero (Heilbronn)**: GL-iNet BE9300, OpenWrt 23.05-SNAPSHOT (QSDK 12.5, IPQ53xx, aarch64),
  LAN `192.168.150.1`, Tailnet `100.69.71.117` (host `ivotech1` on `100.81.208.19` in current snapshot),
  dropbear SSH, `nginx`/`uhttpd`, dnsmasq, tailscaled, `etherwake` installed 2026-12-23 for WoL.
- **R-0002 Nordhorn**: GL-BE6500, OpenWrt 23.05-SNAPSHOT / kernel 5.4.213, WAN `192.168.4.3`,
  LAN `192.168.10.3/24`, Tailnet `100.70.228.96` (`nordhorntcs3picea` / `gl-be6500-r0002`), exit node.
- **Kaarst Starlink**: GL-BE9300 `gl-be9300-kaarst` (`100.121.175.96`), LAN `192.168.8.1`,
  WAN DHCP via `192.168.1.1`; durable `ip rule pref 1200 to 192.168.8.0/24 lookup 200` guard
  against Tailscale rule `5270` LAN collision.
- **Other Tailscale OpenWrt exit nodes**: `nordhorntcs1` (`100.102.41.26`), `nordhorntcs2` (`100.74.50.22`),
  `nordhorntcs3picea` (`100.70.228.96`), `router-ivotech-gl-be9300` (`100.122.42.101`),
  `gl-be9300-kaarst` (`100.121.175.96`).

## Picea service stack on routers (Layer 3)

| Service | Init script | Port | Bind | Purpose |
|---|---|---|---|---|
| picea-proxy | `/etc/init.d/picea-proxy` | 8890 | 0.0.0.0 | JWT proxy to controller |
| picea-web | `/etc/init.d/picea-web` | 8891 | 0.0.0.0 | Dashboards (NOAUTH) |
| picea-mcp | `/etc/init.d/picea-mcp` | 8892 | 127.0.0.1 | Local MCP server |
| picea-lighthouse | `/etc/init.d/picea-lighthouse` | 8893 | 0.0.0.0 | Status beacon |
| meter-proxy | `/etc/init.d/meter-proxy` | 8077 | 0.0.0.0 | Read-only Tuya meter proxy (TCS Ground Zero) |

## Key operational lessons

1. **Never clone identity files** between routers (`/etc/picea_proxy.json`, `/etc/picea_mcp_token`,
   lighthouse keys, dropbear/uhttpd keys, Tailscale state, `fleet_registry.json`).
2. **Kernel ABI**: flash exact source firmware OpenWrt 23.05-SNAPSHOT, kernel 5.4.213 for GL-BE6500
   golden tarballs (kmod ABI compatibility).
3. **UBIFS root** is persistent; boot hooks go into `/etc/rc.local` (remount_ubifs first).
4. **fw4**: `tailscale0` must be in the `lan` zone (`option device 'tailscale0'`) or exit-node traffic fails.
5. **Tailscale exit-node advertise status** must be checked via Admin API, not `tailscale status --json`.
6. **`tailscale set --hostname`** without `--socket` renames the MAIN node — always pass `--socket`.
7. **BusyBox/procd**: use direct `reboot` in an open SSH session; `nohup`/`setsid`/`sleep` tricks fail.
8. **`pkill -f`** can match its own sshd cmdline — use the `[t]` bracket trick.
9. **`python3-light`** on OpenWrt lacks `encodings.idna`; `socket.getaddrinfo` / `TCPServer.server_bind`
   die with `LookupError` — use bytes-host sockets + a `server_bind()` override.
10. **WoL**: `etherwake -i br-lan <MAC>` on the GL-iNet router (installed via `opkg install etherwake`).

Compiled 2026-12-25 from local docs, `~/openwrt-blueprint`, `~/picea-history/router-nordhorn`,
`~/Dokumente/PICEA-Infrastruktur`, `~/Dokumente/opencodememory44.md`, live router UCI snapshot,
and 25 sanitized Central Brain notes (credential-only notes are intentionally omitted;
see [SECURITY.md](SECURITY.md)).
