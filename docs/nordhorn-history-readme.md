# Picea Router + Nordhorn First-Customer System (history)

Preserved work from ~4 weeks (June–August 2026) setting up the GL.iNet
BE6500 OpenWrt router and the first end-customer Picea system in Nordhorn.

## Contents

- `GL-BE6500/` — router knowledge: OpenWrt/LuCI/wireless guides,
  API access, command reference, 11 kW solar inverter manual (PDF)
- `router-onboarding-plan.md` — the onboarding plan for R-0002
- `hermesskillforrouter.md` — Hermes skill for router control
- `picea-proxy-backup/` — complete backup of the running Nordhorn system
  (site P00058, controller R-0002 at 192.168.4.10):
  - `picea_proxy_v2.py` / `picea_web_noauth.py` — proxy API (:8890) and
    dashboard server (:8891)
  - `dashboards/` — 12 dashboards (Gesamtuebersicht, energy flow, expert
    system, error codes, log analysis, API tester, ...)
  - `knowledge/` — picea_rules.json, picea_experiences.jsonl (incident
    learning), watchdog config, rule proposals/changelog
  - `watchdog.sh`, `init.d_picea-proxy`, `picea_proxy_config.json` (JWT)

Related live project: `sahgreenki-lang/picea-fleet-blueprint` (private).
