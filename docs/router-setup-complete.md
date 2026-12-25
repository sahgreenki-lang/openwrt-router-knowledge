# PICEA Router Setup - Komplett Guide
**Stand:** 2026-08-18 | **Gerät:** R-0002 GL-BE6500 Nordhorn

## Netzwerk-Topologie
```
Fritz Box (192.168.178.1)
  └─ Picea Router (192.168.4.1)
       ├─ R-0002 WAN: 192.168.4.3 (static)
       ├─ R-0002 LAN: 192.168.10.3/24 (DHCP ON)
       └─ NAS Brain: 192.168.4.120 / 100.70.115.60
            └─ Picea Controller: 192.168.4.10:8080
```

## Services
| Dienst | Port | Bind | Beschreibung |
|--------|------|------|--------------|
| Proxy | 8890 | 0.0.0.0 | JWT-Proxy zum Controller |
| Web | 8891 | 0.0.0.0 | Dashboards (NOAUTH) |
| MCP | 8892 | 127.0.0.1 | MCP Server (lokal) |
| Lighthouse | 8893 | 0.0.0.0 | Status-Beacon |

## Tailscale
- IP: 100.70.228.96
- Hostname: gl-be6500-r0002
- Exit-Node: advertised + enabled
- Tailnet: kiswarmkirouter@gmail.com

## Credentials (ALLE GERÄTE)
| Was | Wert |
|-----|------|
| SSH Router | root / <REDACTED> |
| Tailscale Auth-Key | tskey_<REDACTED> |
| Tailscale API-Token | tskey_<REDACTED> |
| MCP Token R-0002 | <REDACTED> |
| Picea Controller SSH | admin / <REDACTED> |
| JSON-RPC Auth | jrink/<REDACTED>, authkey <REDACTED> |
| Site ID | P00058 (Nordhorn) |

## Picea Config
- Controller: https://192.168.4.10:8080
- JWT: in /etc/picea_proxy.json (exp 2105)
- Archive: /tmp/mountd/disk1_part1/picea_archive

## Dateien auf Router
```
/root/picea/
  ├── picea_proxy_v2.py
  ├── picea_web.py (NOAUTH Version!)
  ├── picea_mcp_server.py
  ├── picea_lighthouse.py
  ├── watchdog.sh
  ├── hermes_config.json
  ├── fleet_registry.json
  └── dashboards/ (12 HTML Dateien)

/etc/
  ├── picea_proxy.json
  ├── picea_mcp_token
  ├── picea_lighthouse_cmd.key
  ├── picea_lighthouse_hmac.key
  └── init.d/picea-{proxy,web,mcp,lighthouse}
```

## Dashboard Fixes (KRITISCH!)
1. **Port 8888 → 8890** (alter Windows Proxy)
2. **picea_proxy.ps1 → picea_proxy_v2.py**
3. **Site P01000 → P00058**
4. **Navigation: relativ → /dash/ absolut**
5. **Web Server: noauth (kein Login)**

## Restore-Checkliste (nächster Router)
1. Factory Reset
2. WAN static (192.168.4.x), LAN static (192.168.10.x)
3. `opkg install python3 python3-pip python3-requests`
4. `pip3 install mcp`
5. openwrt-blueprint restore (tar -xzf)
6. Tailscale: `uci set tailscale.settings.enabled=1 && tailscale up --hostname=... --authkey=...`
7. Firewall: `uci add_list firewall.@zone[0].device='tailscale0'`
8. rc.local: Tailscale Exit-Node bootfest
9. Services: `/etc/init.d/picea-{proxy,web,mcp,lighthouse} enable + start`
10. Config anpassen: site_id, IPs, JWT
11. Dashboards: Port 8890, Site P00058, noauth web.py

## Blueprint Quellen
- `/home/baronki/openwrt-blueprint/root-picea.tar.gz`
- `/home/baronki/openwrt-blueprint/picea-configs.tar.gz`
- Noauth Web: `/home/baronki/Dokumente/opencode-memory-export/PICEA3-Piceaopencode/backup_r0001_2026-08-10/picea_web_noauth.py`

## Lighthouse Keys
- cmd_key: <REDACTED>
- hmac_key: <REDACTED>

## Fleet Registry
```json
{
  "router_id": "R-0002",
  "hostname": "GL-BE6500",
  "site_id": "P00058",
  "site_name": "Nordhorn",
  "lan_ip": "192.168.10.3",
  "wan_ip": "192.168.4.3",
  "tailscale_ip": "100.70.228.96",
  "tailscale_hostname": "gl-be6500-r0002",
  "services": {"proxy": 8890, "web": 8891, "mcp": 8892, "lighthouse": 8893}
}
```

## Hermes Config (MEGA2 Agent)
- Router: /root/picea/hermes_config.json
- Kali: /home/baronki/.config/hermes/r-0002.json

## Core Brain Notizen (opencode:haruhi)
1. R-0002 Nordhorn Komplett-Setup Guide
2. R-0002 Network + Credentials
3. R-0002 Hermes Config fuer MEGA2 Agent
4. R-0002 MCP Token
5. R-0002 Lighthouse Keys
6. R-0002 Komplett-Backup in Memory
7. R-0002 Login entfernt - alle Dashboards öffentlich
8. R-0002 Dashboards gefixt - Port 8888->8890, Site P01000->P00058
9. ROUTER-SETUP-COMPLET alle Fixes + Configs
10. ROUTER-SETUP Credentials komplett
11. ROUTER-SETUP Dashboard Fixes
12. MEGA2 Hermes Agent Config fuer R-0002

## Core Brain Notizen (openwrt:hermes)
1. ROUTER-SETUP SCHEMATIK Layer 1-3
2. ROUTER-SETUP Fehlerbehebung Dashboard
3. ROUTER-SETUP Lighthouse Keys
4. ROUTER-SETUP Fleet Registry + Hermes Config
