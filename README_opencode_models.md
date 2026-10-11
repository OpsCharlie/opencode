<!-- markdownlint-disable MD013 -->

# OpenCode Zen Models Overview

This document tracks which OpenCode Zen models are available in the current subscription (via
`opencode models | grep '^opencode/'`) along with their strengths, pricing, and recommended task
mappings.

Last synced: 2026-10-11 (opencode v2.0.26)

## Overview

- Available models from `opencode models | grep '^opencode/'` (current subscription — all limited-time free models):
  - General-purpose / stealth: `Big Pickle` (200K), `Space Bunny Free` (1M, stealth, zero-retention)
  - Fast & lightweight: `Ling 3.1 Flash Free` (262K), `Ling 3.0 Flash Fin Free` (262K), `Nemotron 3.5 Lightning Free` (262K)
  - Reasoning & vision (multimodal): `Exo Free` (1M), `Step 5 Preview Free` (1M), `LongCat 2.5 Preview Free` (1M), `MiMo-V2.6-Flash Free` (200K), `Muse Spark 1.3 Contributor Free` (1M)
  - Deep reasoning: `Nemotron 3 Ultra Free` (1M)
- Changes since 2026-10-04:
  - Added `Exo Free` (released 2026-10-06): free-tier preview reasoning model with text + image input and tool use; 1M context, 131K output, high effort level; upstream provider not disclosed.
  - Added `Step 5 Preview Free` (released 2026-09-16): StepFun's next-generation flagship base model for coding and professional knowledge work; native text/image/video input; 1M context, 64K output; zero-retention.
  - Dropped `Fledge Alpha Free` (previewed 2026-10-01): no longer in the `opencode models` output or the Zen model list; the free preview has ended.
- No paid models are exposed in the current subscription; the list above is the complete `opencode models` output (11 models).
- Free models are available for a limited time while the team collects feedback and improves the models.
- Billing is pay-as-you-go with per-token pricing (USD). Free models have no cost.

## Agent quick model map

Machine-readable selection map for the `/model` command: the first pick is the `primary`, the rest
are `fallback` options.

```yaml
profile: home
categories:
  general:    { primary: "Big Pickle",            fallback: ["Space Bunny Free", "Ling 3.1 Flash Free"] }
  fast:       { primary: "Ling 3.1 Flash Free",   fallback: ["Ling 3.0 Flash Fin Free", "Nemotron 3.5 Lightning Free"] }
  reasoning:  { primary: "Nemotron 3 Ultra Free", fallback: ["Exo Free", "Muse Spark 1.3 Contributor Free"] }
  multimodal: { primary: "MiMo-V2.6-Flash Free",  fallback: ["Muse Spark 1.3 Contributor Free", "Step 5 Preview Free"] }
  agentic:    { primary: "Big Pickle",            fallback: ["Nemotron 3 Ultra Free", "Step 5 Preview Free"] }
```

Capability-first primary picks, with a lower-cost fallback (all free):

- **General-purpose coding and writing**: `Big Pickle` (primary), `Space Bunny Free` (1M stealth fallback) or `Ling 3.1 Flash Free` (fast fallback).
- **Fast/repetitive tasks**: `Ling 3.1 Flash Free` (primary, 262K, low latency), `Ling 3.0 Flash Fin Free` (fallback, 262K), `Nemotron 3.5 Lightning Free` (fallback, 262K in / 262K out).
- **Deep reasoning/debugging**: `Nemotron 3 Ultra Free` (primary, 1M context, 128K output), `Exo Free` (fallback, 1M, high effort), `Muse Spark 1.3 Contributor Free` (fallback, 1M) or `Space Bunny Free` (1M).
- **Multimodal/visual tasks**: `MiMo-V2.6-Flash Free` (primary, 200K, image/video/audio + reasoning), `Muse Spark 1.3 Contributor Free` (fallback, 1M, image/video/audio/pdf), `Step 5 Preview Free` (fallback, 1M, image/video), `LongCat 2.5 Preview Free` (fallback, 1M, image), `Space Bunny Free` (fallback, 1M, image/video) or `Exo Free` (fallback, 1M, image).
- **Agentic multi-step workflows**: `Big Pickle` (primary, 200K, toolcall+reasoning), `Nemotron 3 Ultra Free` (fallback, 1M), `Step 5 Preview Free` (fallback, 1M), `Exo Free` (fallback, 1M), `LongCat 2.5 Preview Free` (fallback, 1M) or `Space Bunny Free` (1M).
- **Structured decisions**: not in the current `opencode models` output — use `jev-1.13-free` (Free) or `jev-1.13` ($0.042/1M input) via `https://opencode.ai/zen/v1/systemone` for yes/no (`noul`), choice, and score questions.

## Models table

<!-- markdownlint-disable MD060 -->

| Model                           | Input | Output | Cached Read | Category               | Strengths                                                                                                | Status / Notes      | Provider           |
| ------------------------------- | ----- | ------ | ----------- | ---------------------- | -------------------------------------------------------------------------------------------------------- | ------------------- | ------------------ |
| Big Pickle                      | Free  | Free   | Free        | General-purpose        | Stealth model; 200K context (160K input / 32K output); reasoning + toolcall; free feedback period.       | Free (limited time) | OpenCode           |
| Exo Free                        | Free  | Free   | Free        | Reasoning & vision     | Preview reasoning model; 1M context (131K output); text + image; high effort; provider not disclosed.    | Free (limited time) | Undisclosed        |
| Ling 3.0 Flash Fin Free         | Free  | Free   | Free        | Fast & lightweight     | Finance-tuned for research; 262K context (32K output); text only; fast reasoning toggle.                 | Free (limited time) | InclusionAI        |
| Ling 3.1 Flash Free             | Free  | Free   | Free        | Fast & lightweight     | Low-latency extraction/automation; 262K context (32K output); text only; reasoning toggle.              | Free (limited time) | InclusionAI        |
| LongCat 2.5 Preview Free        | Free  | Free   | Free        | Reasoning & vision     | Preview build; 1M context (131K output); text + image; reasoning + toolcall; zero-retention.             | Free (limited time) | Meituan            |
| MiMo-V2.6-Flash Free            | Free  | Free   | Free        | Reasoning & vision     | Open-weights; 200K context (32K output); image/video/audio + reasoning; replaces MiMo-V2.5.              | Free (limited time) | Xiaomi             |
| Muse Spark 1.3 Contributor Free | Free  | Free   | Free        | Reasoning & vision     | Meta's model; 1M context (131K output); multimodal image/video/audio/pdf; prompts may train Meta models. | Free (limited time) | Meta               |
| Nemotron 3 Ultra Free           | Free  | Free   | Free        | Deep reasoning         | NVIDIA's largest model; 1M context (128K output); deep reasoning + toolcall.                             | Free (limited time) | NVIDIA             |
| Nemotron 3.5 Lightning Free     | Free  | Free   | Free        | Fast & lightweight     | NVIDIA's fast MoE; 262K context (262K output); text only; reasoning + toolcall + structured output.      | Free (limited time) | NVIDIA             |
| Space Bunny Free                | Free  | Free   | Free        | General-purpose/vision | Stealth model; 1M context (524K input / 524K output); image/video + reasoning; zero-retention.           | Free (limited time) | OpenCode (stealth) |
| Step 5 Preview Free             | Free  | Free   | Free        | Reasoning & vision     | StepFun flagship base model; 1M context (64K output); image/video; reasoning + toolcall; zero-retention. | Free (limited time) | StepFun            |

<!-- markdownlint-enable MD060 -->

No long-context surcharges apply to the current free models. All 11 models above are `$0` for input / cached read / output (see Pricing).

`MiMo-V2.5 Free`, `Muse Spark 1.2 Contributor Free`, `DeepSeek V4 Flash Free`, and `Jev 1.13 Free` appear in the Zen catalog (`models.dev`) and/or `https://opencode.ai/zen/v1/models` but are not in the current `opencode models` output for this workspace. `Fledge Alpha Free` (previewed 2026-10-01) has left both the `opencode models` output and the Zen model list; treat it as retired.

## Availability & billing

- Billing is **pay-as-you-go**: you're charged per token (input, cached read, cached write, output) in USD.
- All models in the current subscription (`Big Pickle`, `Exo Free`, `Ling 3.0 Flash Fin Free`, `Ling 3.1 Flash Free`, `LongCat 2.5 Preview Free`, `MiMo-V2.6-Flash Free`, `Muse Spark 1.3 Contributor Free`, `Nemotron 3 Ultra Free`, `Nemotron 3.5 Lightning Free`, `Space Bunny Free`, `Step 5 Preview Free`) have **no cost** during the limited-time free period.
- `Muse Spark 1.3 Contributor Free` allows prompts and completions to be used for training future Meta models.
- `Space Bunny Free`, `LongCat 2.5 Preview Free`, and `Step 5 Preview Free` follow a zero-retention policy and do not use your data for training (contrast with `Big Pickle`/`Exo Free`/`MiMo`/`Ling`/`Nemotron` free endpoints, which may log use for feedback/improvement — see Privacy in Zen docs).
- `Jev 1.13` (paid, $0.042/1M input) and `Jev 1.13 Free` remain available via the SystemOne endpoint `https://opencode.ai/zen/v1/systemone` even when not listed in `opencode models`.
- Credit card fees are passed along at cost (4.4% + $0.30 per transaction).
- Auto-reload: if your balance goes below $5, Zen automatically reloads $20 (configurable).

### Per-token pricing (per 1M tokens)

- Free models: $0 for all token classes (input, cached read, output) — no cached-write charge.
- No long-context surcharges apply to the current free models.
- Prompt caching is supported with cache read and cache write pricing (free tier = $0).
- Paid reference from `https://opencode.ai/docs/zen/` (not in current subscription): `Jev 1.13` at $0.042 input / Free output; all other Zen models are pay-as-you-go (e.g. `Muse Spark 1.3` $1.25/$4.25, `Muse Spark 1.2` $1.25/$4.25) — see Zen docs for full table.

## Quick recommendations by task

- **General-purpose coding & writing**: `Big Pickle`, `Space Bunny Free` (1M stealth alternative).
- **Fast / repetitive work**: `Ling 3.1 Flash Free`, `Ling 3.0 Flash Fin Free`, `Nemotron 3.5 Lightning Free`.
- **Finance research**: `Ling 3.0 Flash Fin Free` (finance-tuned), `Nemotron 3 Ultra Free` (deeper analysis).
- **Deep reasoning & debugging**: `Nemotron 3 Ultra Free`, `Exo Free`, `Muse Spark 1.3 Contributor Free`, `Space Bunny Free`.
- **Working with visuals & multimodal prompts**: `MiMo-V2.6-Flash Free`, `Muse Spark 1.3 Contributor Free`, `Step 5 Preview Free`, `LongCat 2.5 Preview Free`, `Space Bunny Free`, `Exo Free`.
- **Agentic workflows**: `Big Pickle`, `Nemotron 3 Ultra Free`, `Step 5 Preview Free`, `Exo Free`, `LongCat 2.5 Preview Free`, `Space Bunny Free`.
- **Structured decisions / routing**: `Jev 1.13 Free` via SystemOne endpoint (not in current `opencode models`; paid `Jev 1.13` also available).
- **Budget-friendly / free**: all 11 models above are free.

## Examples

- **Coding prompt**: "Write a Python function that normalizes timestamps, document it, and add pytest coverage." Recommended: `Big Pickle`, `MiMo-V2.6-Flash Free`.
- **README or docs**: "Generate a usage section with badges, CLI examples, and troubleshooting notes." Recommended: `Big Pickle`.
- **Zabbix config**: "Create a Zabbix item/trigger for disk occupancy > 85% with macros and recovery actions." Recommended: `Big Pickle` or `Ling 3.0 Flash Fin Free` (fast).
- **Ansible refactor**: "Refactor roles into a common collection and sync handlers across playbooks." Recommended: `Big Pickle`, `Nemotron 3 Ultra Free`.
- **Visual debugging**: "Analyze this screenshot of the UI and suggest CSS/layout fixes." Recommended: `MiMo-V2.6-Flash Free`, `Muse Spark 1.3 Contributor Free`, `Step 5 Preview Free`, `LongCat 2.5 Preview Free`, `Space Bunny Free`, `Exo Free` (all accept image input).
- **Bulk extraction**: "Pull the hostname, IP, and last-seen timestamp from 500 lines of pasted log output as CSV." Recommended: `Ling 3.1 Flash Free` (262K context, low latency), `Nemotron 3.5 Lightning Free`.
- **Finance research**: "Compare two ETFs over five years and produce a short investment memo with risks." Recommended: `Ling 3.0 Flash Fin Free`, `Nemotron 3 Ultra Free`.
- **Structured routing**: "Classify each support ticket as urgent, returns, shipping, or billing." Recommended: `Jev 1.13 Free` via `https://opencode.ai/zen/v1/systemone` (choice question).
- **Long-running agent task**: "Analyze a large codebase, diagnose a cross-service deadlock, and implement a verified fix." Recommended: `Nemotron 3 Ultra Free` (1M context, 128K output), `Exo Free` (1M, 131K output), `Step 5 Preview Free` (1M, 64K output), `LongCat 2.5 Preview Free` (1M, 131K output), `Space Bunny Free` (1M, 524K output), `Muse Spark 1.3 Contributor Free` (1M) or `Big Pickle`.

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
`mimo-v2.5-free`, `muse-spark-1.2-contributor-free`, `deepseek-v4-flash-free`, `jev-1.13-free`)
belong in the "not exposed" note, not the model table. Models that have left both the `opencode
models` output and the Zen model list (currently `fledge-alpha-free`) are retired: drop them from
the table and record the retirement in the "Changes since" bullets.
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
