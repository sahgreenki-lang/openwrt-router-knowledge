# Security & secrets policy

This repository is a **knowledge archive only**. It deliberately contains no:

- router root passwords or Wi-Fi PSKs
- Tailscale authkeys / API tokens
- GitHub / HuggingFace / MiniMax / Tuya API credentials
- `local_keys`, device IDs or JWTs
- SSH private keys, TLS certificates, dropbear/uhttpd host keys
- golden configuration tarballs (`*.tar.gz` under `~/openwrt-blueprint` stay local/offline)

All values are replaced with `<REDACTED>` or `<PREFIX>_<REDACTED>`.

## Where credentials actually live (references only, on the operator host)

- `~/picea-fleet-blueprint/configs/CREDENTIALS.md` (mode 0600) — GitHub, KI-Mesh, MCP, router section
- `~/Dokumente/CREDENTIAL-LOCATIONS.md` — map of credential locations (no values)
- `~/picea-fleet-blueprint/scripts/router-ssh.sh` — reads router password from CREDENTIALS.md at runtime
- `~/.ssh/tailscale-creds.txt`, `~/Dokumente/PICEA-Infrastruktur/02-Tailscale-Keys/` (mode 0600)
- `~/opencode-build/tuya-proxy/.env.tuya` (mode 0600)
- `~/openwrt-blueprint/*.tar.gz` — offline golden tarballs (identity material, never publish)

## Before contributing

Run a secret scan on any new file (e.g. `gitleaks`, `trufflehog`, or grep for
`ghp_`, `sk-`, `tskey-`, `eyJ`, `BEGIN PRIVATE KEY`, `option key`, `password`).
