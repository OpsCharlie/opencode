---
name: elk
description: Use this skill to write ES|QL queries for investigating Elasticsearch data. It is designed for querying data streams (logs, metrics, and audits) to perform tasks like data stream discovery, resource metric aggregation, and security event analysis (e.g., host logs, failed logins). Do not use this skill for Kibana dashboard design, Elasticsearch index lifecycle management (ILM), or writing code for the Elasticsearch Python client. This skill is specifically for generating ES|QL queries via the elk MCP, not for general Elasticsearch administration or visualization.
compatibility: opencode
---

## What I do

- Write Elasticsearch ES|QL queries
- Discover data streams and inspect fields through ES|QL
- Investigate hosts, security events, error trends, and resource metrics

## When to use me

Use this skill when working with Elasticsearch, Kibana, or the ELK stack — for example querying data streams, investigating logs/metrics/audits, or analyzing host and security events. Do not use for Grafana dashboards, generic SQL queries, or non-Elasticsearch log tools.

## Connection test

```esql
FROM logs-* | WHERE @timestamp > NOW() - 1 hour | LIMIT 1
```

## Environment notes

The `elk` MCP connects to Elasticsearch with a least-privilege read key. Know this before querying:

- **Use `elk_esql` only.** `elk_list_indices` and `elk_get_shards` are FORBIDDEN (403) — the key lacks `_cat` privileges. `elk_get_mappings` and `elk_search` are disallowed by policy even though they may work. Do everything — discovery, mapping inspection, search — through ES|QL.
- **Data streams** follow `logs-<dataset>-<namespace>` and `metrics-<dataset>-<namespace>`. Query broadly with `FROM logs-*` / `FROM metrics-*`, or target a dataset directly, e.g. `FROM logs-system.syslog-*`.
- **Audit data** lives in `audits-<dataset>-<namespace>` with a custom `data_stream.type: audits` (not `logs`). Datasets: `auditd` (very high volume), `system`, `file_integrity`. Auditd events carry `event.action` / `event.category`. Query with `FROM audits-*` or `FROM audits-auditd-*`.
- **Time field**: `@timestamp`.
- **Host key**: `host.name` (some datasets like cloudflare/github have `host.name = null`). `host.os.type` distinguishes `linux` / `windows`.
- **Dataset filter**: `data_stream.dataset` (e.g. `system.syslog`, `system.auth`, `system.security`, `windows.*`, `oracle.*`), and `data_stream.type` is `logs` or `metrics`.

### Discovery query (safe first step)
```esql
FROM logs-*,metrics-*,audits-* | STATS docs = COUNT(*) BY data_stream.type, data_stream.dataset | SORT docs DESC | LIMIT 40
```

### Common host investigation
```esql
FROM logs-* | WHERE host.name == "HOSTNAME" AND data_stream.dataset == "system.syslog" AND @timestamp > NOW() - 24 hours | KEEP @timestamp, process.name, message | SORT @timestamp DESC | LIMIT 50
```

### Linux hosts only
```esql
FROM logs-* | WHERE host.os.type == "linux" AND @timestamp > NOW() - 24 hours | KEEP @timestamp, host.name, message | SORT @timestamp DESC | LIMIT 10
```

### Windows hosts only
```esql
FROM logs-* | WHERE host.os.type == "windows" AND @timestamp > NOW() - 24 hours | KEEP @timestamp, host.name, event.code, message | SORT @timestamp DESC | LIMIT 10
```

### Advanced ES|QL Metric & Security Analysis

#### CPU and Memory metrics aggregation (5-minute buckets)
```esql
FROM metrics-* 
| WHERE host.name == "HOSTNAME" AND @timestamp > NOW() - 1 hour 
| STATS avg_cpu = AVG(system.cpu.actual.pct), max_memory = MAX(system.memory.actual.used.pct) BY bucket = BUCKET(@timestamp, 5 minutes) 
| SORT bucket DESC
```

#### Security Audit investigation (Sudo and Failed Logins)
```esql
FROM audits-* 
| WHERE @timestamp > NOW() - 24 hours AND (event.action == "sudo" OR event.outcome == "failure" OR event.category == "authentication") 
| KEEP @timestamp, host.name, user.name, event.action, event.outcome, message 
| SORT @timestamp DESC 
| LIMIT 100
```

#### Error and Log level trend by Host
```esql
FROM logs-* 
| WHERE @timestamp > NOW() - 12 hours AND (log.level == "error" OR log.level == "critical" OR message LIKE "*error*") 
| STATS error_count = COUNT(*) BY host.name, data_stream.dataset 
| SORT error_count DESC 
| LIMIT 20
```

## Reference only (not available via current MCP)

The current `elk` MCP is restricted to ES|QL (`elk_esql`). Do not emit or rely on Elasticsearch Query DSL, Kibana Query Language (KQL), ILM, or index-management operations unless the user has a separate direct Elasticsearch/Kibana client — those tools are forbidden or disallowed by policy in this environment.

## Data stream naming

```
logs-<dataset>-<namespace>
metrics-<dataset>-<namespace>
audits-<dataset>-<namespace>
```

Examples: `logs-system.syslog-*`, `metrics-system.cpu-*`, `audits-auditd-*`. Use `data_stream.dataset` and `data_stream.type` to filter within these.

## Best practices

- Discover first with the safe query above before targeting a specific dataset
- Filter on `@timestamp` and keep `LIMIT` bounded on every exploratory query
- Filter by `host.name`, `host.os.type`, `data_stream.dataset`, and `data_stream.type`
- `host.name` is null for some datasets (e.g. cloudflare, github)
- Use `KEEP` to return only needed fields and reduce noise
- Prefer `audits-*` for audit events; auditd is very high volume
- Never call `elk_list_indices`, `elk_get_shards`, `elk_get_mappings`, or `elk_search` on this MCP
