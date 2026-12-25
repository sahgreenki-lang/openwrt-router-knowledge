# OpenWrt-relevante Abschnitte aus MASTER-RECOVERY (opencodememory44.md)

## 4. Tuya three-phase meters — completed project (Dec 2–4)

- Goal achieved: five "Intelligent Three Phase Meters" reverse-engineered; read-only local proxy on the OpenWrt router;
  data stays local/Tailnet-only; Hermes ("Home Sentinel") can consume/evaluate it via a stdlib adapter.
- Network: meter LAN `TCS_Ground_ZERO` `192.168.150.0/24`; sentinel3kali `192.168.150.177` (+ `.247`);
  router `192.168.150.1` = `192.168.8.123`, tailnet `100.69.71.117`; OpenWrt 23.05-SNAPSHOT aarch64,
  Python 3.11.7 + cryptography 41.0.7, ~6.3 GB overlay free, dropbear (use `scp -O`, no sftp).
  Router SSH root — password stored transiently by user, never in notes.
- Meters (protocol 3.5, port 6668, PID `lp2kpvf31y4qgcvl`):
  `TUYA_DEVICE_ID_<REDACTED>` .150, `TUYA_DEVICE_ID_<REDACTED>` .207, `TUYA_DEVICE_ID_<REDACTED>` .110,
  `TUYA_DEVICE_ID_<REDACTED>` .209, `TUYA_DEVICE_ID_<REDACTED>` .216. Cloud names differ from old handoff mapping
  (cloud: `bf5f8033…`=TCS1 Heizung, `bf5e03b4…`=TCS1 Netzzuleitung) — trust cloud-to-app assignment, and keep LAN IPs in config
  (cloud IP field is public `47.64.114.122`).
- Cloud project `picea-meters` (`<REDACTED>`, Access ID `<REDACTED>`, `<REDACTED>`);
  secrets in `~/opencode-build/tuya-proxy/.env.tuya` (0600). IoT Core subscribed; app account `sahgreenki@gmail.com` linked.
- Binding chain (the "Add App Account" button never opened a modal — off-screen AntD at x=-502; direct SPA API was used):
  `POST /micro-app/cloud/api/v3_3/app/oauth` → token → local crisp QR → Tuya app album-scan + Confirm →
  `POST .../app/oauth/result` → ticket → `POST .../v5_1/user/bind` `{projectCode,ticket,qrCode,region}` → OK.
  Platform then confirms "1 accounts have been added, with a total of 5 devices linked".
  **Critical gotcha:** Google Photos picker cached the QR under a reused filename → old token → "expired";
  always push a unique name (`qrplat-<timestamp>.jpg`) and re-scan MediaStore. `thingSmart--qrLogin` vs `tuyaSmart--qrLogin`
  prefix was a red herring. Deep links `tuyaSmart://` do not work.
- `local_keys` only from app UID `<REDACTED>` via `/v1.0/users/<uid>/devices` (developer UID `<REDACTED>`
  gives 1106). All five validated read-only over LAN (handshake OK, retcode 0, 17 dps). Never pass local_keys through a shell
  (they contain backticks, `$`, `~`, `#`, `|`) — read from JSON.
- DP map: 1=forward_energy_total/100, 2=reverse_energy_total/100, 9=power_total, 12=switch_prepayment, 16=switch,
  51=active_energy_total/100, 53=power_factor/100, 56–58=forward_energy_1..3/100, 59–61=reverse_energy_1..3/100,
  116=status_text, 142=alarm_set_2; dps 10/13 unconfirmed; dp116 seen as "powerOff".
- Proxy `meter_proxy.py` v2.0.0 on router: `/usr/lib/picea-tuya/`, keys `/etc/picea-tuya/devices.json` (0600),
  procd `/etc/init.d/meter-proxy` (START=95, respawn 3600 5 5), bind `0.0.0.0:8077`, poll 15 s.
  Routes `/health`, `/meters`, `/meters/<id|slug>`, `/meters/<id|slug>/raw`, history JSONL (append-only 0600, 5-min flush),
  stats, embedded local dashboard (no CDN, verified via Chromium `--dump-dom`), Hermes adapter (stdlib, raw-socket bytes-host,
  LAN→Tailnet fallback). Peer allowlist: loopback, `192.168.150.0/24`, `192.168.8.0/24`, `100.64.0.0/10`;
  everything except GET → 405; no DP-set code present. Verified from LAN and Tailnet, 5/5, 30 s stable.
- OpenWrt trap: `python3-light` lacks `encodings.idna` → `socket.getaddrinfo` and `TCPServer.server_bind` die with LookupError;
  fixed with bytes-host socket + `server_bind()` override. `28841101` = API not subscribed; `1108` alone is not a path signal.
- Docs: `~/opencode-build/tuya-proxy/HANDOFF.md`, `~/picea-fleet-blueprint/docs/KNOWLEDGEBASE.md` §7,
  `memory/session-summaries.md`; archive `~/tuya-proxy-handoff-2026-12-04b.tar.gz`;
  brain notes `970f0588-…` (handoff), `be96df66-…` (final), `836e5b40-…` (Hermes blueprint).


---

## 6. Historical Sentinel3kali / Nordhorn background (superseded IPs, patterns still useful)

- OmniRoute proxy v3.8.50 global npm, daemon `:20128`, runtime `~/.omniroute/` intact,
  `OMNIROUTE_ALLOW_PRIVATE_PROVIDER_URLS=true`, register key `~/.credentials/omniroute-register-key.txt` (0600,
  active `sk_<REDACTED>…`, old `sk_<REDACTED>…` obsolete). Verify `GET /v1/models` + `POST /v1/chat/completions` model `auto`.
- `codex` 0.151.0: `model="auto"`, provider omniroute, `wire_api="responses"` (chat broken in 0.151). `kimi-code` 0.39.1:
  `omniroute-auto` provider, ctx 262144. Tunnel watchdog `~/.local/bin/picea-tunnel-watchdog.sh`, systemd user timer every 120 s,
  forwards tablet `:9999`→NAS MCP, `:11434`→NAS Ollama.
- Nordhorn / TCS2 (2026-09-30): laptop on SSID `TCS2` `192.168.8.125`, gateway GL-BE6500 `nordhorntcs2`
  (`100.74.50.22`), WAN FritzBox `192.178.151`→`192.168.178.1`. Mesh was down then; router in factory state (no `/root/picea`,
  no proxy :8890–8893). Inverter DHCP/SmartESS/Modbus RTU, offsite backup `picea-backup.sh` push-failed since 2026-08-30
  were open items — check current state before acting on them.
- NAS tool-server fixes live on NAS (`/mnt/TCS1/KI/picea-tool-server`), not in local git. Local
  `~/picea-fleet-blueprint` has uncommitted/untracked Picea Local icon work — do not disturb or reset it.


---

## 18. 2026-12-23 — N5Pro brain core outage & repair (Docker failed to start at boot)

- Symptom: all brain endpoints on `100.102.110.4` / `192.168.150.207` timed out; `tailscale status` showed `truenas-scale` offline, last seen `2026-12-23T17:15:03.1Z`. Whole NAS was down, not a single container.
- Physical/network recovery: N5Pro answered ping again on LAN (~18:10 UTC) after WoL attempts via UDP + `etherwake` installed on the GL-iNet router `192.168.150.1` (`MAC 38:05:25:37:c5:d6`, DHCP reservation `192.168.150.207`). SSH `root@192.168.150.207` worked; `br21` is the Windows 11 VM worker channel (`192.168.151.1/24`, DOWN — normal when no VM worker needs it).
- Root cause on host: `docker.service` inactive/dead; `midclt call docker.status` → `{"status":"FAILED","description":"Application(s) have failed to start: [EFAULT] Unable to determine default interface"}`. At boot `09:27:42` middlewared tried docker startup before DHCP/default route on `eno1` was active (route appeared `10:10:55`), `StartLimitBurst=1` prevented retry. ZFS pools `TCS1` and `TCS_KI_DATEN` were ONLINE with no errors; all `TCS1/ix-apps/*` datasets intact but `canmount=noauto`, unmounted.
- Repair (no config or data changes): over SSH on NAS:
  1. `midclt call docker.fs_manage.mount` — mounted `TCS1/ix-apps` recursively on `/mnt/.ix-apps`
  2. `midclt call service.start docker` → `True`; `docker.status` → `RUNNING`
  3. `docker compose -f /mnt/TCS1/KI/picea-mcp-kit/docker-compose.yml up -d --force-recreate --no-deps codebase-memory` — fixed `picea-mcp-codebase-memory` restart loop (`McpError: Connection closed` on initialize after boot mount race); recreating the container cleared it.
- Verified (all 200): `:8421/health`, `:11444/api/mcp/health` (27 tools, `system_health` ok), `:8422/v3/wiki/list` POST (`code:0`), `:8431/api/v1/fs/tree` (Bearer), `:7801/api/health`, `:30068/api/tags`, `:8420/health`, `:8096/health`, `:8093/sse`, `:8094/sse`; 20 containers up; `tailscale status` direct `100.102.110.4` / `192.168.150.207:44124`.
- Local cleanup: refreshed stale `~/.ssh/known_hosts` entry for router `192.168.150.1` (new ED25519 key verified via its own password auth); `~/picea-fleet-blueprint/scripts/router-ssh.sh` works again.
- Open risk: if the NAS boots before `eno1` DHCP default route is up, docker startup can fail once again with `Unable to determine default interface`; recovery command sequence above is the fast fix. No credentials/tokens in this section.

---

## 5. Kaarst Mac mesh + 1M-context models — deliverable for Heilbronn

- Serving host: `mac-kaarst-annette` (`100.104.188.36`, user `annettegeiss`, 48 GB M5 Pro), Ollama `0.40.21`
  bound `0.0.0.0:11434`, no auth, OpenAI-compatible `/v1`, 14 models / 12 chat-capable.
  Runs tailscale with `--tun=userspace-networking` (can receive, no outbound route; SOCKS5 `127.0.0.1:1055`
  added persistently to `~/Library/LaunchAgents/sh.brew.tailscaled-user.plist`). **Must not sleep** — it is now the
  inference host for three machines; set Energy → Prevent automatic sleeping or `caffeinate -is`.
- 1M models pulled: `huihui_ai/qwen2.5-1m-abliterated:7b-instruct-q4_K_M` (4.7 GB, abliterated, ~986K ctx)
  and `satgeze/ornith-9b-1m:q5_k_m` (7.4 GB, 1M ctx, not labeled abliterated). No model found that is both
  explicitly abliterated and a modern 1M Ornith/LFM/Spark — LFM max 256K; Spark/Muse 816B cloud-only;
  `codecraftersllc/ornith-1.5-35b-a3b-abliterated` is 256K.
- Six Modelfile presets at `~/picea/modelfiles/` on the serving Mac: `qwen25-1m-256k` / `-512k` / `-1m`
  and `ornith-9b-1m-256k` / `-512k` / `-1m` with `num_ctx` 262144 / 524288 / 1010000,
  `temperature=0.7`, `top_p=0.9`. 256k/512k safe on 48 GB; full 1M KV cache may OOM/swap.
- Mesh kit (mirrored locally to `~/Dokumente/picea-kaarst-backup-20261213/`, tarball + extracted, 700/600):
  `picea/mesh/mesh.env`, `bin/picea-curl`, `bin/picea-ov`, `bin/picea-tools`, `bin/picea-onboard.sh`,
  `ONBOARD-PROMPT.md`, `PROMPT-REMOTE-OLLAMA.md`, `kaarst-provider.json`, both `*-onboard.json`,
  `.config/opencode/AGENTS.md`, `.config/opencode/opencode.json`, `.hermes/PICEA_KNOWLEDGE/MESH.md`.
  `MESH_SOCKS=-` means direct routing (tun-mode Macs); env value overrides mesh.env. `picea-ov` uses the agent key from onboard JSON;
  `picea-tools` wraps the 27 NAS MCP tools.
- **Remote-Ollama prompt** (also `~/Dokumente/picea-kaarst-mac2-remote-ollama-prompt.md`): add a separate provider id
  `kaarst` (`@opencode/ai/providers/openai-compatible`, baseURL `http://100.104.188.36:11434/v1`) with 12 aliases;
  do NOT repoint the consumer's local `ollama` provider. Merge via python `json` (preserve `$schema`, mcp servers, all keys);
  config changes apply live, do not restart OpenCode. Prove with:
  ```
  opencode models | grep '^kaarst/'            # 12 lines
  opencode run --standalone -m kaarst/ornith-1m-256k "Reply with exactly: MESH-OK"   # MESH-OK
  ```
  Aliases: `qwen4-35b` → `qwen4-35b-a3b-abliterated:q4_K_M` (36 GB, ctx 131072);
  `ornith-1m-{256k,512k,1m}` → `ornith-9b-1m-{256k,512k,1m}:latest` (ctx 262144/524288/1010000, output 16384);
  `ornith-9b` → `satgeze/ornith-9b-1m:q5_k_m`; `qwen25-1m-{256k,512k,1m}` → `qwen25-1m-{...}:latest`;
  `qwen25-abliterated` → `huihui_ai/qwen2.5-1m-abliterated:7b-instruct-q4_K_M` (ctx 32768);
  `qwen3-vl-8b`, `qwen3-vl-8b-instruct` → `qwen3-vl:8b{, -instruct}` (ctx 131072);
  `ov-intent` → `guoxuter/ov_intent_analysis_sft:v7_q8` (tools false, ctx 8192).
  Preflight: `hostname; sw_vers -productVersion; tailscale status | head -20; curl -sS -m 10 http://100.104.188.36:11434/api/tags | head -c 300`.
  If consumer runs `userspace-networking`, there is no route to `100.x` and OpenCode's HTTP client cannot use SOCKS —
  stop and tell the operator to switch to Tailscale.app (system extension). `ECONNREFUSED` after prior success = serving Mac asleep.
  Concurrent consumers queue — slow is expected, errors are not. Never modify the serving Mac from consumers.
- **Target Macs — here in Heilbronn:** `mac-mini-von-wilfried` (`100.117.146.65`) and
  `macbook-air-von-annette` (`100.126.2.48`), both online, SSH closed, Ollama localhost-only → prompt must be pasted locally.
  `opencode-kaarst-nb` already onboarded on the Air with `kaarst/qwen25-1m-256k` (direct tun), agent note `7d9dfbaf-…`.
  Onboarding: `bin/picea-onboard.sh <agent-name> "coding-agent" "kaarst/<alias>" "<description>"`, require `all_ok: true` from
  `/api/ki/verify/<agent-name>`. Agent name format `opencode-<short-hostname>` lowercase.
- Router side: `gl-be9300-kaarst` (`100.121.175.96`, Starlink site) had a LAN collision — Android peer Power Armor 19T
  advertised `192.168.8.0/24`, Tailscale rule `5270: from all lookup 52` pulled LAN into the tunnel. Durable fix
  (2026-12-14/15, brain note `4a3dae53-a56e-4c6b-9fd5-b428760392fc`): `ip rule add pref 1200 to 192.168.8.0/24 lookup 200`
  + table-200 route `dev br-lan`, persisted in `/etc/rc.local` (backup `rc.local.bak-20261214`) with wait-for-br-lan and
  table-52 re-pin. Verified under forced bad route; LAN/SSH/HTTP/printer OK, tailnet SSH OK, WAN via eth0.
- Kaarst brain notes: `5a257f1c-…` (onboarding, SOCKS fix), `75fe6ba5-…` (mesh kit), `628e8760-…` (provider prompt),
  `4811e6ba-c17f-4b95-811b-e1adffc552a7` (departure handoff), `4a3dae53-…` (router guard).

