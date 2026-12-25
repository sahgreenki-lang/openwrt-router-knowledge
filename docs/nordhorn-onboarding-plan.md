# Router Onboarding Plan — Remaining 2 OpenWrt Routers
> Created: 2026-08-18 | Status: PREPARATION (awaiting physical connection + router info)

## What We Need From User Before Execution
For each router, we need:
- [ ] **Site ID** (e.g., P00058 like Nordhorn)
- [ ] **Endkunde name, address, contact**
- [ ] **Router LAN IP** (e.g., 192.168.10.x — each must be different subnet or different LAN)
- [ ] **Router WAN IP** (if behind same Fritz Box or different)
- [ ] **Tailscale hostname** (e.g., gl-be6500-r0003)
- [ ] **Location/role** (e.g., "Nordhorn Router 1", "Nordhorn Router 2")
- [ ] **MAC addresses** (if known — can be discovered on-site)

## Important: Network Isolation
Each router must be on a **different LAN subnet** to avoid conflicts:
- R-0002 (done): 192.168.10.0/24
- Router 1: TBD (e.g., 192.168.20.0/24)
- Router 2: TBD (e.g., 192.168.30.0/24)

When physically connecting to each router's LAN, we'll need to change Kali's eth0 secondary IP accordingly.

---

## Onboarding Steps (Same as R-0002)

### Phase 1: Network Access
1. Physically connect Kali to router's LAN port
2. Add secondary IP on Kali eth0 for that router's subnet:
   ```bash
   sudo ip addr add <ROUTER_LAN_IP>/24 dev eth0
   ```
3. Verify router is reachable: `ping <ROUTER_LAN_IP>`

### Phase 2: SSH & Packages
4. SSH into router: `ssh root@<ROUTER_LAN_IP>` (password: `<REDACTED>`)
5. Install packages:
   ```bash
   opkg update && opkg install python3 python3-pip python3-requests
   pip3 install mcp==2.0.0
   ```

### Phase 3: Deploy Picea Scripts
6. Create `/root/picea/` directory
7. Copy all 5 scripts from `/home/baronki/Dokumente/opencode-memory-export/PICEA3-Piceaopencode/backup_r0001_2026-08-10/`:
   - `picea_proxy_v2.py` (use the FIXED version from `/tmp/picea_proxy_v2_fixed.py`)
   - `picea_web.py` (NOAUTH version)
   - `picea_mcp_server.py`
   - `picea_lighthouse.py`
   - `watchdog.sh`

### Phase 4: Config Files
8. Create `/etc/picea_proxy.json`:
   ```json
   {"site_id": "<SITE_ID>", "site": "<LOCATION>"}
   ```
9. Generate MCP token: <REDACTED> -c "import secrets; print(secrets.token_urlsafe(32))"`
10. Save to `/etc/picea_mcp_token`
11. Create fleet_registry.json with this router's entry
12. Create hermes_config.json + `/home/baronki/.config/hermes/r-XXXX.json`

### Phase 5: Init.d Scripts
13. Create 4 init.d scripts (picea_proxy, picea_web, picea_mcp, picea_lighthouse)
14. Enable and start all:
    ```bash
    for s in picea_proxy picea_web picea_mcp picea_lighthouse; do
      /etc/init.d/$s enable
      /etc/init.d/$s start
    done
    ```

### Phase 6: Tailscale
15. Install Tailscale (if not present)
16. Authenticate with auth key: `tskey_<REDACTED>`
17. Set hostname and enable exit node:
    ```bash
    tailscale set --hostname=<HOSTNAME> --advertise-exit-node
    ```
18. Record Tailscale IP from `tailscale ip -4`

### Phase 7: Firewall & Boot
19. Add tailscale0 to LAN zone:
    ```bash
    uci add_list firewall.@zone[1].network='tailscale0'
    uci commit firewall
    /etc/init.d/firewall restart
    ```
20. Add rc.local exit node boot hook (until-loop pattern)

### Phase 8: Lighthouse Keys
21. Deploy lighthouse public/private key pair to `/root/picea/`

### Phase 9: Dashboards
22. Copy all 12 HTML dashboards to `/root/picea/dashboards/`
23. Fix port references (8890 for proxy, 8891 for web)
24. Fix site_id references

### Phase 10: Knowledge Files
25. Copy knowledge files to `/root/picea/knowledge/`:
    - picea_rules.json
    - picea_experiences.jsonl
    - picea_rules_proposals.json
    - picea_rule_changelog.jsonl
    - picea_watchdog_config.json

### Phase 11: C&C Onboarding
26. Register in C&C dashboard:
    ```bash
    curl -X POST http://100.125.180.61:9000/api/routers \
      -H "Content-Type: application/json" \
      -d '{
        "hostname": "<HOSTNAME>",
        "lan_ip": "<LAN_IP>",
        "tailscale_ip": "<TAILSCALE_IP>",
        "ssh_user": "root",
        "ssh_port": 22,
        "picea_version": "EM-30 5.8.4",
        "endkunde_name": "<ENDKUNDE>",
        "endkunde_address": "<ADDRESS>",
        "mac": "<MAC>"
      }'
    ```
27. Add C&C SSH key to router:
    ```bash
    # C&C server's public key (same for all routers)
    ssh-ed25519 <REDACTED> opencode-router-admin
    ```
28. Trigger health check:
    ```bash
    curl -X POST http://100.125.180.61:9000/api/routers/<ID>/check
    ```

### Phase 12: Verification
29. Test all services: proxy (8890), web (8891), MCP (8892), lighthouse (8893)
30. Test knowledge endpoints: `/knowledge/rules`, `/knowledge/forecast`, etc.
31. Verify C&C shows online
32. Save memory note to Core Brain

---

## Source Files Location
- Dashboard HTMLs: `/home/baronki/Dokumente/opencode-memory-export/PICEA3-Piceaopencode/*.html`
- Knowledge data: `/home/baronki/Dokumente/opencode-memory-export/PICEA3-Piceaopencode/knowledge/`
- Fixed proxy: `/tmp/picea_proxy_v2_fixed.py`
- NOAUTH web: `/home/baronki/Dokumente/opencode-memory-export/PICEA3-Piceaopencode/backup_r0001_2026-08-10/root_picea_picea_web.py`
- Lighthouse keys: `/home/baronki/Dokumente/opencode-memory-export/PICEA3-Piceaopencode/` (lighthouse keys)
- Init.d scripts: `/home/baronki/Dokumente/opencode-memory-export/PICEA3-Piceaopencode/` (or create fresh)
- MCP server: `/home/baronki/Dokumente/opencode-memory-export/PICEA3-Piceaopencode/backup_r0001_2026-08-10/root_picea_picea_mcp_server.py`
- Watchdog: `/home/baronki/Dokumente/opencode-memory-export/PICEA3-Piceaopencode/backup_r0001_2026-08-10/root_picea_watchdog.sh`

## C&C SSH Key (Same for All Routers)
```
ssh-ed25519 <REDACTED> opencode-router-admin
```

## Router Root Password (Universal)
```
<REDACTED>
```

## Tailscale Auth Key (Reusable)
```
tskey_<REDACTED>
```

## Estimated Time Per Router
~30-45 minutes (familiar with process now)
# Wrote .config/opencode/thoughts/session-state-2026-08-18.md
# Session State — 2026-08-18 (Reboot Recovery)

## What's Done
- **R-0002 (gl-be6500-r0002)** fully deployed at Scillpkamp 3, Nordhorn
  - Picea proxy (8890), web (8891, NOAUTH), MCP (8892), lighthouse (8893)
  - Tailscale: 100.70.228.96, hostname gl-be6500-r0002, exit node
  - 12 dashboards deployed, knowledge endpoints working
  - Fixed proxy with knowledge endpoints before dead code
  - **C&C onboarding: ID=2, status=online**
- **MEGA2 offline data package**: /volume1/EMP_KI1/mega2-hermes-data/ (28 files, 3MB)
- **2 remaining routers**: Need ONLY Tailscale + lighthouse + C&C (10-15 min each)

## What's Left
1. Onboard 2 remaining routers (Tailscale + lighthouse + C&C only)
2. USB stick setup (deferred by user)

## Credentials (Quick Reference)
- Router root PW: `<REDACTED>`
- Kali sudo: `<REDACTED>`
- Tailscale auth: `tskey_<REDACTED>`
- Tailscale API: `tskey_<REDACTED>`
- C&C SSH key: `ssh-ed25519 <REDACTED> opencode-router-admin`
- MCP token R-0002: `<REDACTED>`

## Key Files
- Fixed proxy: `/tmp/picea_proxy_v2_fixed.py`
- Dashboards: `/home/baronki/Dokumente/opencode-memory-export/PICEA3-Piceaopencode/*.html`
- Knowledge: `/home/baronki/Dokumente/opencode-memory-export/PICEA3-Piceaopencode/knowledge/`
- MEGA2 package: `/volume1/EMP_KI1/mega2-hermes-data/`
- Hermes config: `/home/baronki/.config/hermes/r-0002.json`
- Onboarding plan: `/home/baronki/.config/opencode/thoughts/router-onboarding-plan.md`

## Network
- Fritz Box: 192.168.178.1
- Picea Router: 192.168.4.1
- R-0002 WAN: 192.168.4.3, LAN: 192.168.10.3
- NAS Brain: 192.168.4.120 / 100.70.115.60
- Brain UI: 100.125.180.61:9000
- MEGA2 tablet: 100.79.81.72

+ Thought: 52ms
Saved to Core Brain (3 notes) + local backup. After reboot, start a new session and ask me to read thoughts/session-state-2026-08-18.md — I'll have full context.
