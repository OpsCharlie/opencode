---
description: Run linters and formatters on changed files
agent: build
---
From the repository root, collect staged, unstaged, and untracked nonignored paths using these NUL-delimited outputs:

```bash
git diff --cached --name-only -z --
git diff --name-only -z --
git ls-files --others --exclude-standard -z --
```

Split each output on NUL, combine and deduplicate the paths, and keep only existing regular files. Skip deleted files and symlinks. Do not split on whitespace or newlines, use shell command substitution for these outputs, or pipe them into plain `xargs`. Pass filenames as individually quoted arguments (or subprocess argument arrays), with `--` where supported; use `./`-prefixed paths to protect leading dashes.

For each selected file, run the appropriate linter and formatter on that file only:

- `.sh`, `.bash`, `.zsh` → `shellcheck` and `shfmt -w`
- `.py` → `ruff check --fix` and `ruff format`
- `.lua` → `stylua`
- Ansible YAML (`.yml` or `.yaml` in roles or playbooks, root `deploy_opencode.yml`, and other playbooks identified by their contents) → `ansible-lint` (takes precedence over the generic YAML rule below)
- `.yaml`, `.yml` (non-Ansible) → `prettier --write`; `yaml-language-server` is not a CLI formatter
- `.json`, `.md` → `prettier --write`

Fix issues only in the selected files. Do not run repository-wide fixes, change unrelated files, stage, or commit. Preserve existing staged/unstaged work; do not reset or restage it. If a tool is unavailable or a fix requires changes outside this scope, report it rather than installing tools or broadening the changes. Review the final diff and summarize what was fixed, skipped, or remains unresolved.
