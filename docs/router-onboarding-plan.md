# Router Onboarding Plan — Remaining 2 OpenWrt Routers (Simplified)
> Created: 2026-08-18 | Status: PREPARATION (awaiting physical connection)

## Scope: Tailscale + Lighthouse ONLY
- **NO** proxy, web, MCP, dashboards, knowledge files, fleet registry
- Only: Tailscale exit node + lighthouse signal
- Same Endkunde: **Roest, Scillpkamp 3, Nordhorn**
- Same site_id: **P00058**
- Same root password: `<REDACTED>`
- IPs via DHCP (will discover when connected)

## What We Need Per Router
- [ ] **Router 1**: hostname (e.g., gl-be6500-r0001), LAN IP (from DHCP), MAC (discover on-site)
- [ ] **Router 2**: hostname (e.g., gl-be6500-r0003), LAN IP (from DHCP), MAC (discover on-site)
- [ ] Confirm Tailscale auth key still valid: `tskey_<REDACTED>`

---

## Onboarding Steps (Per Router)

### Phase 1: Network Access
1. Physically connect Kali to router's LAN port
2. Discover router IP: `ip neigh` or DHCP lease
3. Verify reachability: `ping <ROUTER_IP>`

### Phase 2: SSH & Tailscale
4. SSH: `ssh root@<ROUTER_IP>`
5. Install Tailscale (if not present):
   ```bash
   opkg update && opkg install tailscale
   ```
6. Start Tailscale:
   ```bash
   tailscale up --authkey=<REDACTED><REDACTED> --hostname=<HOSTNAME> --advertise-exit-node
   ```
7. Verify: `tailscale status`, `tailscale ip -4`

### Phase 3: Lighthouse
8. Check if lighthouse already running: `ps | grep lighthouse`
9. If not, deploy lighthouse script + keys
10. Create init.d script, enable + start

### Phase 4: Firewall (if needed)
11. Add tailscale0 to LAN zone:
    ```bash
    uci add_list firewall.@zone[1].network='tailscale0'
    uci commit firewall
    /etc/init.d/firewall restart
    ```

### Phase 5: Boot Persistence
12. Add rc.local exit node boot hook (until-loop pattern)

### Phase 6: C&C Onboarding
13. Register in C&C:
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
        "endkunde_name": "Roest",
        "endkunde_address": "Scillpkamp 3, Nordhorn",
        "mac": "<MAC>"
      }'
    ```
14. Add C&C SSH key to router:
    ```bash
    # Same key for all routers
    echo "ssh-ed25519 <REDACTED> opencode-router-admin" > /etc/dropbear/authorized_keys
    chmod 600 /etc/dropbear/authorized_keys
    ```
15. Trigger health check:
    ```bash
    curl -X POST http://100.125.180.61:9000/api/routers/<ID>/check
    ```

---

## Source Files
- Lighthouse script: `/home/baronki/Dokumente/opencode-memory-export/PICEA3-Piceaopencode/backup_r0001_2026-08-10/root_picea_picea_lighthouse.py`
- Lighthouse keys: `/home/baronki/Dokumente/opencode-memory-export/PICEA3-Piceaopencode/` (lighthouse keys)

## Credentials
- Root password: `<REDACTED>`
- Tailscale auth key: `tskey_<REDACTED>`
- C&C SSH key: `ssh-ed25519 <REDACTED> opencode-router-admin`

## Estimated Time Per Router
~10-15 minutes (Tailscale + lighthouse + C&C only)
