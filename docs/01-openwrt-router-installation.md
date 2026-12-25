# OpenWrt Router-Installation (GL-BE6500 Fleet)

Quelle: FLINT-2 Firmware-Klon (GL-BE6500), OpenWrt 23.05-SNAPSHOT, Kernel 5.4.213.
Stand: 2026-08-16

## Grundlagen / Vorbereitung

- **Firmware**: exakte Kopie des Quell-Geräts (`source`). Wird via Recovery/UBIFS geflasht.
- **UBIFS**: Root ist persistent und schreibbar über Reboots hinweg (verifiziert via
  `/root/reboot_test.log` Marker). Nutze `/etc/rc.local` für Boot-Hooks.
- **Root-Passwort**: universell `<REDACTED>` (alle Geräte). Nur Passwort-Auth
  (Pubkey via sshpass nicht nötig / abgelehnt).
- **SSH**: `sshpass -p <REDACTED> ssh -o StrictHostKeyChecking=no root@<IP>`
- **Reboot**: direkten `reboot` in offener SSH-Session nutzen. `nohup`/`setsid`/`sleep`
  Varianten schlagen auf diesem BusyBox/procd still fehl.

## Layer-Modell Provisionierung

1. **Layer 1 — Base System**: Firmware-Klon, golden Tarballs der Basisdistribution.
   - Kernel 5.4.213 muss exakt übereinstimmen.
   - Vor Diensten: pip-env replizieren (mcp 2.0.0, uvicorn 0.52.1).
2. **Layer 2 — Identity**: gerätespezifische Daten einspielen (nie klonen!):
   - `picea_proxy.json`, `fleet_registry.json`
   - lighthouse/mcp Keys, dropbear/uhttpd Keys, MAC Pins
   - `tailscale` state
3. **Layer 3 — Services**: picea-Dienste aktivieren (siehe unten).

## Gerät konkret: R-0002 (gl-be6500-r0002)

### System
- Hostname: `GL-BE6500` (`uci get system.@system[0].hostname`)
- Kernel: `5.4.213 #0 SMP PREEMPT aarch64`
- OpenWrt: `23.05-SNAPSHOT` (DISTRIB_ID OpenWrt, leere Revision)

### Netzwerk (uci)
```
network.lan.device  = br-lan
network.lan.proto   = static
network.lan.ipaddr  = 192.168.10.3/24
network.wan.device  = eth0
network.wan.proto   = static
network.wan.ipaddr  = 192.168.4.3/24
network.wan.gateway = 192.168.4.1
```
Sichtbare Interfaces: `eth0` (WAN 192.168.4.3/24), `br-lan` (192.168.10.3/24),
`tailscale0` (100.105.69.21/32).

### Tailscale
- Status: `100.105.69.21 gl-be6500 kiswarmkirouter@ linux idle; offers exit node`
- IP (4): `100.105.69.21`
- Exit-Node: wird via `/etc/rc.local` nach jedem Boot als advertise gesetzt.
  Status-Check über **Tailscale Admin API** (Gerät `5653678055953213`), NICHT
  `tailscale status --json` (zeigt AdvertiseExitNode nicht!).

### Firewall (fw4, uci)
```
firewall.@defaults[0].forward = REJECT
firewall.@zone[0].name    = lan
firewall.@zone[0].network = lan
firewall.@zone[0].device  = tailscale0     <- kritisch für Exit-Node
firewall.@zone[0].forward = ACCEPT
firewall.@zone[1].name    = wan (wan wan6 wwan secondwan), masq=1
firewall.@forwarding[0].src=lan dest=wan enabled=1
```

### picea-Dienste (alle enabled, 2 rc.d-Symlinks je)
```
/etc/init.d/picea-lighthouse   -> python3 /root/picea/picea_lighthouse.py
/etc/init.d/picea-mcp          -> python3 /root/picea/picea_mcp_server.py --port 8892 --bind 127.0.0.1 --token-file /etc/picea_mcp...
/etc/init.d/picea-proxy        -> python3 /root/picea/picea_proxy_v2.py --config /etc/picea_proxy.json
/etc/init.d/picea-web          -> python3 /root/picea/picea_web.py --config /etc/picea_proxy.json
```
Verifizierte HTTP-Responses: 200/302/401/404 (alle Dienste antworten).

### /etc/rc.local (Boot-Hook)
```sh
. /lib/functions/gl_util.sh
remount_ubifs

# PICEA: tailscale als Exit-Node advertise (bootfest)
n=0
until tailscale set --advertise-exit-node >/dev/null 2>&1 || [ $n -ge 10 ]; do
  n=$((n+1)); sleep 3
done

exit 0
```

### Reboot-Persistenz (verifiziert, 2 Reboots)
- Uptime frisch, `/root/reboot_test.log` überlebt UBIFS, tailscale Online als
  `gl-be6500` (100.105.69.21), picea 200/302/401/404, 4 Prozesse, 8 rc.d-Symlinks.
- API zeigt nach Boot `advertised+enabled ['0.0.0.0/0','::/0']`.

## SSH-Zugang zu Routern
```bash
sshpass -p <REDACTED> ssh -o StrictHostKeyChecking=no root@100.96.141.9   # R-0001
sshpass -p <REDACTED> ssh -o StrictHostKeyChecking=no root@100.105.69.21 # R-0002
```

## Hinweise / Fallstricke
- `pkill -f` matcht sich selbst via sshd cmdline → `[t]`-Bracket-Trick nutzen.
- `tailscale set --hostname` OHNE `--socket` benennt den MAIN-Node um → immer
  `--socket=<instance-sock>` angeben.
- fw4: `device='tailscale0'` muss im LAN-Zone sein, sonst kein Exit-Verkehr.
- Layer-1 golden Tarballs liegen unter `~/openwrt-blueprint/`.
