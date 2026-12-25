# Tuya meter proxy handoff (2026-12-04)

## Status: DONE — read-only proxy + local dashboard + Hermes API live on the router

The app account is linked to the cloud project, all five `local_key`s are
retrieved, validated over the LAN, and a read-only proxy **v2.0.0** runs as a
procd service on `TCS_Ground_ZERO`. The web dashboard, local history and the
Hermes analysis API are all served by the router itself — **no internet, no
CDN, no cloud needed** for operation.

- Platform: **1 account / 5 devices linked** (picea-meters → Devices → Link App Account)
- Cloud: `/v1.0/users/<REDACTED>/devices` returns all 5 devices incl. `local_key`
- LAN: 5/5 meters answer DP_QUERY (retcode 0), old keys are dead, new keys work
- Proxy: `meter-proxy` procd service, `0.0.0.0:8077`, 5/5 reachable
- Dashboard: `http://192.168.150.1:8077/` (also via Tailnet `http://100.69.71.117:8077/`)
- Verified from the meter LAN and the Tailnet: all endpoints 200, non-GET 405, foreign peer 403
- Local history: 1 sample/meter/minute, append-only JSONL, 5-minute batch flush (flash-friendly)

## Meters (LAN 192.168.150.0/24, protocol 3.5, PID lp2kpvf31y4qgcvl, port 6668)

| dev_id | LAN IP | MAC | Cloud/app name |
|---|---|---|---|
| TUYA_DEVICE_ID_<REDACTED> | 192.168.150.150 | 20:f1:b2:82:37:92 | TCS1 Heizung |
| TUYA_DEVICE_ID_<REDACTED> | 192.168.150.207 | 20:f1:b2:82:3e:a0 | TCS1 VerbrauchHaus |
| TUYA_DEVICE_ID_<REDACTED> | 192.168.150.110 | 00:33:7a:41:79:95 | TCS1 Netzzuleitung |
| TUYA_DEVICE_ID_<REDACTED> | 192.168.150.209 | 20:f1:b2:82:3c:6e | TCS1 E-Laden |
| TUYA_DEVICE_ID_<REDACTED> | 192.168.150.216 | 20:f1:b2:82:37:d4 | TCS1VerbrauchGesamt |

Note: the app-side names are the authoritative assignment. An earlier
handoff draft had the names shifted by one device; the table above matches
what the Tuya app and the cloud API report today.

## Read-only proxy (router)

- Code: `/usr/lib/picea-tuya/meter_proxy.py` (+ `tuyalan.py`)
- Config: `/etc/picea-tuya/devices.json` (0600, dir 0700) — contains the local keys
- Init: `/etc/init.d/meter-proxy` (procd, enabled, `respawn 3600 5 5`, nice 10)
- Listen: `0.0.0.0:8077`, peer allowlist `127.0.0.1/32`, `192.168.150.0/24`,
  `192.168.8.0/24`, `100.64.0.0/10`; other peers get `403`
- Read-only by construction: only `DP_QUERY` is implemented, no DP-set path
  exists, and every non-GET method returns `405`

### Endpoints (GET, JSON)

```
/health                 service + cache state, reachable count
/meters                 all meters (decoded + raw dps, timestamps, stale flag)
/meters/<id|slug>       single meter, e.g. /meters/tcs1-netzzuleitung
/meters/<id|slug>/raw   single meter, raw dps only
```

Poll interval 15 s in the background; readers never touch the meters
directly, they read the cache (`age_s`, `stale`).

### DP mapping (confirmed by correlating LAN dps with cloud status codes)

| dp | meaning | scale |
|---|---|---|
| 1 | forward_energy_total | /100 kWh |
| 2 | reverse_energy_total | /100 kWh |
| 9 | power_total | 1 (W, as reported) |
| 12 | switch_prepayment | bool |
| 16 | switch | bool |
| 51 | active_energy_total | /100 kWh |
| 53 | power_factor | /100 |
| 56/57/58 | forward_energy_1/2/3 | /100 kWh |
| 59/60/61 | reverse_energy_1/2/3 | /100 kWh |
| 116 | status_text (e.g. `powerOff`) | — |
| 142 | alarm_set_2 | bool |
| 10, 13 | unknown (always 0 so far) | — |

Sanity check: `TCS1 Netzzuleitung` raw dp1 = 130 ↔ cloud
`forward_energy_total` = 130 ↔ proxy `forward_energy_total` = 1.30 kWh.

## Cloud project (Central Europe)

- Project: picea-meters, code `<REDACTED>`
- Access ID: `<REDACTED>`
- Access Secret + app UID: `/home/baronki/opencode-build/tuya-proxy/.env.tuya` (0600)
- Host: `<REDACTED>`
- Developer UID: `<REDACTED>`
- **App-account UID (the one that exposes devices): `<REDACTED>`**
  → `TUYA_APP_UID` in `.env.tuya`; `_device_list()` prefers it.
  The developer UID returns `1106 permission deny` for `/v1.0/users/<uid>/devices`.
- `tuya_cloud.py devices|keys` works; `keys` honours `TUYA_KEYS_FILE`
  (default path is the Termux one).

## How the link was achieved (repeatable)

1. Chrome on the tablet, logged into `eu.platform.tuya.com`, project open.
2. `POST /micro-app/cloud/api/v3_3/app/oauth` (same-origin fetch, cookie +
   `csrf-token` header, body `{cappId, region:"EU"}`) → `result` token.
3. QR payload `tuyaSmart--qrLogin?token=<token>` rendered locally with
   `qrcode`, pushed under a **unique** filename, MediaStore-scanned.
4. Tuya app → Scan → Album → pick the QR → "Confirm login" (consent checkbox,
   then button at ~(597,847) on 1200x2000).
5. `POST /micro-app/cloud/api/v3_3/app/oauth/result` `{token,cappId,region}`
   → `ticket`.
6. **Bind (this was the missing step):**
   `POST /micro-app/cloud/api/v5_1/user/bind`
   body `{projectCode, ticket, qrCode:<token>, region:"EU"}` → user id.
7. Device list: `GET /v1.0/users/<app_uid>/devices`.

The platform "Add App Account" button is a popover trigger that never opened
for synthetic clicks (content container partly off-screen, empty React
handler at the leaf). Calling the two API endpoints directly is the reliable
path and needs nothing but the logged-in tab.

## Pitfalls worth keeping

- Router `python3-light` has **no `encodings.idna`**: `socket.create_connection`
  and `TCPServer.server_bind` (via `getfqdn`) both raise
  `LookupError: unknown encoding: idna`. Fixed by using a bytes host in
  `tuyalan.connect()` and overriding `server_bind()` in `meter_proxy.py`.
- Cloud only reports the public IP; LAN IPs are the fixed map in
  `make_router_config.py`.
- `local_key`s are 16 chars and can contain backticks, `$`, `~`, `#`, `|`, `[`,
  `{`. Never pass them through a shell — read them from JSON.
- Album picker caches images per filename → always push a new filename.
- Chrome background tab freezes CDP; foreground Chrome before `Runtime.evaluate`.
- `28841101` = API not subscribed (e.g. `/v1.0/iot-03/device-groups`);
  `1106` on `/v1.0/users/<uid>/devices` = wrong UID (developer, not app account).

## Files

Host (`/home/baronki/opencode-build/tuya-proxy/`):
- `meter_proxy.py` — read-only HTTP proxy (deployed to router)
- `tuyalan.py` — Tuya 3.5 LAN client, read-only (deployed alongside)
- `meter-proxy.init` — procd init script
- `make_router_config.py` — builds the router config from the key dump + LAN map
- `devices.example.json` — config template, no secrets
- `devices.keys.json` (0600) — cloud dump with names + keys
- `router-devices.json` (0600) — last deployed router config
- `devices.lan.json` (0600) — local/127.0.0.1 test config
- `.env.tuya` (0600) — cloud creds + app UID
- `tuya_cloud.py` — signed cloud client (`whoami|probe|devices|keys`)
- `tuya_applink.py` — older platform oauth helper (cookie replay, unreliable)

Router:
- `/usr/lib/picea-tuya/meter_proxy.py`, `/usr/lib/picea-tuya/tuyalan.py`
- `/etc/picea-tuya/devices.json` (0600)
- `/etc/init.d/meter-proxy` (enabled)

## Access

- Router: `sshpass -e ssh root@192.168.150.1` with `SSHPASS` from the user's
  vault; also `100.69.71.117` (Tailnet). OpenWrt 23.05-SNAPSHOT, aarch64,
  Python 3.11.7 + cryptography 41.0.7.
- Tablet: `MEGA2WFEEA003660`, adb over USB, CDP via
  `adb forward tcp:9222 localabstract:chrome_devtools_remote`
- Meter LAN: `TCS_Ground_ZERO` `192.168.150.0/24`, host `sentinel3kali` `.177`

## Safety / rules

- No pairing, factory reset or meter state change was performed. All device
  traffic was DP_QUERY (status read) only.
- Secrets stay on the host (`0600`) and the router (`0600`, dir `0700`); they
  are not in git and not in any doc.
- Meter data is local/Tailnet only. No third-party upload.
