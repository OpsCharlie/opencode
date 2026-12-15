---
name: trendmicro
description: Investigate Trend Vision One alerts, endpoints, vulnerabilities, threat intelligence, and security posture using the Trend Micro MCP.
compatibility: opencode
---

## What I do

- Investigate Workbench alerts and observed attack techniques.
- Query endpoint inventory, endpoint activity, and response-task status.
- Review cyber risk, vulnerabilities, cloud assets, and security posture.
- Query suspicious objects, threat intelligence, cases, and audit records.
- Use other Vision One domains when the connected MCP exposes the relevant tools.

## When to use me

Use this skill when the user asks about Trend Vision One, Trend Micro security alerts, exposed assets, endpoint findings, or data available through the Trend Vision One MCP.

## Connection and tool discovery

- Use the `trendmicro` MCP namespace only when its tools are available in the current session.
- For a low-impact connectivity check in Code Mode, call `tools.trendmicro.healthcheck_connectivity_get()` through `execute` with no arguments. Report the returned status; do not infer connectivity from configuration alone.
- In Code Mode, find tools with `search({ namespace: "trendmicro", query: "<task or domain>" })`. Call the exact path and argument shape returned by discovery. Do not guess tool names or parameters.
- If a needed tool is unavailable, explain that the connected server or toolset may not expose it. Do not claim that a local config template has been loaded.

## Investigation workflow

1. Clarify the requested time range, asset/alert identifiers, and scope if they affect the query.
2. Prefer read-only list/get/search tools. Use filters and small result limits where supported; follow pagination when needed.
3. Retrieve details only for relevant records, then correlate related alerts, indicators, assets, and tasks when useful.
4. Separate API observations from analysis or recommendations. Include identifiers and timestamps needed to trace findings, but avoid repeating unrelated sensitive data.
5. State when the API returns no results, partial results, or an error; do not present absence of results as proof that no threat exists.

## Safety and authorization

- The server defaults to read-only mode. Keep it read-only unless the user explicitly requests a specific change and the configured API key is authorized for it.
- Treat operations that modify configuration or data as writes. This includes response actions (such as isolating endpoints, terminating processes, running scripts, quarantining email, or changing suspicious-object lists), playbook runs, alert/case updates, and create/update/delete operations.
- Before any write, confirm the exact target and intended action with the user; explain material or potentially irreversible impact. Never launch bulk or autonomous response actions based only on an alert or recommendation.
- Do not expose this MCP server to a network. The upstream project specifies local integrations using standard input/output transport.
- Vision One results may contain sensitive security and identity data. Return only the minimum relevant details, and use only an LLM approved to process that data.
- Recommend least-privilege API keys. Do not ask the user to paste a key into chat or echo secrets in results.

## Useful domains

Use tool discovery to obtain current names and required parameters. The upstream server groups tools into domains including:

- `workbench` — alerts, alert details, insights, and observed attack techniques.
- `crem` — attack surface, risk indicators, vulnerabilities, and posture.
- `eiqs` / `endpoint` / `search` — endpoint inventory and activity data.
- `threatintel` — suspicious objects, intelligence feeds, reports, and tasks.
- `cases`, `audit`, `cloudrisk`, `container`, `response`, and others as needed.

The upstream server supports selecting toolsets; prefer enabling only the domains needed. Write tools are registered only when the server is configured with `-readonly=false`.

## Common investigation patterns

### Workbench alert

Discover the alert-list and alert-detail tools. List using the user's filters or time range, then fetch details for selected alert IDs. Summarize evidence, impacted scope, and recommended next read-only checks. Do not change alert status or add notes unless requested.

### Vulnerability or asset risk

Discover the relevant CREM vulnerability/asset list and detail tools. Identify affected assets and severity/risk context, then distinguish confirmed API fields from prioritization advice. Do not change asset criticality or tags without explicit authorization.

### Threat indicator

Use the threat-intelligence tools to look up the supplied indicator and report its returned status and context. Adding/removing indicators, triggering sweeps, or importing reports are writes and require an explicit request and target confirmation.

### Response action

First gather relevant read-only endpoint, alert, or task details. If the user requests a response, identify the exact target and action, describe the impact, and obtain confirmation before invoking any write-capable tool.

## Source

Tool domains and server safety guidance are based on the upstream [Trend Vision One MCP Server](https://github.com/trendmicro/vision-one-mcp-server). Discover tool signatures from the connected server rather than relying on a static tool list.
