# N-Tunnel — Egress-Aggregation über Tailscale-Exit-Router

Netzwerk-Doku + Betriebsanleitung. Stand: 2026-08-16.

## Ziel

Die NAS bringt ihren Internet-Egress über **mehrere Exit-Router gleichzeitig**
(R-0001 Berlin, R-0002 Nordhorn). Per ECMP werden Flows per 5-Tupel-Hash über die
Router verteilt → echte Bündelung. Ein einzelnes tailscaled kann das NICHT (nur
EIN konfigurierter Exit Node, zweite Instanz kollidiert auf table 52).

## Lösung: ein netns pro Exit-Router

```
                    +---------------- NAS (Debian 12) ----------------+
Docker/VM  ──srcRule 5272/5273──> main/eth0                           │
                                   │                                  │
NAS-Eigen  ──Rule 5275: from all lookup 200  ──ECMP table 200────────┤
                                   │                                  │
   ┌───────────────────────────────┼──────────────────────────────┐   │
   │ tun1 (netns)                 │ tun2 (netns)                 │   │
   │ veth-fleet1 10.200.1.1/30   │ veth-fleet2 10.200.2.1/30   │   │
   │ peer 10.200.1.2              │ peer 10.200.2.2              │   │
   │ tailscaled --tun=tailscale0  │ tailscaled --tun=tailscale0  │   │
   │  -> gl-be6500-1 (R-0001)     │  -> gl-be6500-r0002 (R-0002) │   │
   └───────────────┬──────────────┘ └──────────────┬────────────┘   │
                   │                               │                │
        R-0001 Berlin (100.96.141.9)    R-0002 Nordhorn (100.105.69.21)
        exit node                       exit node
```

Jede netns hat:
- eigenen IP-Stack, eigene table 52, eigene tailscaled-Instanz (eigener state,
  eigener socket, eigener Listen-Port) → keine Kollisionen.
- Default-Route über das veth-Paar (Bootstrap) und DNS 8.8.8.8/1.1.1.1.
- `tailscale --socket=/run/tailscale-tunN.sock up --exit-node=<IP>`

## Dateien

| Datei | Zweck |
|-------|-------|
| `/usr/local/sbin/picea-fleet-tunnels.sh` | idempotenter Builder (Konfig unten) |
| `/etc/picea-fleet-tunnels.conf` | Tunneldefinitionen |
| `/etc/systemd/system/picea-fleet-tunnels.service` | Boot-Unit (oneshot, RemainAfterExit, Restart on-failure) |
| `/root/.picea-fleet-authkey` | Fleet Pre-Auth-Key (reusable, 90d) |

Konfig-Format (`/etc/picea-fleet-tunnels.conf`): eine Zeile je Router
```
tun1 gl-be6500-1 1
tun2 gl-be6500-r0002 2
```
Skalierung: weitere Zeile `tun<idx> <hostname> <weight>` + Skript-Lauf.

## Aktuelle Konfiguration (live)

```
CONF        /etc/picea-fleet-tunnels.conf
TABLE       200
RULE_ECMP   5275  from all lookup 200
RULE_BOOT   5274  from 10.200.0.0/16 lookup main
RULE_DOCKER 5273  from 172.16.0.0/12 lookup main
RULE_VM     5272  from 192.100.0.0/16 lookup main
NETS_PREFIX 10.200
```

`picea-fleet-tunnels.conf` (live):
```
tun1 gl-be6500-1 1
tun2 gl-be6500-r0002 2
```

## Network-State (live, verifiziert)

`ip rule`:
```
5272: from 192.100.0.0/16 lookup main
5273: from 172.16.0.0/12 lookup main
5274: from 10.200.0.0/16 lookup main
5275: from all lookup 200
```

`ip route show table 200`:
```
default proto static
  nexthop via 10.200.1.2 dev veth-fleet1 weight 1
  nexthop via 10.200.2.2 dev veth-fleet2 weight 2
10.200.1.0/30 dev veth-fleet1 proto static scope link
10.200.2.0/30 dev veth-fleet2 proto static scope link
172.17.0.0/16 dev docker0 proto kernel scope link src 172.17.0.1
172.18.0.0/16 dev br-bbe89aa9931a proto kernel scope link src 172.18.0.1
172.20.0.0/24 dev br-73a6d358316d proto kernel scope link src 172.20.0.1
192.168.4.0/24 dev eth0 proto kernel scope link src 192.168.4.120
192.168.10.0/24 dev eth1 proto kernel scope link src 192.168.10.201
239.0.0.0/8 dev eth0 scope link
```

`ip netns list`: tun1 (id 0), tun2 (id 1)

Tailscale-Instanzen:
- main: `nas-dxp4800plus` 100.70.115.60
- tun1: `picea-fleet-tun1` 100.127.100.67 → gl-be6500-1 (R-0001)
- tun2: `picea-fleet-tun2` 100.104.126.123 → gl-be6500-r0002 (R-0002)

NAT (nur Bootstrap-Kontrolle, kein globales SNAT nötig):
```
iptables -t nat -A POSTROUTING -s 10.200.0.0/16 -j MASQUERADE
```

## Betrieb

Skript manuell (idempotent — auch nach Boot/Config-Änderung jederzeit laufen lassen):
```bash
/usr/local/sbin/picea-fleet-tunnels.sh
```
systemd:
```bash
systemctl start|stop|restart picea-fleet-tunnels
systemctl status picea-fleet-tunnels
systemctl enable picea-fleet-tunnels   # Boot
```

Prüfen (gesunde Instanz):
```bash
# Exit-Router in netns sichtbar + verbunden?
ip netns exec tun2 timeout 8 tailscale --socket=/run/tailscale-tun2.sock status
# Egress-Test pro Tunnel:
ip netns exec tun1 timeout 8 curl -s --max-time 6 --resolve api.ipify.org:443:104.26.10.228 https://api.ipify.org
ip netns exec tun2 timeout 8 curl -s --max-time 6 --resolve api.ipify.org:443:104.26.10.228 https://api.ipify.org
```

## Bekannte Fallstricke

- **WARN "x nicht im Tailnet"** im Skript ist eine Race beim Peer-Lookup (Peer noch
  nicht aufgelöst). Der gesetzte ExitNode bleibt dann bestehen; einfach nochmal
  laufen lassen oder 5 s warten — der Tunnel ist trotzdem aktiv.
- **`tailscale set --hostname` ohne `--socket`** benennt den MAIN-Node um →
  IMMER `--socket=/run/tailscale-tunN.sock` mitgeben.
- **Exit-Node-Advertise ist boot-flüchtig** (R-0002): `/etc/rc.local` Retry
  `until tailscale set --advertise-exit-node; sleep 3; n<10`. Check über Admin-API.
- **Container/VM dürfen nicht in die Tunnel**: daher RULE_DOCKER (172.16/12) und
  RULE_VM (192.100/16) → main. Sonst kaputt (Firefox-Fix, 2026-08-16).
- `ip route get ... from 172.17.0.3` zeigt unreachable → Red Herring, egal.
- Router-Egress IP aktuell für beide: 47.64.115.110 (beide hinter Berlin). Nach
  <REDACTED> unterscheiden sich die Egress-IPs (realer Bündelungstest).

## Geplante Tests

1. Realer Aggregationstest nach R-0002→Nordhorn (Egress-IPs unterscheiden sich):
   parallel iperf3 über beide Router vergleichen.
2. MPTCP-Test (net.mptcp.enabled=1) für Single-Flow über N Tunnel.
