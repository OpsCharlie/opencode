<!-- markdownlint-disable MD013 -->

# OpenCode Zen Models Overview

This document tracks which OpenCode Zen models are available in the current subscription (via
`opencode models | grep '^opencode/'`) along with their strengths, pricing, and recommended task
mappings.

Last synced: 2026-10-24 (opencode v2.1.3)

## Overview

- Available models from `opencode models | grep '^opencode/'` (current subscription — all limited-time free models):
  - General-purpose / stealth: `Big Pickle` (200K)
  - Fast & lightweight: `Flint 40B Free` (262K), `Nemotron 3.5 Lightning Free` (262K)
  - Reasoning & vision (multimodal): `DeepSeek V4.1 Flash Free` (200K), `GLM-5.3-Flash Free` (200K), `MiMo-V2.6-Flash Free` (200K), `Nemotron 3.5 Super VL Free` (1M)
  - Deep reasoning: `Beam Free` (1M), `Nemotron 3 Ultra Free` (1M)
- Changes since 2026-10-11:
  - Added `Beam Free` (released 2026-10-05): Reflection's sparse MoE reasoning model with 23B active parameters for coding and agentic workflows; text only; 1M context, 131K output; open weights; 30-day retention (no training).
  - Added `Flint 40B Free` (released 2026-10-21): Recursive's open-weight MoE (~2.5B active) for local coding agents; text only; 262K context, 64K output; collected data may be used to improve the model.
  - Added `DeepSeek V4.1 Flash Free` (released 2026-09-10): DeepSeek reasoning/agentic coding model; text + image; 200K context, 32K output; open weights; zero-retention.
  - Added `GLM-5.3-Flash Free` (released 2026-08-26): Zhipu AI's native multimodal GLM for efficient coding and long-horizon agent tasks; text/image/video/pdf; 200K context, 32K output; open weights; zero-retention.
  - Added `Nemotron 3.5 Super VL Free` (released 2026-10-15): NVIDIA vision-language reasoning model for text/image understanding and agentic tool use; 1M context, 131K output; open weights.
  - Retired `Exo Free`, `Ling 3.0 Flash Fin Free`, `Ling 3.1 Flash Free`, `LongCat 2.5 Preview Free`, `Muse Spark 1.3 Contributor Free`, `Space Bunny Free`, and `Step 5 Preview Free`: all have left both the `opencode models` output and the Zen model list.
- No paid models are exposed in the current subscription; the list above is the complete `opencode models` output (9 models).
- Free models are available for a limited time while the team collects feedback and improves the models.
- Billing is pay-as-you-go with per-token pricing (USD). Free models have no cost.

## Agent quick model map

Machine-readable selection map for the `/model` command: the first pick is the `primary`, the rest
are `fallback` options.

```yaml
profile: home
categories:
  general:    { primary: "Big Pickle",            fallback: ["Beam Free", "GLM-5.3-Flash Free"] }
  fast:       { primary: "Flint 40B Free",        fallback: ["Nemotron 3.5 Lightning Free", "DeepSeek V4.1 Flash Free"] }
  reasoning:  { primary: "Nemotron 3 Ultra Free", fallback: ["Beam Free", "DeepSeek V4.1 Flash Free"] }
  multimodal: { primary: "MiMo-V2.6-Flash Free",  fallback: ["Nemotron 3.5 Super VL Free", "GLM-5.3-Flash Free"] }
  agentic:    { primary: "Big Pickle",            fallback: ["Nemotron 3 Ultra Free", "Beam Free"] }
```

Capability-first primary picks, with a lower-cost fallback (all free):

- **General-purpose coding and writing**: `Big Pickle` (primary), `Beam Free` (1M reasoning fallback) or `GLM-5.3-Flash Free` (multimodal fallback).
- **Fast/repetitive tasks**: `Flint 40B Free` (primary, 262K, ~2.5B active parameters for low latency), `Nemotron 3.5 Lightning Free` (fallback, 262K in / 262K out), `DeepSeek V4.1 Flash Free` (fallback, 200K).
- **Deep reasoning/debugging**: `Nemotron 3 Ultra Free` (primary, 1M context, 128K output), `Beam Free` (fallback, 1M, 131K output), `DeepSeek V4.1 Flash Free` (fallback, 200K).
- **Multimodal/visual tasks**: `MiMo-V2.6-Flash Free` (primary, 200K, image/video/audio + reasoning), `Nemotron 3.5 Super VL Free` (fallback, 1M, image + vision-language reasoning), `GLM-5.3-Flash Free` (fallback, 200K, image/video/pdf), `DeepSeek V4.1 Flash Free` (fallback, 200K, image).
- **Agentic multi-step workflows**: `Big Pickle` (primary, 200K, toolcall+reasoning), `Nemotron 3 Ultra Free` (fallback, 1M), `Beam Free` (fallback, 1M), `DeepSeek V4.1 Flash Free` (fallback, 200K) or `GLM-5.3-Flash Free` (fallback, 200K).
- **Structured decisions**: not in the current `opencode models` output — use `jev-1.13-free` (Free) or `jev-1.13` ($0.042/1M input) via `https://opencode.ai/inference/systemone/v1/systemone` for yes/no (`noul`), choice, and score questions.

## Models table

<!-- markdownlint-disable MD060 -->

| Model                         | Input | Output | Cached Read | Category               | Strengths                                                                                                  | Status / Notes      | Provider   |
| ----------------------------- | ----- | ------ | ----------- | ---------------------- | ---------------------------------------------------------------------------------------------------------- | ------------------- | ---------- |
| Beam Free                     | Free  | Free   | Free        | Deep reasoning         | Sparse MoE (23B active); 1M context (131K output); text only; reasoning effort; open weights.               | Free (limited time) | Reflection |
| Big Pickle                    | Free  | Free   | Free        | General-purpose        | Stealth model; 200K context (160K input / 32K output); reasoning + toolcall; free feedback period.         | Free (limited time) | OpenCode   |
| DeepSeek V4.1 Flash Free      | Free  | Free   | Free        | Reasoning & vision     | Open-weights; 200K context (32K output); text + image; reasoning effort; toolcall + structured output.      | Free (limited time) | DeepSeek   |
| Flint 40B Free                | Free  | Free   | Free        | Fast & lightweight     | Open-weights MoE (~2.5B active); 262K context (64K output); text only; reasoning effort; toolcall.          | Free (limited time) | Recursive  |
| GLM-5.3-Flash Free            | Free  | Free   | Free        | Reasoning & vision     | Open-weights GLM; 200K context (32K output); image/video/pdf; reasoning effort; toolcall + structured output. | Free (limited time) | Zhipu AI   |
| MiMo-V2.6-Flash Free          | Free  | Free   | Free        | Reasoning & vision     | Open-weights; 200K context (32K output); image/video/audio + reasoning; replaces MiMo-V2.5.                | Free (limited time) | Xiaomi     |
| Nemotron 3 Ultra Free         | Free  | Free   | Free        | Deep reasoning         | NVIDIA's largest model; 1M context (128K output); text only; deep reasoning + toolcall.                    | Free (limited time) | NVIDIA     |
| Nemotron 3.5 Lightning Free   | Free  | Free   | Free        | Fast & lightweight     | NVIDIA's fast MoE; 262K context (262K output); text only; reasoning + toolcall + structured output.        | Free (limited time) | NVIDIA     |
| Nemotron 3.5 Super VL Free    | Free  | Free   | Free        | Reasoning & vision     | NVIDIA vision-language; 1M context (131K output); text + image; reasoning effort; toolcall; open weights.  | Free (limited time) | NVIDIA     |

<!-- markdownlint-enable MD060 -->

No long-context surcharges apply to the current free models. All 9 models above are `$0` for input / cached read / output (see Pricing).

`Jev 1.13 Free` appears in `https://opencode.ai/zen/v1/models` but is not in the current `opencode models` output for this workspace; use it via the SystemOne endpoint. `MiMo-V2.5 Free`, `Muse Spark 1.2 Contributor Free`, `DeepSeek V4 Flash Free`, `Exo Free`, `Ling 3.0 Flash Fin Free`, `Ling 3.1 Flash Free`, `LongCat 2.5 Preview Free`, `Muse Spark 1.3 Contributor Free`, `Space Bunny Free`, and `Step 5 Preview Free` have left both lists; treat them as retired (Zen docs still list `LongCat 2.5 Preview Free` on the endpoint table, while the models endpoint and models.dev mark it deprecated).

## Availability & billing

- Billing is **pay-as-you-go**: you're charged per token (input, cached read, cached write, output) in USD.
- All models in the current subscription (`Beam Free`, `Big Pickle`, `DeepSeek V4.1 Flash Free`, `Flint 40B Free`, `GLM-5.3-Flash Free`, `MiMo-V2.6-Flash Free`, `Nemotron 3 Ultra Free`, `Nemotron 3.5 Lightning Free`, `Nemotron 3.5 Super VL Free`) have **no cost** during the limited-time free period.
- `Beam Free` does not use your data for training and retains it for 30 days for safety reasons. It is not available in Angola, Belarus, Cambodia, China (including Hong Kong and Macau), Cuba, the Democratic Republic of the Congo, Equatorial Guinea, Iran, Iraq, Laos, Libya, Nigeria, North Korea, Russia, Syria, Turkmenistan, Uzbekistan, Venezuela, or the Crimea, Donetsk, and Luhansk regions of Ukraine.
- `Flint 40B Free` collected data may be used to improve the model and is retained for 30 days.
- `Big Pickle` and `MiMo-V2.6-Flash Free` may log free-period data to improve the models; the `Nemotron` free endpoints are NVIDIA trials — do not submit personal or confidential data, as use is logged for security and product improvement.
- `DeepSeek V4.1 Flash Free`, `GLM-5.3-Flash Free`, and `Nemotron 3.5 Super VL Free` follow a zero-retention policy and do not use your data for training (NVIDIA trial logging applies to the Nemotron endpoints).
- `Jev 1.13` (paid, $0.042/1M input) and `Jev 1.13 Free` remain available via the SystemOne endpoint `https://opencode.ai/inference/systemone/v1/systemone` even when not listed in `opencode models`.
- Credit card fees are passed along at cost (4.6% + $0.31 per transaction).
- Auto-reload: if your balance goes below $5, Zen automatically reloads $20 (configurable).

### Per-token pricing (per 1M tokens)

- Free models: $0 for all token classes (input, cached read, output) — no cached-write charge.
- No long-context surcharges apply to the current free models.
- Prompt caching is supported with cache read and cache write pricing (free tier = $0).
- Paid reference from `https://opencode.ai/docs/zen/` (not in current subscription): `Jev 1.13` at $0.042 input / Free output; all other Zen models are pay-as-you-go (e.g. `Muse Spark 1.3` $1.25/$4.25, `Muse Wonder 1.0` $4.00/$20.00) — see Zen docs for full table.

## Quick recommendations by task

- **General-purpose coding & writing**: `Big Pickle`, `Beam Free`.
- **Fast / repetitive work**: `Flint 40B Free`, `Nemotron 3.5 Lightning Free`, `DeepSeek V4.1 Flash Free`.
- **Research & analysis**: `Nemotron 3 Ultra Free` (deeper analysis), `Beam Free`.
- **Deep reasoning & debugging**: `Nemotron 3 Ultra Free`, `Beam Free`, `DeepSeek V4.1 Flash Free`.
- **Working with visuals & multimodal prompts**: `MiMo-V2.6-Flash Free`, `Nemotron 3.5 Super VL Free`, `GLM-5.3-Flash Free`, `DeepSeek V4.1 Flash Free`.
- **Agentic workflows**: `Big Pickle`, `Nemotron 3 Ultra Free`, `Beam Free`, `DeepSeek V4.1 Flash Free`, `GLM-5.3-Flash Free`.
- **Structured decisions / routing**: `Jev 1.13 Free` via SystemOne endpoint (not in current `opencode models`; paid `Jev 1.13` also available).
- **Budget-friendly / free**: all 9 models above are free.

## Examples

- **Coding prompt**: "Write a Python function that normalizes timestamps, document it, and add pytest coverage." Recommended: `Big Pickle`, `DeepSeek V4.1 Flash Free`.
- **README or docs**: "Generate a usage section with badges, CLI examples, and troubleshooting notes." Recommended: `Big Pickle`.
- **Zabbix config**: "Create a Zabbix item/trigger for disk occupancy > 85% with macros and recovery actions." Recommended: `Big Pickle` or `Flint 40B Free` (fast).
- **Ansible refactor**: "Refactor roles into a common collection and sync handlers across playbooks." Recommended: `Big Pickle`, `Nemotron 3 Ultra Free`.
- **Visual debugging**: "Analyze this screenshot of the UI and suggest CSS/layout fixes." Recommended: `MiMo-V2.6-Flash Free`, `Nemotron 3.5 Super VL Free`, `GLM-5.3-Flash Free`, `DeepSeek V4.1 Flash Free` (all accept image input).
- **Bulk extraction**: "Pull the hostname, IP, and last-seen timestamp from 500 lines of pasted log output as CSV." Recommended: `Flint 40B Free` (262K context, low latency), `Nemotron 3.5 Lightning Free`.
- **Document analysis**: "Summarize a 300-page PDF and extract every table into Markdown." Recommended: `GLM-5.3-Flash Free`, `Nemotron 3.5 Super VL Free`.
- **Structured routing**: "Classify each support ticket as urgent, returns, shipping, or billing." Recommended: `Jev 1.13 Free` via `https://opencode.ai/inference/systemone/v1/systemone` (choice question).
- **Long-running agent task**: "Analyze a large codebase, diagnose a cross-service deadlock, and implement a verified fix." Recommended: `Nemotron 3 Ultra Free` (1M context, 128K output), `Beam Free` (1M, 131K output), `Nemotron 3.5 Super VL Free` (1M, 131K output) or `Big Pickle`.

## Updater prompt

```text
Run `opencode models | grep '^opencode/'` to get the current list of models available to this
workspace. As of opencode v2.0.22 the `models` command takes no provider argument and has no
`--verbose` flag; plain `opencode models` lists every model for the connected providers and you
filter for the `opencode/` prefix.

Fetch the latest OpenCode Zen model pages at these URLs (source of truth for pricing/lifecycle):
- https://opencode.ai/docs/zen/
- https://opencode.ai/zen/v1/models

For per-model capabilities (context/output limits, modalities, reasoning/toolcall flags, cost),
fetch the models.dev dataset and read the `opencode` provider, e.g.
`https://models.dev/api.json` -> `.opencode.models["<model-id>"]`.

Parse the pages for:
- per-token pricing (input / cached read / cached write / output per 1M tokens)
- model categories, strengths, and capabilities
- deprecation dates and limited-time free model status
- context window sizes and long-context surcharges
- privacy/retention notes per free model

Update README_opencode_models.md using ONLY models that appear in the `opencode models` output.
Models that exist in the Zen catalog but are absent from `opencode models` (currently
`jev-1.13-free`) belong in the "not exposed" note, not the model table. Models that have left both
the `opencode models` output and the Zen model list (currently `exo-free`, `ling-3.0-flash-fin-free`,
`ling-3.1-flash-free`, `longcat-2.5-preview-free`, `muse-spark-1.3-contributor-free`,
`space-bunny-free`, `step-5-preview-free`) are retired: drop them from the table and record the
retirement in the "Changes since" bullets.
Preserve the top-level structure (Overview, Agent quick model map, Models table, Quick recommendations, Examples, Availability & billing, Updater prompt).
Mark deprecated models with the retirement date, and update examples if new capabilities are advertised.
Update the "Last synced" date and the "Changes since" bullets each run.
Keep the `Agent quick model map` YAML selection block in sync with the prose picks.

After updating the README, regenerate models.opencode.json from the available model list:
- Use the exact provider IDs from `opencode models` (e.g. `opencode/big-pickle`).
- Preserve the file structure: `$schema`, `model`, `small_model`, and `agent` keys for `plan`, `build`, `explore`, `implementer`, `code-reviewer`, `spec-reviewer`.
- Optimal flow: use a DIFFERENT model family for `code-reviewer` than `build`/`implementer` to avoid shared blind spots. Mapping:
  - `plan` -> strongest reasoning model
  - `build`/`implementer` -> strong coding model
  - `code-reviewer` -> strong reasoning from a DIFFERENT family than the builder
  - `spec-reviewer` -> strongest reasoning model
  - `explore` and `small_model` -> fast/lightweight
  - Consider free models for budget-conscious setups
- Only rewrite the file if a model in it has left the available list; otherwise leave it untouched.

Fix markdownlint issues in README_opencode_models.md
```

---

References:

- OpenCode Zen: [OpenCode Zen documentation](https://opencode.ai/docs/zen/)
- Models API: [OpenCode Zen models endpoint](https://opencode.ai/zen/v1/models)
- Model metadata: [models.dev dataset](https://models.dev/api.json)
- OpenCode Models config: [OpenCode Models documentation](https://opencode.ai/docs/models/)
