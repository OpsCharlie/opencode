---
name: ha-mcp
description: "Use this skill when working with Home Assistant and its MCP server (ha) from OpenCode: enabling or debugging the ha MCP server connection, calling ha tools (search, system health, logs, integration/helper/entity inspection, config set/get), managing Home Assistant automations, scripts, scenes, helpers, dashboards, energy preferences, Bluetooth devices, and reading Home Assistant configuration from the host via SSH. Covers setup, privacy rules, gotchas, and best practices for agent-based interaction with Home Assistant."
compatibility: opencode
---

## What I do

- Document the complete Home Assistant + ha-mcp setup for this workspace
- Explain how to enable/connect and use the HA MCP server (off by default) from OpenCode
- Explain how to use HA MCP tools from OpenCode agent context
- Reference HA system health, entity search, service listing, and configuration tools
- Document durable HA gotchas, known non-issues, and remaining warnings
- Provide examples of calling HA tools via `tools.ha.*` (only while `ha` is connected)

## When to use me

Use this skill when:
- Working with the Home Assistant MCP server (ha-mcp) from OpenCode
- Calling HA tools such as `ha_search`, `ha_get_system_health`, `ha_get_overview`, `ha_get_logs`, `ha_config_set_helper`, or `ha_config_set_automation`
- Need to know HA connection details (URLs, SSH alias, versions, installation type — looked up locally, never committed)
- Setting up or debugging agent-based interaction with Home Assistant
- Investigating HA issues on the Home Assistant host (SSH access)
- Managing Bluetooth, dashboards, Energy preferences, integrations or helpers

Always load the HA best-practices skill (`ha:home-assistant-best-practices`) before making config changes. From `execute` (requires `ha` connected), call `await tools.ha.ha_get_skill_guide()` and read the matching reference file via `await tools.ha.ha_get_skill_guide({ file: "references/..." })`. It returns `{ success, content, ... }` (text is in `.content`, not a bare string).

## Enabling HA MCP (default disabled)

The `ha` MCP is **`"disabled": true` by design** in `opencode_template.json` and
`~/.config/opencode/opencode.json` — the user keeps it off by default and only enables it when
needed. While it is disabled, OpenCode does **not** connect and `tools.ha.*` is **not** available,
even though the ha-mcp service itself is running on the HA host. Never treat `"disabled": true`
as a bug or flip it to `false` permanently in config files.

To use HA MCP tools:

1. **Check status first**:
   ```bash
   opencode mcp list
   ```
   - If `ha` already shows `connected`, the user enabled it — use it. Do not disconnect a
     connection the user made without asking.
2. **Connect only for the current runtime (config stays `disabled: true`)** — ask the user before
   connecting unless they already asked you to enable/use the HA MCP:
   ```bash
   opencode api post /api/experimental/mcp/ha/connect
   ```
   This overrides `"disabled": true` at runtime **until OpenCode restarts** and does not edit
   `opencode.json`.
3. **Verify tools are available** before calling them:
   - Confirm `opencode mcp list` shows `✓ ha connected`.
   - In `execute`, run `search({ namespace: "ha" })` to get exact tool paths and argument schemas.
     If an already-open session does not list `ha` tools yet, reconnect or open a fresh session
     after connecting.
4. **Disconnect when done** if you connected it (restores default off state for this runtime and
   removes its tools until reconnected):
   ```bash
   opencode api post /api/experimental/mcp/ha/disconnect
   ```

For non-MCP tasks (reading YAML on the HA host via SSH), you do not need to connect the `ha` MCP
at all.

## Privacy rules (public repo — read first)

**This file lives in `OpsCharlie/opencode`, which is a PUBLIC GitHub repository.** Therefore it
deliberately contains **no** LAN IPs, URLs, SSH hostnames, MAC addresses, device IDs, location,
or home-specific entity names.

- Look private values up **locally at runtime** when needed:
  - `~/Projects/homeassistant/AGENTS.md` — local-only setup guide (not a git repo; holds host SSH
    alias, LAN URLs, adapter/device details, incident history).
  - `~/.ssh/config` — SSH aliases and hostnames.
  - `~/.config/opencode/opencode.json` — active config (`mcp.servers.ha`).
- `<ha-host>` in commands below is a placeholder for the SSH alias from `~/.ssh/config` or
  `~/Projects/homeassistant/AGENTS.md` (resolve it before running `ssh`).
- **Never commit, paste into GitHub issues/PRs, or print into shareable logs**: the contents of
  `~/.local/secrets/ha_url` (full URL including secret path token), HA long-lived tokens, LAN IPs,
  MAC/device IDs, or home-specific entity IDs. Never run `cat` on `ha_url` just to inspect it.

## HA Setup Facts

Snapshot verified 2026-12-29 — versions, paths, and state are volatile; verify live before relying on them.

- **HA version**: Core 2026.12.2
- **Installation**: Home Assistant Container (Docker, privileged, host network)
- **Container**:
  - `cap_add: NET_ADMIN, NET_RAW`
  - `volumes`: `./config/:/config`, `/etc/localtime:/etc/localtime:ro`, `/run/dbus:/run/dbus:ro`
  - Host `bluez` installed; `bluetooth.service` active; USB Bluetooth adapter `hci0` (`UP RUNNING`)
- **Host**: Linux host accessed via SSH (alias in `~/.ssh/config` / `~/Projects/homeassistant/AGENTS.md`; use `<ha-host>` below)
- **Path**: `/opt/homeassistant/` on host
- **Config directory**: `/opt/homeassistant/config/` (mounted as `/config`)
- **Docker image**: `ghcr.io/home-assistant/home-assistant:2026.12.2`
- **Python**: 3.14.10 on Linux 6.8.0-155-generic (amd64)
- **State**: RUNNING (verify live)
- **URLs / locale**: internal and external URLs, timezone, and country/currency are in `~/Projects/homeassistant/AGENTS.md` or readable live via HA tools — intentionally not stored here.

## ha-mcp Server Facts

- **URL**: stored in `mcp.servers.ha.url` in `opencode_template.json` / `opencode.json` as `{file:...}` reference to `~/.local/secrets/ha_url` (`__deploy.sh` expands `HOME/`). OpenCode substitutes the file contents (full URL with secret path) at runtime — treat the resolved URL as a secret (see Privacy rules).
- **Type**: remote (configured under `mcp.servers.ha` in `~/.config/opencode/opencode.json`)
- **Version**: 10.0.1
- **MCP protocol version**: 2026-07-28
- **Disabled flag**: `true` by default in `opencode_template.json` and `opencode.json` (intentional; see "Enabling HA MCP" above). `tools.ha.*` is only callable after `ha` is connected
- **Data directory on host**: `/opt/homeassistant/config/.ha_mcp/` (`backups/`, `logs/`)

## Current State (verified 2026-12-29)

### Gotchas / known non-issues

- **Which integration owns what** (confirm live with `ha_search` instead of assuming IDs from docs):
  - Solar: `fusionsolarplus` (`fsp_*` entities) and `forecast_solar`. The old `fusion_solar` kiosk integration and its `sensor.solarfusion_*` entities were removed — do not reference them.
  - Bose soundbar: exposed via built-in Google Cast (not a Bose cloud integration); find its current `media_player` entity via `ha_search`.
  - Air conditioners use `aux_cloud`, not `localtuya`; `localtuya` is only used for one Tuya smart plug (find current entity IDs via `ha_search`).
  - Energy dashboard battery power uses `stat_rate_inverted` (FusionSolarPlus reports negative while discharging; HA expects positive = discharging). Read current config with `ha_manage_energy_prefs({ mode: "get" })` rather than hardcoding.
- **Known benign warnings** (details under *Remaining warnings / notes* below): `localtuya` deprecation warnings and the 5 custom-integration warnings are expected — do not investigate or "fix" them unprompted.
- **Bluetooth troubleshooting**: `habluetooth` "missing permissions" on MGMT `0x0f` means the adapter is not powered — check `bluetooth.service` and `hciconfig -a` / `bluetoothctl show` first (command in *Best Practices*) before touching Docker capabilities or dbus mounts.
- **History & current state**: full incident history and setup details live locally in `~/Projects/homeassistant/AGENTS.md` (read it with a local file tool — never copy private values from it into this skill or public output); query HA live for current entities/config.

### Active custom integrations (5)

`ha_mcp_tools`, `fusionsolarplus`, `recycle_app`, `aux_cloud`, `localtuya`

### Remaining warnings / notes

- **localtuya** (v5.2.5) controls one Tuya smart plug (the air conditioners use `aux_cloud`, not `localtuya`). It emits deprecation warnings for `CONN_CLASS_LOCAL_POLL` (removed HA 2027.5) and `LocaltuyaClimate` properties `temperature_unit`, `current_temperature`, `target_temperature` (removed 2027.11), and occasionally logs a "Could not find device" startup warning if the plug is slow/unreachable. Benign; wait for upstream fixes.
- Standard "custom integration not tested by Home Assistant" warnings for the 5 custom integrations.
- Old config directories exist on the HA host (`config_<year>.<month>` backups under `/opt/homeassistant/`).

## Common HA Tool Calls

These only work **while `ha` is connected** (see "Enabling HA MCP"). Run them inside `execute` as
**JavaScript**: `await` each call and pass a **single argument object** (`{ ... }`), never Python
keyword arguments. Confirm exact parameter names with `search({ namespace: "ha" })` first.

- The read examples below were run live against this HA on 2026-12-29; write examples are checked
  against live tool schemas and the best-practices reference files, never executed by tests.
- **Gated write tools** (`ha_config_set_automation`, `ha_config_set_script`, `ha_config_set_scene`,
  `ha_config_set_helper`, `ha_config_set_dashboard`, `ha_config_set_yaml`, `ha_call_service`,
  `ha_manage_pipeline`) reject calls without `BestPracticeKey` (`BPS_ACKNOWLEDGMENT_REQUIRED`).
  Read it fresh from `ha_get_skill_guide()` each time — it rotates roughly hourly. Other tools
  (`ha_manage_hacs`, `ha_manage_energy_prefs`, etc.) do not need it.

### Search entities

```javascript
return await tools.ha.ha_search({ query: "sensor.time", limit: 1 });
```

### System health / repairs / config check

```javascript
return await tools.ha.ha_get_system_health({ include: ["repairs", "config_check"] });
```

### System overview

```javascript
return await tools.ha.ha_get_overview({});
```

### Read logs

```javascript
return await tools.ha.ha_get_logs({ source: "system", limit: 20, order: "newest", compact: true });
```

### Inspect integrations/helpers

```javascript
return await tools.ha.ha_get_integration({ domain: "template" });
// Or by entry ID: await tools.ha.ha_get_integration({ entry_id: "<entry_id>" });
```

### Update a Template Helper

`template` is a config-flow helper that opens with a menu step (`sensor`, `binary_sensor`, etc.).
If the call returns a `menu` step or an open `flow_id`, pass `menu_choice` (or `config` as a list
answering each form in order) and `flow_id` to continue.

```javascript
const { content } = await tools.ha.ha_get_skill_guide();
const BestPracticeKey = content.match(/Acknowledgment key: (\S+)/)[1];
return await tools.ha.ha_config_set_helper({
  helper_type: "template",
  helper_id: "<config entry id>", // from ha_get_integration({ domain: "template" }) -> entries[].entry_id
  action: "update", // explicit: a typo in helper_id fails instead of creating a new helper
  config: { state: "{{ states('sensor.x') | float(0) }}" }, // omitted fields keep current values
  BestPracticeKey,
});
```

### Energy dashboard preferences

```javascript
return await tools.ha.ha_manage_energy_prefs({ mode: "get", include_statistics: true });
```

### Dashboards (storage mode)

`ha_config_get_dashboard` returns `{ config, config_hash, ... }` (`config` has `title`, `views`, ...).

```javascript
const cfg = await tools.ha.ha_config_get_dashboard({ url_path: "dashboard-home" });
const newConfig = cfg.config; // modify the dashboard config object as needed
const { content } = await tools.ha.ha_get_skill_guide();
const BestPracticeKey = content.match(/Acknowledgment key: (\S+)/)[1];
return await tools.ha.ha_config_set_dashboard({
  url_path: "dashboard-home",
  config: newConfig,
  config_hash: cfg.config_hash,
  BestPracticeKey,
});
```

### Marketplace (HACS) removal

```javascript
return await tools.ha.ha_manage_hacs({ action: "remove", repository_id: "owner/repo" });
```

### Create an automation

Uses plural `triggers:` / `actions:` blocks (each item uses `trigger:` / `action:`) per the
`triggers-and-conditions` and `automation-actions` reference files. Do not put `enabled:` inside
`config` (HA rejects it as an unknown top-level key; use `enabled` argument or `automation.turn_off`).

```javascript
const { content } = await tools.ha.ha_get_skill_guide();
const BestPracticeKey = content.match(/Acknowledgment key: (\S+)/)[1];
return await tools.ha.ha_config_set_automation({
  config: {
    alias: "Morning Lights",
    triggers: [{ trigger: "time", at: "07:00:00" }],
    actions: [{ action: "light.turn_on", target: { area_id: "bedroom" } }],
  },
  BestPracticeKey,
});
```

## Best Practices

- Read `await tools.ha.ha_get_skill_guide()` (and its matching `references/*.md` files) before config changes; extract `BestPracticeKey` from `content` fresh each time (rotates ~hourly) — never hardcode an old key
- Use `ha_search` first to find entity IDs before calling write tools — never guess entity IDs
- Prefer purpose-specific/native triggers and conditions over templates (check the reference files first)
- Use `entity_id` over `device_id`
- Template Helpers are UI config entries: read via `tools.ha.ha_get_integration({ domain: "template" })`, update via `tools.ha.ha_config_set_helper({ helper_type: "template", helper_id: "<config entry id>", action: "update", config: { ... }, BestPracticeKey })` (fields omitted from `config` are kept)
- Never edit `.storage/` directly; use HA APIs (`ha_config_set_dashboard`, `ha_manage_energy_prefs`, etc.)
- Storage dashboards: read/save with `config_hash` optimistic locking
- Energy dashboard: read with `tools.ha.ha_manage_energy_prefs({ mode: "get", include_statistics: true })` (returns `config`, `config_hash`, `config_hash_per_key`); save with `mode: "set"`, `config`, `config_hash` (pass `config_hash` object as a JS object, not a string) and preview first with `dry_run: true`
- Confirm write tools with the user first
- Follow the **Privacy rules** above: resolve `<ha-host>` locally, never print `ha_url` or commit private details to public repos/issues
- Access host files via `ssh <ha-host> 'cat /opt/homeassistant/config/<file>'` (resolve `<ha-host>` from `~/.ssh/config` or local setup guide first; quote/avoid echoing secrets from files)
- Check logs via `ha_get_logs` or `/opt/homeassistant/config/home-assistant.log`; system_log keeps old entries until restart/clear (summarize findings rather than dumping raw logs containing IPs/tokens)
- A UI Core restart does not change Docker `StartedAt`; compose changes need `docker compose up -d`
- For Bluetooth diagnostics: `ssh <ha-host> 'systemctl is-active bluetooth; docker exec homeassistant hciconfig -a'`

## Related Workspace Files

- `~/Projects/homeassistant/AGENTS.md` — local-only (non-git) setup guide, SSH alias, LAN URLs, incident history and private details
- `~/Projects/AGENTS.md` — workspace-wide behavior baseline for all projects (local machine)
- `skills/ha-mcp/SKILL.md` — source copy of this skill in this public repo (keep git-safe!)
- `~/.config/opencode/skills/ha-mcp/SKILL.md` — deployed copy
- `~/.config/opencode/opencode.json` — deployed OpenCode config (`mcp.servers.ha` holds only the `{file:...}` URL reference, not the secret)
