# OpenCode V2 deployment

`__deploy.sh` is the authoritative deployment entry point for this repository.
It deploys configuration, agents, commands, complete skills, icons, and desktop
launchers. It **does not install or upgrade the OpenCode binary**.

`deploy_opencode.yml` is a legacy reference, not an alternative deployment path.
Do not run it against an installation managed by this script.

## Requirements

- Linux, Bash, GNU coreutils, `jq`, and `rsync`.
- OpenCode V2 installed on `PATH`.
- The selected provider connected in OpenCode, with every selected model available.
- Kitty is optional; it is required for desktop launchers.
- Python 3 is required only for the test suite.

## Profiles

An explicit profile is required. The old `home` profile has been removed.

| Profile | Model assignments | Model guide | Billing |
| --- | --- | --- | --- |
| `opencode` | `models.opencode.json` | `README_opencode_models.md` | Free OpenCode models only |
| `openrouter` | `models.openrouter.json` | `README_openrouter_models.md` | OpenRouter; includes paid models |
| `copilot` | `models.copilot.json` | `README_copilot_models.md` | Connected Copilot account/plan |
| `claude` | `models.claude.json` | `README_anthropic_models.md` | Connected Anthropic account/auth method |

```bash
./__deploy.sh --profile opencode
./__deploy.sh --profile openrouter
./__deploy.sh --profile copilot
./__deploy.sh --profile claude
```

The script merges `opencode_template.json` with the chosen model file; profile
values override shared values. Each model file is the source of truth for that
profile's default, title, planning, building, exploration, and review models.
The profile guide is installed as `README_models.md` for the `/model` command.
Recommendations do not automatically switch the current session's model.

Before changing installed files, deployment checks the selected model IDs against
`opencode api get /api/model` using the CLI's service discovery and authentication.
An unavailable model stops deployment; there is no silent substitution. The
`opencode` profile also requires zero input/output/cache prices in every advertised
pricing tier. Free offers can expire. Connect the provider and check `/models`
if validation fails. Catalog visibility is account/location-specific; this is not
a paid inference request or a guarantee against a provider changing prices later.
The check uses the current service/location configuration, not the staged profile:
project overrides can affect visibility, and a broken installed configuration may
need manual repair before the catalog API works. A failed check leaves the
installed files unchanged.

The Claude profile retains `opencode-claude-auth@latest`; its current 3.x release
supports V2. Authentication is not performed by deployment. Copilot and Anthropic
model IDs still need validation against the account used on the target machine.

## Managed files and ownership

Defaults are `$HOME/.config/opencode` and `$HOME/.local/share`.
`XDG_CONFIG_HOME` and `XDG_DATA_HOME` override these locations.

The repository owns:

- `opencode.json`, generated from the shared template and selected model profile.
- `cli.json`, native V2 terminal settings (including theme and keybindings).
- `AGENTS.md` and `README_models.md`.
- The entire `agents/`, `commands/`, and `skills/` directory trees.
- The OpenCode icons and desktop entries installed by the script.

**Manual changes in managed files are overwritten. Files absent from this
repository are removed from the managed agent/command/skill trees, including
hidden files and stale skill support files.** Edit this repository, then redeploy.
Complete skill directories are copied, including scripts and references.
Managed directory roots must not be symlinks.

After preflight, a competing global `opencode.jsonc` is moved to
`opencode.jsonc.bak` before replacing managed files so it cannot override the
generated profile. Invalid file/directory types or a failed retirement stop this
step before managed files are replaced. Legacy `tui.json(c)` and per-provider model-guide
copies are removed after a successful configuration update. Runtime state, service settings, credentials,
other plugins, and unrelated configuration-directory files are not synchronized
or deleted. Project and system configurations may still override global settings.

## Failure safety and backups

Deployment checks dependencies and required sources, stages generated files,
parses/structurally validates the JSON, validates models, and stages the managed
trees before replacing installed files. This is not full JSON Schema validation.

Existing `opencode.json`, `cli.json`, `AGENTS.md`, and `README_models.md` receive
single-generation `.bak` copies. Each new file is renamed from a staging directory
on the same filesystem, so readers see either the old complete file or the new
complete file, not partially written JSON. Temporary staging files are cleaned up.

**Atomicity is per configuration file, not a transaction across the entire
deployment.** A later filesystem error can leave some files updated and others
unchanged. Directory synchronization and desktop integration are not atomic, and
managed tree deletions have no automatic backup. Do not run concurrent deployments.
Use version control for repository-owned content and keep separate backups if
needed. Re-running applies the selected profile again.

OpenCode normally reloads configuration automatically. Use `/reload` if a full
configuration reload is needed; a service restart is not normally necessary.

## Terminal configuration

Kitty configuration and keyboard mappings are managed separately in
`~/Projects/kitty`. This deployment does not create, modify, or remove terminal
configuration files or snippets. The old `--alacritty-config` and
`--no-alacritty-config` options have been removed.

## Desktop launchers

When Kitty is available, deployment creates:

- **OpenCode**: starts the executable resolved from `PATH` inside Kitty.
- **OpenCode Web Pairing**: runs `opencode pair` in a held terminal. Open the
  one-time link it prints to authenticate a browser to the shared V2 service.

The web launcher no longer starts an extra server on a fixed port, waits an
arbitrary second, or kills a shell job when Chrome exits. If Kitty is absent,
these managed launchers are removed; use `opencode` from your preferred terminal.

## Permissions and internal MCPs

Permission effects are preserved while translating their syntax to native V2.
The broad shell allowance remains pending a separate security/usability review;
review agents' edit denial does not make arbitrary shell execution read-only.

Context7 is configured; Atlassian and the infrastructure MCPs remain disabled.
Existing secret-file substitutions and disabled TLS verification for internal
self-signed services are intentionally retained. Secrets are not copied into this
repository. Configure/enable services only when needed.

V2 does not run language servers; use the project's actual lint, typecheck, and
compiler commands. `/fix` helps select linters for changed files but does not
replace project tests.

## Verification

```bash
python3 -m unittest discover -s tests -v
bash -n __deploy.sh
shellcheck __deploy.sh  # if installed
```

Tests use temporary homes/config/data directories under `/tmp/opencode` and a
stubbed catalog; they do not deploy into your real home, make inference requests,
or verify provider credentials. Create `/tmp/opencode` first if needed.

See [OpenCode configuration](https://opencode.ai/docs/config),
[V2 migration](https://opencode.ai/docs/migrate-v1), and
[CLI settings](https://opencode.ai/docs/cli/config).
