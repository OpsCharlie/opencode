---
description: Rescan project and update AGENTS.md to match current state
agent: build
---

Read the current AGENTS.md to understand its structure and behavioral guidance. Perform a scoped scan of relevant project source, documentation, and nonsecret configuration, then make targeted edits to AGENTS.md to reflect verified changes. Do not rewrite it wholesale.

Rules:
- Preserve existing behavioral guidance, user preferences, safety rules, structure, and level of detail. Do not remove guidance just because it cannot be inferred from source files; ask if it conflicts with verified facts.
- In Git repositories, use a filename inventory of tracked and untracked nonignored files (for example, `git ls-files --cached --others --exclude-standard -z`) to select relevant files before reading contents. Otherwise, use a bounded directory scan with the same exclusions below. Do not follow symlinks outside the project.
- Exclude `.git`, ignored files, secrets and credentials (including `.env` files, private keys, tokens, vault/password files), dependencies/vendor directories (such as `node_modules` and `vendor`), generated/build output, caches, logs, archives, and binary files. Apply these exclusions even to tracked files. Do not read or copy secret values into AGENTS.md or the report.
- Read only the key source files and safe configuration needed to verify documentation claims; do not exhaustively read the tree. Never treat an excluded or unreadable path as evidence that something no longer exists.
- Update references to relevant new files, directories, or configurations, and remove stale references only after confirming they no longer exist within the scanned scope.
- Keep affected tables, lists, and structured documentation accurate without unrelated reformatting.
- Edit only the requested AGENTS.md, not production code, deployment files, or other documentation. Do not stage or commit.
- Review the diff to confirm behavioral guidance is preserved. Report the edits, verification performed, scan scope and exclusions, and any unverified areas or conflicts.
