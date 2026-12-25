# Tailscale Keys — Inventar

WICHTIG: Diese Datei enthält VERWEISE, keine Klartext-Secrets.
Die eigentlichen Secrets liegen in `tailscale-creds.txt` (chmod 600) im selben Ordner.

## Tailnet

- **Konto**: kiswarmkirouter@gmail.com
- **Identity**: pro Gerät separat, niemals State klonen (tailscaled.state ist gerätespezifisch).

## Credentials-Dateien

| Datei | Ort | Inhalt | Rechte |
|-------|-----|--------|--------|
| `tailscale-creds.txt` | `02-Tailscale-Keys/` + Laptop `~/.ssh/` | APITOKEN, AUTHKEY | 600 |
| `.picea-fleet-authkey` | NAS `/root/` | Reusable Fleet Pre-Auth-Key (90 Tage) | 600 |
| `picea_mcp` token-file | R-0002 `/etc/picea_mcp...` | MCP-Token | — |
| `picea_proxy.json` | je Gerät `/etc/` | Proxy-Config (identity, nicht klonen) | — |
| `lighthouse` Keys | je Gerät `/etc/` | Lighthouse-Keys (identity) | — |
| dropbear/uhttpd Keys | je Gerät `/etc/` | SSH/Webserver-Keys (identity, nicht klonen) | — |

## Pre-Auth-Key-Verwaltung (via API)

- Fleet-Key wurde via Tailscale API mit **capabilities scope** erstellt:
  `{"capabilities":{"devices":{"create":{...}}}}`
  → ohne capabilities kommt Fehler "exactly one capability scope must be populated".
- Gültigkeit 90 Tage. Bei Ablauf neuen Key via API generieren und in
  `/root/.picea-fleet-authkey` am NAS hinterlegen (danach Tunnel neu verbinden).

## Tailscale API

- Basis: https://api.tailscale.com/api/v2
- Token: in `tailscale-creds.txt` (hier nicht wiederholen).
- Geräte-IDs (für Routen-/Exit-Node-Approval per API):
  - R-0001 `gl-be6500-1`: 7217436171636987
  - R-0002 `gl-be6500-r0002`: 5653678055953213

## Exit-Node-Status prüfen

Exit-Node-Advertise ist nur über die **Admin API** zuverlässig ablesbar
(`advertised` / `enabled`), nicht über `tailscale status --json`.
Ziel nach Boot: `advertised + enabled = ['0.0.0.0/0','::/0']`.
