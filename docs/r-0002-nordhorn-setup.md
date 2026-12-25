# R-0002 GL-BE6500 Nordhorn - Setup Guide
**Stand:** 2026-08-18

## Netzwerk
```
Fritz Box (192.168.178.1)
  └─ Picea Router (192.168.4.1)
       ├─ R-0002 WAN: 192.168.4.3 (static)
       └─ R-0002 LAN: 192.168.10.3/24 (DHCP ON)
```

## Services
| Dienst | Port | Bind | Status |
|--------|------|------|--------|
| Proxy | 8890 | 0.0.0.0 | ✓ |
| Web | 8891 | 0.0.0.0 | ✓ |
| MCP | 8892 | 127.0.0.1 | ✓ |
| Lighthouse | 8893 | 0.0.0.0 | ✓ |

## Tailscale
- IP: 100.70.228.96
- Hostname: gl-be6500-r0002
- Exit-Node: ja (advertised + enabled)
- Tailnet: kiswarmkirouter@gmail.com

## Credentials
- SSH: root / <REDACTED>
- MCP-Token: <REDACTED>
- Tailscale Auth-Key: tskey_<REDACTED>
- Tailscale API-Token: <REDACTED><REDACTED>

## Picea
- Site ID: P00058
- Controller: 192.168.4.10:8080
- JWT: in /etc/picea_proxy.json

## Dateien
- Scripts: /root/picea/ (proxy_v2.py, web.py, mcp_server.py, lighthouse.py, watchdog.sh)
- Config: /etc/picea_proxy.json, /etc/picea_mcp_token
- Keys: /etc/picea_lighthouse_cmd.key, /etc/picea_lighthouse_hmac.key
- Init.d: /etc/init.d/picea-{proxy,web,mcp,lighthouse}
- Dashboard: /root/picea/dashboards/

## Firewall
- tailscale0 in LAN-Zone (uci add_list firewall.@zone[0].device='tailscale0')

## Boot-Hooks
- rc.local: Tailscale Exit-Node advertise (bootfest)
- procd services: S99/K10 Symlinks

## Blueprint
- Quelle: /home/baronki/openwrt-blueprint/root-picea.tar.gz + picea-configs.tar.gz
- Restore: tar -xzf → /etc/init.d/ + /root/picea/ + /etc/picea_*

## MEGA2 Hermes Agent
- Config: /root/picea/hermes_config.json (Router) + /home/baronki/.config/hermes/r-0002.json (Kali)

## Lighthouse Keys
- cmd_key: <REDACTED>
- hmac_key: <REDACTED>

## Fleet Registry
- /root/picea/fleet_registry.json auf Router

## Restore-Checkliste (fuer naechsten Router)
1. Factory Reset
2. WAN static (192.168.4.x), LAN static (192.168.10.x)
3. opkg install python3 python3-pip python3-requests
4. pip3 install mcp
5. openwrt-blueprint restore (tar -xzf)
6. Tailscale: uci set tailscale.settings.enabled=1 && tailscale up --hostname=... --authkey=...
7. Firewall: uci add_list firewall.@zone[0].device='tailscale0'
8. rc.local: Tailscale Exit-Node bootfest
9. Services: /etc/init.d/picea-{proxy,web,mcp,lighthouse} enable + start
10. Config anpassen: site_id, IPs, JWT
