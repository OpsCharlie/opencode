---
description: List all opencode projects and their directories
agent: plan
---

List every project opencode knows about, showing each project's title and directory (worktree).

Instructions:
- Fetch the project list through the supported OpenCode V2 API: `opencode api get /api/project`. Use the CLI's existing service discovery and authentication; do not open the database.
- Parse the JSON response as an array of projects. Each project's directory is `canonical`; `name` and `vcs` are optional. Use `canonical` as the directory shown in the worktree column below, not a nonexistent `worktree` field. Do not expand `sandboxes` into extra project rows.
- Compute each project's TITLE: use `name` if set, otherwise the last path segment of `canonical` (`os.path.basename(canonical.rstrip("/"))`). For `/` with no name, show `(global)`.
- Show `vcs` when present, or `-` when empty. Sort by `canonical`.

Output format: a plain table, one project per line:

```text
TITLE              DIRECTORY (worktree)                    VCS
-----------------  --------------------------------------  ----
<title>            <worktree>                              <git|->
...

Total: <N> projects
```

Notes:
- The TITLE mirrors the web sidebar. When several projects share a basename (e.g. multiple "Zabbix"), the full `worktree` path disambiguates them — that is the point of this command.
- This lists projects known to the connected OpenCode service, not a separate inventory of remote workspaces.
- If the API fails or returns an unexpected shape, report the error concisely; do not fall back to database access. If the array is empty, show `Total: 0 projects`.
- Keep the output concise; do not dump raw JSON. The total counts the displayed projects after filtering.

If the user passed `$ARGUMENTS`, treat it as a case-insensitive substring filter matching either the TITLE or the `canonical` directory path, and only show matching projects.
