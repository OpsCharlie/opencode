<!-- markdownlint-disable MD013 -->

# OpenRouter Models Overview

This document tracks which OpenRouter models are available to this workspace (via
`opencode api get /api/model`) along with their strengths, pricing, and recommended task
mappings.

Last synced: 2026-12-29 (opencode v2.6.7)

## Overview

- Provider id: `openrouter`. The enabled chat catalogue in OpenCode for this workspace holds
  **354 entries**: 324 concrete upstream models, 4 `openrouter/*` routers, and 26 rolling
  `~…-latest` aliases. Every entry currently reports `enabled: true` (UI model-picker switches
  are favourites/visibility, not catalogue availability).
- OpenRouter is a **gateway**, not a model vendor. One OpenAI-compatible API fronts many upstream
  providers, and OpenRouter picks the upstream endpoint per request (with automatic failover).
- The models table below is a **curated subset** (frontier, reasoning, coding, multimodal, fast,
  research). For the rest of the catalogue use `opencode api get /api/model`, the OpenRouter
  models API (`https://openrouter.ai/api/v1/models`), or models.dev (`.openrouter.models`).
- **Selection policy — cheap first, expensive fallback**: for each task intent and agent slot we
  pick a good cheap `primary` model, and step up to more expensive `fallback` models only when the
  primary fails, hits rate limits, truncates, or produces poor results. (Exception: the `free`
  lane starts at $0 and falls back to other $0 `:free` models first.)
- **Pricing source of truth**: prices in this document come from the OpenRouter models API
  (`https://openrouter.ai/api/v1/models`), which is what the account is billed on. OpenCode's
  `/api/model` mirrors models.dev and can lag on price; models.dev reports placeholder `0` cost
  for paid OpenRouter routers (`openrouter/openrouter/auto`, `openrouter/openrouter/fusion`, `openrouter/openrouter/pareto-code`),
  where the OpenRouter API reports `-1` and bills whatever model the router selects.
- **Context / max output source**: `Context` and `Max output` columns use OpenCode's
  `/api/model` `limit` values, because those are the client-side limits OpenCode enforces
  (compaction and `max_tokens`). OpenRouter's API advertises larger limits on some models —
  notably 1M context for Claude (OpenCode reports 432K) and 1.05M for GPT-6 Astra/Sol/Terra/Luna
  (OpenCode reports 400K) — and higher provider-dependent output ceilings on some Gemini, GLM,
  Qwen and Mistral-class endpoints.
- **Pricing is pass-through**: OpenRouter adds no markup on inference, but charges a **5.5% fee
  ($0.80 minimum)** when credits are bought (5% for crypto payments).
- **Free models** exist as `:free` catalogue variants and through the `openrouter/openrouter/free` router. They
  are rate limited to 50 requests/day in total, rising to 1000/day once at least $10 of credits
  have been purchased.
- Four **OpenRouter-native routers** (`openrouter/openrouter/auto`, `openrouter/openrouter/free`, `openrouter/openrouter/fusion`,
  `openrouter/openrouter/pareto-code`) sit on top of the model catalogue (the `bodybuilder` router has left
  the catalogue).
- Changes since the initial OpenRouter sync (2026-11-15):
  - Converted this document from the OpenCode Zen catalogue to OpenRouter; the Zen model list,
    the SystemOne endpoint and the Zen billing rules are gone.
  - Replaced the Zen free-model lane with OpenRouter's `:free` variants and the `openrouter/openrouter/free`
    router.
  - Added rolling `~…-latest` aliases (now 26 live) and the OpenRouter-native routers.
  - 2026-12-29 sync: switched all recommendations from capability-first to **cheap-first with
    more expensive fallbacks**; refreshed prices, context/output limits, and alias list from the
    live APIs; fixed `~google/gemini-helium-latest` (was non-existent `gemini-hydrogen-latest`);
    added missing aliases `~moonshotai/kimi-pro-latest:tee` and `~z-ai/glm-latest:tee`; removed
    retired `mistralai/devstral-2512` and `baidu/ernie-5.5-flash-preview:free`; de-duplicated
    `scaledown/toolcall:free`; added live free models `z-ai/glm-5.3:free` and
    `prime-intellect/intellect-4:free`; added `xiaomi/mimo-v2.6-pro` to the curated table.

## Setup

- Connect OpenRouter with `/connect` (choose **OpenRouter**) or hand the server an API key:
  `OPENROUTER_API_KEY`.
- Model ids are the full OpenRouter slug after the provider prefix:
  `openrouter/anthropic/claude-sonnet-5.5`. The provider segment ends at the first `/`; the model
  segment may contain further `/` (and aliases start with `~`, e.g.
  `openrouter/~z-ai/glm-flash-latest`).
- Reasoning effort is a **variant**: `openrouter/anthropic/claude-opus-5.5#high`.
  - `openrouter/~deepseek/deepseek-flash-latest` supports `#none`, `#low`, `#high`, `#max`.
  - `openrouter/~z-ai/glm-flash-latest` supports `#low`, `#high`, `#max` (no `#none` variant).
  - `openrouter/qwen/qwen3-coder-next` is non-reasoning (no variants).
- When overriding the endpoint (`providers.openrouter.settings.baseURL`), keep the native
  OpenRouter package so OpenRouter request and reasoning behaviour is preserved.

## Agent quick model map

Deployment uses `models.openrouter.json` (checked 2026-12-29 with OpenCode v2.6.7 against the
live `/api/model` catalogue). Primaries are **cheap models matched to each slot's intent**;
fallbacks below are recommendations for `/model` and manual switching (`/models`), **not
automatic failover settings** — OpenCode V2 config has no model-fallback field, and
`__deploy.sh` pins a single model string per slot.

Configured primaries in `models.openrouter.json`:

| Slot | Configured primary | Price in/out (per 1M) | Why this slot fits | More expensive fallbacks (in step-up order) |
| --- | --- | --- | --- | --- |
| `model` (default) | `openrouter/openrouter/free` | $0 / $0 | Free general chat (200K context, 8K output cap, 50 req/day free limit) | `openrouter/~deepseek/deepseek-flash-latest` ($0.015/$0.06), `openrouter/~z-ai/glm-flash-latest` ($0.075/$0.25), `openrouter/~openai/gpt-terra-latest` ($1/$5) |
| `title` | `openrouter/~deepseek/deepseek-flash-latest` | $0.015 / $0.06 | Ultra-cheap title generation with `#none` reasoning option | `openrouter/~openai/gpt-luna-latest` ($0.10/$0.50), `openrouter/~openai/gpt-terra-latest` ($1/$5) |
| `explore` | `openrouter/~deepseek/deepseek-flash-latest` | $0.015 / $0.06 | High-volume file reading/search on 1M context, $0.0003 cache read | `openrouter/~z-ai/glm-flash-latest` ($0.075/$0.25), `openrouter/~openai/gpt-luna-latest` ($0.10/$0.50) |
| `plan` | `openrouter/~deepseek/deepseek-flash-latest` | $0.015 / $0.06 | Cheap reasoning with `#low`/`#high`/`#max` escalation before switching models | `openrouter/z-ai/glm-5.3` ($0.45/$2), `openrouter/deepseek/deepseek-v4-pro` ($0.89/$1.51), `openrouter/~anthropic/claude-opus-latest` ($4/$20) |
| `build` | `openrouter/~z-ai/glm-flash-latest` | $0.075 / $0.25 | Cheap agentic coding on 1M context, text+image+video input | `openrouter/qwen/qwen3-coder-next` ($0.12/$0.80, text-only), `openrouter/z-ai/glm-5.3` ($0.45/$2), `openrouter/~anthropic/claude-sonnet-latest` ($2/$10) |
| `implementer` | `openrouter/~z-ai/glm-flash-latest` | $0.075 / $0.25 | Same cheap coding lane as `build` for multi-step edits | `openrouter/qwen/qwen3-coder-next` ($0.12/$0.80), `openrouter/deepseek/deepseek-v4-pro` ($0.89/$1.51), `openrouter/anthropic/claude-sonnet-5.5` ($2/$10) |
| `code-reviewer` | `openrouter/qwen/qwen3-coder-next` | $0.12 / $0.80 | Qwen family differs from Z.ai `build`/`implementer` and DeepSeek default; non-reasoning, fast, 64K output | `openrouter/deepseek/deepseek-v4-pro` ($0.89/$1.51), `openrouter/~openai/gpt-terra-latest` ($1/$5), `openrouter/~openai/gpt-sol-latest` ($2/$10) |
| `spec-reviewer` | `openrouter/~deepseek/deepseek-flash-latest` | $0.015 / $0.06 | Cheap spec/plan verification; different family from Z.ai builders | `openrouter/z-ai/glm-5.3` ($0.45/$2), `openrouter/~anthropic/claude-sonnet-latest` ($2/$10), `openrouter/~anthropic/claude-opus-latest` ($4/$20) |

Machine-readable selection map for the `/model` command: the first pick is the cheap `primary`,
the rest are `fallback` options ordered from cheaper to more expensive escalation steps.

```yaml
profile: openrouter
categories:
  general:    { primary: "openrouter/~z-ai/glm-flash-latest",          fallback: ["openrouter/qwen/qwen3-coder-next", "openrouter/z-ai/glm-5.3", "openrouter/~anthropic/claude-sonnet-latest", "openrouter/~anthropic/claude-opus-latest"] }
  fast:       { primary: "openrouter/~deepseek/deepseek-flash-latest", fallback: ["openrouter/~z-ai/glm-flash-latest", "openrouter/~openai/gpt-luna-latest", "openrouter/anthropic/claude-haiku-5.5", "openrouter/~openai/gpt-terra-latest"] }
  reasoning:  { primary: "openrouter/~deepseek/deepseek-flash-latest", fallback: ["openrouter/z-ai/glm-5.3", "openrouter/deepseek/deepseek-v4-pro", "openrouter/~openai/gpt-sol-latest", "openrouter/~anthropic/claude-opus-latest"] }
  multimodal: { primary: "openrouter/~z-ai/glm-flash-latest",          fallback: ["openrouter/google/gemini-3.8-flash", "openrouter/openai/gpt-6.1-terra", "openrouter/google/gemini-4-carbon"] }
  agentic:    { primary: "openrouter/~z-ai/glm-flash-latest",          fallback: ["openrouter/qwen/qwen3-coder-next", "openrouter/deepseek/deepseek-v4-pro", "openrouter/~openai/gpt-terra-latest", "openrouter/anthropic/claude-sonnet-5.5"] }
  free:       { primary: "openrouter/openrouter/free",                 fallback: ["openrouter/z-ai/glm-5.3:free", "openrouter/nvidia/nemotron-3.5-lightning:free", "openrouter/prime-intellect/intellect-4:free"] }
```

Cheap primary picks first, with more expensive fallback escalation:

- **General-purpose coding and writing**: `openrouter/~z-ai/glm-flash-latest` (primary,
  $0.075/$0.25), then `openrouter/qwen/qwen3-coder-next` ($0.12/$0.80, text-only), then
  `openrouter/z-ai/glm-5.3` ($0.45/$2), `openrouter/~anthropic/claude-sonnet-latest` ($2/$10) and
  `openrouter/~anthropic/claude-opus-latest` ($4/$20) as expensive fallbacks.
- **Fast/repetitive tasks (titles, extraction, exploration)**: `openrouter/~deepseek/deepseek-flash-latest`
  (primary, $0.015/$0.06 — about 6.7x cheaper input than Luna), then
  `openrouter/~z-ai/glm-flash-latest` ($0.075/$0.25), `openrouter/~openai/gpt-luna-latest` ($0.10/$0.50),
  `openrouter/anthropic/claude-haiku-5.5` ($0.10/$0.50, non-OpenAI family at the same price), and
  `openrouter/~openai/gpt-terra-latest` ($1/$5) if the task turns out to need a stronger model.
- **Deep reasoning/debugging**: `openrouter/~deepseek/deepseek-flash-latest` (primary, $0.015/$0.06;
  try `#high` variant first — variants change reasoning effort without switching model), then
  `openrouter/z-ai/glm-5.3` ($0.45/$2), `openrouter/deepseek/deepseek-v4-pro` ($0.89/$1.51),
  `openrouter/~openai/gpt-sol-latest` ($2/$10) and `openrouter/~anthropic/claude-opus-latest` ($4/$20).
  `openrouter/reflection/beam-1.0-501b-a23b` ($0.125/$0.40) is another cheap reasoning step-up.
- **Multimodal/visual tasks**: `openrouter/~z-ai/glm-flash-latest` (primary, $0.075/$0.25,
  text+image+video), then `openrouter/google/gemini-3.8-flash` ($0.825/$4.125, adds audio+pdf),
  `openrouter/openai/gpt-6.1-terra` ($1/$5, image+pdf), and `openrouter/google/gemini-4-carbon`
  ($4/$20, audio+video+image+pdf; 64K max output in OpenCode) as expensive fallbacks.
- **Agentic multi-step workflows**: `openrouter/~z-ai/glm-flash-latest` (primary, $0.075/$0.25),
  then `openrouter/qwen/qwen3-coder-next` ($0.12/$0.80, coding-specialist, text-only),
  `openrouter/deepseek/deepseek-v4-pro` ($0.89/$1.51), `openrouter/~openai/gpt-terra-latest` ($1/$5)
  and `openrouter/anthropic/claude-sonnet-5.5` ($2/$10).
- **Free lane**: `openrouter/openrouter/free` (primary, $0) or a pinned `:free` model for more
  predictable behaviour (for example `openrouter/z-ai/glm-5.3:free` for text reasoning or
  `openrouter/google/gemma-4-31b-it:free` for image/video). Other free fallbacks:
  `openrouter/nvidia/nemotron-3.5-lightning:free` and `openrouter/prime-intellect/intellect-4:free`.
  When free daily quota (50 req/day) runs out, the cheapest paid escape hatch is
  `openrouter/~deepseek/deepseek-flash-latest` at $0.015/$0.06.
- **Cross-family review**: `code-reviewer` uses Qwen (`qwen/qwen3-coder-next`) while
  `build`/`implementer` use Z.ai (`~z-ai/glm-flash-latest`) and `plan`/`spec-reviewer` use DeepSeek,
  so reviews avoid shared vendor blind spots. If you switch `build` to another vendor, keep the
  reviewer from a different family than the builder.
- **Why cheap paid models beat `openrouter/openrouter/free` on `build`**: `openrouter/openrouter/free` is capped at 8K
  output tokens per reply in OpenCode's catalogue and routes to mixed upstream families (so
  cross-family review is unpredictable and long file edits truncate). Keep it on default `model`
  for free chat; use `~z-ai/glm-flash-latest` for `build`.

## Models table

<!-- markdownlint-disable MD060 -->

| Model | opencode ID | Context | Max output | Input | Output | Cache read | Modalities | Strengths |
| --- | --- | ---: | ---: | ---: | ---: | ---: | --- | --- |
| Claude Fable 5.2 | `openrouter/anthropic/claude-fable-5.2` | 432K | 128K | $8 | $40 | $0.20 | text+image+pdf | Frontier: highest-capability Claude; expensive fallback for creative/analysis work. |
| Claude Opus 5.5 | `openrouter/anthropic/claude-opus-5.5` | 432K | 128K | $4 | $20 | $0.20 | text+image+pdf | Frontier reasoning: flagship Claude; expensive fallback for hard multi-step work. |
| GPT-6 Astra | `openrouter/openai/gpt-6-astra` | 400K | 128K | $10 | $50 | $1 | text+image+pdf | Frontier: long-horizon coding/planning; last-resort expensive fallback ($10/$50). |
| GPT-6.1 Sol | `openrouter/openai/gpt-6.1-sol` | 400K | 128K | $2 | $10 | $0.10 | text+image+pdf | Frontier value: strong coding/computer use; premium review/reasoning fallback. |
| Gemini 4 Carbon | `openrouter/google/gemini-4-carbon` | 1M | 64K | $4 | $20 | $0.20 | text+image+video+audio+pdf | Frontier multimodal: audio/video/pdf/image; expensive fallback (64K output cap here). |
| Grok 4.20 | `openrouter/x-ai/grok-4.20` | 2M | 1.8M | $1.25 | $2.50 | $0.20 | text+image+pdf | Reasoning on a 2M window; non-Anthropic/OpenAI fallback with low token prices. |
| Grok 4.7 | `openrouter/x-ai/grok-4.7` | 500K | 500K | $2 | $6 | $0.50 | text+image+pdf | Deep reasoning and agentic tool use from xAI; mid-priced non-GPT/Claude fallback. |
| Beam 1.0 501B A23B | `openrouter/reflection/beam-1.0-501b-a23b` | 1M | 128K | $0.125 | $0.40 | $0.015 | text | Budget reasoning: sparse MoE (23B active) at $0.125/$0.40, strong value step-up. |
| DeepSeek V4 Pro | `openrouter/deepseek/deepseek-v4-pro` | 1M | 384K | $0.89 | $1.5069 | $0.20 | text | Budget flagship MoE (1.6T/49B active): reasoning/coding step-up at $0.89/$1.51. |
| Kimi K3 | `openrouter/moonshotai/kimi-k3` | 1M | 1M | $0.192 | $15.90 | $0.182 | text+image+video | Multimodal agentic: cheap input ($0.192) but pricey output ($15.90); short outputs. |
| Claude Sonnet 5.5 | `openrouter/anthropic/claude-sonnet-5.5` | 432K | 128K | $2 | $10 | $0.10 | text+image+pdf | Balanced Claude for features/bugfixes; premium coding fallback (not default here). |
| GPT-6.1 Terra | `openrouter/openai/gpt-6.1-terra` | 400K | 128K | $1 | $5 | $0.05 | text+image+pdf | OpenAI mid-tier coding/agentic work and screenshot understanding; $1/$5 fallback. |
| GLM-5.3 | `openrouter/z-ai/glm-5.3` | 1M | 128K | $0.45 | $2 | $0 | text | Budget flagship reasoning/coding: strong software engineering at $0.45/$2, text-only. |
| Qwen 3.8 Max Prime | `openrouter/qwen/qwen3.8-max-prime` | 1M | 128K | $4 | $12 | $0.50 | text+image+video | Qwen flagship for visual reasoning and agent tasks; pricey fallback tier. |
| Qwen3 Coder Next | `openrouter/qwen/qwen3-coder-next` | 256K | 64K | $0.12 | $0.80 | $0.07 | text | Budget coding/review specialist ($0.12/$0.80); non-reasoning, text-only, 64K output. |
| MiMo-V2.6-Pro | `openrouter/xiaomi/mimo-v2.6-pro` | 1M | 128K | $0.435 | $0.87 | $0.0036 | text+image+video+audio | Budget multimodal flagship: coding/agent work, audio/image/video input, cheap cache. |
| Kimi K2.7 Code | `openrouter/moonshotai/kimi-k2.7-code` | 256K | 256K | $0.63 | $3.50 | $0.15 | text+image | Coding-focused Kimi for end-to-end repo tasks; mid-priced step-up. |
| Hy4 | `openrouter/tencent/hy4` | 1M | 64K | $0.417 | $1.2505 | $0.021 | text+image | Coding & agentic: Tencent hybrid reasoning with very cheap cache reads. |
| MiniMax-M3 | `openrouter/minimax/minimax-m3` | 1M | 512K | $0.30 | $1.20 | $0.06 | text+image+video | Long-context multimodal coding and agent planning at $0.30/$1.20. |
| Command A+ | `openrouter/cohere/command-a-plus` | 192K | 64K | $0.30 | $1.50 | $0.15 | text+image | Agentic: multilingual enterprise tool use with structured output. |
| GLM 5.3 FlashX | `openrouter/z-ai/glm-5.3-flashx` | 1M | 128K | $0.37 | $1.25 | $0.075 | text+image+video | Multimodal: GLM vision line for screenshots, documents and video. |
| Nemotron 3.5 Super VL | `openrouter/nvidia/nemotron-3.5-super-vl` | 1M | 8K | $0.15 | $0.47 | $0.02 | text+image+video | Multimodal vision-language reasoning; OpenCode catalog caps output at 8K. |
| Seed 2.0 Mini | `openrouter/bytedance-seed/seed-2.0-mini` | 256K | 128K | $0.10 | $0.40 | - | text+image+video | Multimodal: ByteDance mini model for fast image/video understanding. |
| Particle-1 | `openrouter/particle-ai/particle-1` | 1M | 128K | $0.07 | $0.50 | $0.03 | text+image | Budget multimodal reasoning for visual analysis, planning and tool use. |
| Inkling 2 Small | `openrouter/thinkingmachines/inkling-2-small` | 1M | 40K | $0.19 | $1.50 | - | text+image | Compact multimodal reasoning; 40K max output in OpenCode's catalog. |
| GPT-6 Luna | `openrouter/openai/gpt-6-luna` | 400K | 128K | $0.10 | $0.50 | $0.01 | text+image+pdf | Fast: concrete GPT Luna model at $0.10/$0.50 with PDF/image input. |
| Claude Haiku 5.5 | `openrouter/anthropic/claude-haiku-5.5` | 432K | 128K | $0.10 | $0.50 | $0.01 | text+image+pdf | Fast: Claude-tier light work at $0.10/$0.50; alternative to DeepSeek/GLM Flash. |
| GPT-5.4 mini | `openrouter/openai/gpt-5.4-mini` | 400K | 128K | $0.75 | $4.50 | $0.075 | text+image+pdf | Fast: coding subagents and quick tool use; costs more than Luna/DeepSeek Flash. |
| GPT-5.4 nano | `openrouter/openai/gpt-5.4-nano` | 400K | 128K | $0.20 | $1.25 | $0.02 | text+image+pdf | Fast: routing, extraction and bulk automation at $0.20/$1.25. |
| Gemini 3.8 Flash | `openrouter/google/gemini-3.8-flash` | 1M | 64K | $0.825 | $4.125 | $0.0825 | text+image+video+audio+pdf | Multimodal mid-lane: audio/video/image/pdf input; cheaper than Gemini 4 Carbon. |
| GLM-5.3-Flash | `openrouter/z-ai/glm-5.3-flash` | 1M | 128K | $0.075 | $0.25 | $0.015 | text+image+video | Fast: cheap 1M-context multimodal coding/agent model ($0.075/$0.25). |
| MiniMax-M3.1-Flash | `openrouter/minimax/minimax-m3.1-flash` | 1M | 512K | $0.15 | $0.60 | $0.015 | text+image+video | Fast: long-context multimodal coding and agent tasks at $0.15/$0.60. |
| Nemotron 3.5 Lightning | `openrouter/nvidia/nemotron-3.5-lightning` | 256K | 256K | $0.05 | $0.16 | $0.01 | text | Fast: NVIDIA MoE for efficient text reasoning and tool agents ($0.05/$0.16). |
| Ling 3.1 Flash | `openrouter/inclusionai/ling-3.1-flash` | 1M | 256K | $0.40 | $1.20 | $0.08 | text | Text agent model; repriced to $0.40/$1.20, no longer a budget-first pick. |
| MiMo-V2.6-Flash | `openrouter/xiaomi/mimo-v2.6-flash` | 1M | 128K | $0.14 | $0.28 | $0.0028 | text+image+video+audio | Fast: multimodal agent loops with very cheap cache reads ($0.0028) and video/audio. |
| DeepSeek V4.1 Flash | `openrouter/deepseek/deepseek-v4.1-flash` | 1M | 384K | $0.05 | $0.24 | $0.018 | text+image | Fast: concrete DeepSeek Flash model ($0.05/$0.24); pricier than the current Flash Latest alias. |
| Fugu Ultra | `openrouter/sakana/fugu-ultra` | 1M | 128K | $5 | $30 | $0.50 | text+image | Research: quality-first multi-agent deliberation; expensive ($5/$30). |
| Sonar Deep Research | `openrouter/perplexity/sonar-deep-research` | 128K | 115K | $2 | $8 | - | text | Research: web-grounded cited answers; tools=false, cannot run an agent loop. |

<!-- markdownlint-enable MD060 -->

Prices are base-tier USD per 1M tokens from the OpenRouter models API
(`https://openrouter.ai/api/v1/models`). Some models charge more above a prompt-length threshold
(`pricing.overrides` with `min_prompt_tokens` — e.g. GPT-6 family above 272K prompt tokens,
Grok 4.x above 200K, Haiku 5.5 above 100K) or vary by time of day (`minimax-m3.1-flash` is half
price 15:00–01:00 UTC); check `pricing.overrides` before estimating very long-context jobs.
`Context` and `Max output` are OpenCode `/api/model` limits (what OpenCode enforces for compaction
and `max_tokens`). OpenRouter's API advertises 1M context for Claude models, 1.05M for GPT-6
Astra/Sol/Terra/Luna (concrete and `~` aliases), and higher output ceilings on some endpoints
(e.g. 943,718 tokens on top providers for `glm-5.3`/`glm-5.3-flash`/`gemini-4-carbon` and 235,929
for `qwen3-coder-next`), so OpenCode's values can be lower.
`Cache read` is the prompt cache-read price (`-` where the provider exposes no cache-read price;
`$0` where reported as free). Anthropic and GPT-6 models also charge cache-write fees (1.25x base
input price at the standard tier, omitted from the table for width; check `input_cache_write`).
Perplexity's Sonar family answers with citations but has `tools: false` in OpenCode, so it cannot
drive an agent tool loop.

## OpenRouter-native routers

These are OpenRouter products rather than upstream models; their price depends on the model the
router picks. OpenRouter's models API reports `-1` for `auto`, `fusion` and `pareto-code`, while
OpenCode's `/api/model` (models.dev) reports placeholder `0` cost — you still pay whatever model
is selected, except for `openrouter/openrouter/free`, which is genuinely $0.

<!-- markdownlint-disable MD060 -->

| Router | opencode ID | Context | Max output | Tools | Purpose |
| --- | --- | ---: | ---: | --- | --- |
| Auto Router | `openrouter/openrouter/auto` | 2M | 2M | true | Picks a model per request across a broad catalogue; price/quality vary per routed model. |
| Free Models Router | `openrouter/openrouter/free` | 200K | 8K | true | Routes to a free model ($0); 8K output cap and 50 req/day free limit make it best for light chat. |
| Fusion | `openrouter/openrouter/fusion` | 1M | 128K | false | Multi-model deliberation with web search/fetch; `tools: false` in OpenCode, so not for agent tool loops. |
| Pareto Code Router | `openrouter/openrouter/pareto-code` | 2M | 200K | true | Coding shortlist ranked by benchmarks and cost; pays whatever model is picked. |

<!-- markdownlint-enable MD060 -->

## Rolling `~latest` aliases

An alias always redirects to the newest release of its family, so it survives a model refresh
without a config change. The tradeoffs: an alias can switch the upstream model overnight (changing
behaviour and supported reasoning variants), and it carries **its own price**, which can be higher
or lower than the concrete model it currently tracks.

All **26** live `~…-latest` aliases in OpenCode's enabled catalogue are listed below. Prices are
from the OpenRouter models API; `Context` is OpenCode's `/api/model` limit (OpenRouter advertises
1M context for the Anthropic aliases and 1.05M for GPT Astra/Sol/Terra/Luna aliases).

<!-- markdownlint-disable MD060 -->

| Alias | opencode ID | Context | Input | Output | Family |
| --- | --- | ---: | ---: | ---: | --- |
| `~anthropic/claude-fable-latest` | `openrouter/~anthropic/claude-fable-latest` | 432K | $8 | $40 | Claude Fable |
| `~anthropic/claude-haiku-latest` | `openrouter/~anthropic/claude-haiku-latest` | 432K | $0.10 | $0.50 | Claude Haiku |
| `~anthropic/claude-opus-latest` | `openrouter/~anthropic/claude-opus-latest` | 432K | $4 | $20 | Claude Opus |
| `~anthropic/claude-sonnet-latest` | `openrouter/~anthropic/claude-sonnet-latest` | 432K | $2 | $10 | Claude Sonnet |
| `~deepseek/deepseek-flash-latest` | `openrouter/~deepseek/deepseek-flash-latest` | 1M | $0.015 | $0.06 | DeepSeek Flash |
| `~deepseek/deepseek-flash-latest:tee` | `openrouter/~deepseek/deepseek-flash-latest:tee` | 1M | $0.21 | $1.10 | DeepSeek Flash (TEE) |
| `~deepseek/deepseek-pro-latest` | `openrouter/~deepseek/deepseek-pro-latest` | 1M | $1.32 | $3.96 | DeepSeek Pro |
| `~deepseek/deepseek-v4-flash-latest` | `openrouter/~deepseek/deepseek-v4-flash-latest` | 1M | $0.06 | $0.18 | DeepSeek V4 Flash |
| `~google/gemini-carbon-latest` | `openrouter/~google/gemini-carbon-latest` | 1M | $4 | $20 | Gemini Carbon |
| `~google/gemini-flash-latest` | `openrouter/~google/gemini-flash-latest` | 1M | $1.50 | $7.50 | Gemini Flash |
| `~google/gemini-helium-latest` | `openrouter/~google/gemini-helium-latest` | 1M | $1.50 | $7.50 | Gemini Helium |
| `~google/gemini-neon-latest` | `openrouter/~google/gemini-neon-latest` | 1M | $3 | $15 | Gemini Neon |
| `~google/gemini-pro-latest` | `openrouter/~google/gemini-pro-latest` | 1M | $4 | $20 | Gemini Pro |
| `~moonshotai/kimi-latest` | `openrouter/~moonshotai/kimi-latest` | 1M | $0.192 | $15.90 | Kimi |
| `~moonshotai/kimi-pro-latest` | `openrouter/~moonshotai/kimi-pro-latest` | 1M | $0.30 | $8 | Kimi Pro |
| `~moonshotai/kimi-pro-latest:tee` | `openrouter/~moonshotai/kimi-pro-latest:tee` | 1M | $2.70 | $13.50 | Kimi Pro (TEE) |
| `~openai/gpt-astra-latest` | `openrouter/~openai/gpt-astra-latest` | 400K | $8 | $40 | GPT Astra |
| `~openai/gpt-luna-latest` | `openrouter/~openai/gpt-luna-latest` | 400K | $0.10 | $0.50 | GPT Luna |
| `~openai/gpt-mini-latest` | `openrouter/~openai/gpt-mini-latest` | 400K | $0.75 | $4.50 | GPT mini |
| `~openai/gpt-sol-latest` | `openrouter/~openai/gpt-sol-latest` | 400K | $2 | $10 | GPT Sol |
| `~openai/gpt-terra-latest` | `openrouter/~openai/gpt-terra-latest` | 400K | $1 | $5 | GPT Terra |
| `~x-ai/grok-latest` | `openrouter/~x-ai/grok-latest` | 500K | $2 | $6 | Grok |
| `~z-ai/glm-flash-latest` | `openrouter/~z-ai/glm-flash-latest` | 1M | $0.075 | $0.25 | GLM Flash |
| `~z-ai/glm-flash-latest:tee` | `openrouter/~z-ai/glm-flash-latest:tee` | 1M | $0.08 | $0.50 | GLM Flash (TEE) |
| `~z-ai/glm-latest` | `openrouter/~z-ai/glm-latest` | 1M | $1.40 | $4.40 | GLM |
| `~z-ai/glm-latest:tee` | `openrouter/~z-ai/glm-latest:tee` | 1M | $1.80 | $5.75 | GLM (TEE) |

<!-- markdownlint-enable MD060 -->

Practical alias notes for budget-first setups:

- **Good cheap aliases right now**: `~deepseek/deepseek-flash-latest` ($0.015/$0.06, 1M context,
  text+image) and `~z-ai/glm-flash-latest` ($0.075/$0.25, 1M context, text+image+video) — both are
  cheaper than GPT Luna (`$0.10/$0.50`) and track family upgrades automatically.
- **Prefer concrete over `latest` where the alias costs more**: `~z-ai/glm-latest` is $1.40/$4.40
  while concrete `z-ai/glm-5.3` is $0.45/$2; `~deepseek/deepseek-pro-latest` is $1.32/$3.96 while
  concrete `deepseek/deepseek-v4-pro` is $0.89/$1.51; `~google/gemini-flash-latest` is $1.50/$7.50
  while concrete `google/gemini-3.8-flash` is $0.825/$4.125.
- **Overlapping / dated families**: `~deepseek/deepseek-v4-flash-latest` ($0.06/$0.18, text-only)
  tracks a specific older flash line and costs more than general `deepseek-flash-latest`; prefer
  the general alias. Google has overlapping `pro`/`carbon` ($4/$20) and `flash`/`helium` ($1.50/$7.50)
  pairs — you do not need both.
- **Skip `:tee` unless you need TEE inference**: e.g. `deepseek-flash-latest:tee` ($0.21/$1.10) is
  ~14x the input price of regular `deepseek-flash-latest` and capped at 64K output.
- **Expensive flagship aliases**: `claude-fable-latest` ($8/$40), `gpt-astra-latest` ($8/$40) and
  `claude-opus-latest` ($4/$20) belong only at the bottom of fallback lists, never on `title` or
  routine chat. Note `~openai/gpt-astra-latest` ($8/$40) currently costs less than concrete
  `openai/gpt-6-astra` ($10/$50) — compare before assuming an alias is pricier.

## Free models

Free variants cost nothing but are rate limited to 50 requests/day in total, rising to 1000/day
once at least $10 of credits have been purchased. All 12 pinned `:free` variants currently
advertise tool calling (`tools: true`) in OpenCode's catalogue; `Context` and `Max output` below
are OpenCode `/api/model` limits.

<!-- markdownlint-disable MD060 -->

| Model | opencode ID | Context | Max output | Modalities |
| --- | --- | ---: | ---: | --- |
| Free Models Router | `openrouter/openrouter/free` | 200K | 8K | text+image |
| Gemma 4 26B A4B | `openrouter/google/gemma-4-26b-a4b-it:free` | 256K | 32K | text+image+video |
| Gemma 4 31B | `openrouter/google/gemma-4-31b-it:free` | 256K | 32K | text+image+video |
| LFM3-1.7B | `openrouter/liquid/lfm-3-1.7b:free` | 256K | 8K | text |
| Nemotron 3 Nano Omni | `openrouter/nvidia/nemotron-3-nano-omni-30b-a3b-reasoning:free` | 256K | 64K | text+image+video+audio |
| Nemotron 3 Ultra | `openrouter/nvidia/nemotron-3-ultra-550b-a55b:free` | 1M | 64K | text |
| Nemotron 3.5 Lightning | `openrouter/nvidia/nemotron-3.5-lightning:free` | 1M | 64K | text |
| Nemotron 3.5 Super VL | `openrouter/nvidia/nemotron-3.5-super-vl:free` | 1M | 128K | text+image+video |
| Particle-1 | `openrouter/particle-ai/particle-1:free` | 1M | 128K | text+image |
| INTELLECT-4 | `openrouter/prime-intellect/intellect-4:free` | 1M | 128K | text |
| Flint 1.1 | `openrouter/recursive/flint-v1.1:free` | 256K | 236K | text |
| Toolcall | `openrouter/scaledown/toolcall:free` | 1M | 900K | text |
| GLM 5.3 | `openrouter/z-ai/glm-5.3:free` | 1M | 128K | text |

<!-- markdownlint-enable MD060 -->

## Quick recommendations by task

All lists run **cheap first → more expensive fallback** (prices are input/output per 1M tokens):

- **General-purpose coding & writing**: `openrouter/~z-ai/glm-flash-latest` ($0.075/$0.25),
  `openrouter/qwen/qwen3-coder-next` ($0.12/$0.80), `openrouter/z-ai/glm-5.3` ($0.45/$2),
  `openrouter/~anthropic/claude-sonnet-latest` ($2/$10).
- **Fast / repetitive work (titles, explore, extraction)**: `openrouter/~deepseek/deepseek-flash-latest`
  ($0.015/$0.06), `openrouter/~z-ai/glm-flash-latest` ($0.075/$0.25),
  `openrouter/~openai/gpt-luna-latest` ($0.10/$0.50), `openrouter/anthropic/claude-haiku-5.5` ($0.10/$0.50).
- **Research & analysis**: `openrouter/reflection/beam-1.0-501b-a23b` ($0.125/$0.40),
  `openrouter/deepseek/deepseek-v4-pro` ($0.89/$1.51), `openrouter/x-ai/grok-4.20` ($1.25/$2.50, 2M
  context), then `openrouter/sakana/fugu-ultra` ($5/$30) as an expensive last resort.
- **Deep reasoning & debugging**: `openrouter/~deepseek/deepseek-flash-latest` ($0.015/$0.06, try
  `#high`), `openrouter/z-ai/glm-5.3` ($0.45/$2), `openrouter/deepseek/deepseek-v4-pro` ($0.89/$1.51),
  `openrouter/~openai/gpt-sol-latest` ($2/$10), `openrouter/~anthropic/claude-opus-latest` ($4/$20).
- **Working with visuals & multimodal prompts**: `openrouter/~z-ai/glm-flash-latest` ($0.075/$0.25),
  `openrouter/google/gemini-3.8-flash` ($0.825/$4.125), `openrouter/openai/gpt-6.1-terra` ($1/$5),
  `openrouter/google/gemini-4-carbon` ($4/$20).
- **Agentic workflows**: `openrouter/~z-ai/glm-flash-latest` ($0.075/$0.25),
  `openrouter/qwen/qwen3-coder-next` ($0.12/$0.80), `openrouter/minimax/minimax-m3` ($0.30/$1.20),
  `openrouter/xiaomi/mimo-v2.6-pro` ($0.435/$0.87), `openrouter/moonshotai/kimi-k2.7-code` ($0.63/$3.50),
  `openrouter/deepseek/deepseek-v4-pro` ($0.89/$1.51), `openrouter/~openai/gpt-terra-latest` ($1/$5).
- **Cross-family code review**: `openrouter/qwen/qwen3-coder-next` ($0.12/$0.80) for Z.ai or
  DeepSeek builders, `openrouter/deepseek/deepseek-v4-pro` ($0.89/$1.51) for non-DeepSeek builders,
  then `openrouter/~openai/gpt-terra-latest` ($1/$5) and `openrouter/~openai/gpt-sol-latest` ($2/$10)
  for non-OpenAI builders.
- **Web-grounded research with citations**: `openrouter/perplexity/sonar-deep-research` ($2/$8 —
  `tools: false`, standalone Q&A only, not an agent model).
- **Budget-friendly / free**: `openrouter/openrouter/free` ($0), pinned `openrouter/z-ai/glm-5.3:free` or
  `openrouter/nvidia/nemotron-3.5-lightning:free` ($0), then paid escape hatch `openrouter/~deepseek/deepseek-flash-latest`
  ($0.015/$0.06).

## Examples

Each example lists a cheap primary first and pricier fallbacks after it:

- **Coding prompt**: "Write a Python function that normalizes timestamps, document it, and add pytest coverage." Primary: `openrouter/~z-ai/glm-flash-latest`. Fallbacks: `openrouter/qwen/qwen3-coder-next`, `openrouter/~anthropic/claude-sonnet-latest`.
- **README or docs**: "Generate a usage section with badges, CLI examples, and troubleshooting notes." Primary: `openrouter/~z-ai/glm-flash-latest`. Fallbacks: `openrouter/~openai/gpt-terra-latest`, `openrouter/anthropic/claude-sonnet-5.5`.
- **Zabbix config**: "Create a Zabbix item/trigger for disk occupancy > 85% with macros and recovery actions." Primary: `openrouter/~deepseek/deepseek-flash-latest` (fast, cheap). Fallbacks: `openrouter/z-ai/glm-5.3`, `openrouter/~openai/gpt-terra-latest`.
- **Ansible refactor**: "Refactor roles into a common collection and sync handlers across playbooks." Primary: `openrouter/~z-ai/glm-flash-latest`. Fallbacks: `openrouter/qwen/qwen3-coder-next`, `openrouter/deepseek/deepseek-v4-pro`.
- **Visual debugging**: "Analyze this screenshot of the UI and suggest CSS/layout fixes." Primary: `openrouter/~z-ai/glm-flash-latest`. Fallbacks: `openrouter/google/gemini-3.8-flash`, `openrouter/google/gemini-4-carbon`.
- **Bulk extraction**: "Pull the hostname, IP, and last-seen timestamp from 500 lines of pasted log output as CSV." Primary: `openrouter/~deepseek/deepseek-flash-latest` (`#none`). Fallbacks: `openrouter/z-ai/glm-5.3-flash`, `openrouter/openai/gpt-5.4-nano`.
- **Document analysis (PDF)**: "Summarize a 300-page PDF and extract every table into Markdown." Primary: `openrouter/~openai/gpt-luna-latest` ($0.10/$0.50, PDF input). Fallbacks: `openrouter/openai/gpt-6.1-terra` ($1/$5), `openrouter/google/gemini-4-carbon` ($4/$20, large context but 64K output cap).
- **Long-running agent task**: "Analyze a large codebase, diagnose a cross-service deadlock, and implement a verified fix." Primary: `openrouter/z-ai/glm-5.3` ($0.45/$2, 1M context). Fallbacks: `openrouter/deepseek/deepseek-v4-pro` ($0.89/$1.51), `openrouter/~openai/gpt-terra-latest` ($1/$5), then `openrouter/~anthropic/claude-opus-latest` ($4/$20).
- **Cross-family review**: "Review this migration for correctness." Primary: `openrouter/qwen/qwen3-coder-next` (when `build` used Z.ai's `~z-ai/glm-flash-latest`). Fallbacks: `openrouter/~openai/gpt-sol-latest`, `openrouter/~anthropic/claude-opus-latest` — always pick a family different from the builder.

## Availability & billing

- Billing is **pay-as-you-go per token in USD** from prepaid credits. OpenRouter passes the
  provider price through without markup on inference.
- Buying credits costs a **5.5% fee ($0.80 minimum)**; crypto payments cost 5%.
- **BYOK** (bringing your own provider key) has a free allowance measured by list-price inference
  cost, not request count: pay-as-you-go includes $25,000 per month with no BYOK fee. Usage above the
  allowance is charged a 5% fee.
- Unused credits may be expired after one year, and refunds are only available within 24 hours of
  the purchase.
- **Free models** are limited to 50 requests/day, or 1000/day once at least $10 of credits have been
  bought.
- **Provider routing**: OpenRouter picks the upstream endpoint per request and falls back to another
  provider automatically on error (this is upstream endpoint failover, not model-to-model failover
  in OpenCode config). Routing variants change the sort: `:nitro` (throughput), `:floor` (price),
  `:exacto` (tool-call reliability); `:online` is deprecated in favour of the
  `openrouter:web_search` server tool. `:free` and `:batch` are catalogue variants with their own
  pricing. `:tee` variants route only to Trusted Execution Environment endpoints at higher prices.
- **Data policy tiers**: ZDR (no routine storage of prompts or completions), Safety Retention
  (retained for abuse prevention only, never for training) and Retention and Training. Providers
  that log or train are not routed to unless the training toggle is enabled in the privacy
  settings; a request that matches no allowed provider fails instead of leaking to a weaker tier.
- **EU data residency**: requests to `eu.openrouter.ai` are decrypted in the EU and routed only to
  shared European endpoints. Account and billing data may still live in the US.
- **Prompt caching**: most providers expose a cache-read price, and many Anthropic/GPT models also
  charge cache-write fees (check `input_cache_write` in the OpenRouter API). Caching pays off quickly
  on long agent loops.

### Per-token pricing (per 1M tokens)

- Prices are per model and change as upstream providers reprice; the OpenRouter models API is the
  source of truth (`https://openrouter.ai/api/v1/models`).
- The models table lists base-tier input, output and cache-read prices. Cache-write prices, where
  charged, are available in `pricing.input_cache_write`; prompt-length and time-of-day tiers (where
  offered) are in `pricing.overrides`.
- Router models (`openrouter/openrouter/auto`, `openrouter/openrouter/fusion`,
  `openrouter/openrouter/pareto-code`) report no fixed price (`-1` in the OpenRouter API, `0`
  placeholder in `/api/model`); you pay whatever the routed model costs.
  `openrouter/openrouter/free` is the exception and costs $0.
- Free models cost $0 for every token class but are rate limited and unsuitable for production
  traffic.
- models.dev (and therefore OpenCode's `/api/model`) mirrors catalogue metadata and is convenient
  for capability flags and client-side limits, but it can lag behind the OpenRouter API on price
  — check the OpenRouter API before quoting a rate.

## Updater prompt

```text
Run `opencode api get /api/model` and filter its `data` array for enabled chat models
with `providerID == "openrouter"` and `.enabled == true` and `.type` in ("chat", null).
Build exact references as `providerID + "/" + id`.
The list contains both concrete models and rolling `~…-latest` aliases.

Fetch the latest OpenRouter model data at these URLs (source of truth for pricing/lifecycle):
- https://openrouter.ai/api/v1/models
- https://openrouter.ai/models
- https://openrouter.ai/docs/faq
- https://openrouter.ai/docs/features/zdr

Use OpenCode's `/api/model` for client-side limits (`limit.context`, `limit.output`),
modalities (`capabilities.input`) and `capabilities.tools`. Treat models.dev
(`https://models.dev/api.json` -> `.openrouter.models`) only as a secondary cross-check:
prices must come from the OpenRouter models API (routers report `-1` there and `0` placeholder
cost in `/api/model`), and context/output columns must reflect OpenCode's `/api/model` limits.

Parse the data for:
- per-token pricing (input / cached read / cached write / output per 1M tokens)
- model categories, strengths, and capabilities (including reasoning variants in OpenCode)
- context window sizes and max output
- free variants (`:free`), routing variants (`:nitro`, `:floor`, `:exacto`, `:tee`) and `:batch`
- provider routing and failover behaviour
- data policy tiers (ZDR, Safety Retention, Retention and Training)

Update README_openrouter_models.md using ONLY models that appear in the filtered V2 model API output.
Keep the top-level structure (Overview, Setup, Agent quick model map, Models table, OpenRouter-native
routers, Rolling `~latest` aliases, Free models, Quick recommendations, Examples, Availability &
billing, Updater prompt).
Preserve the curated-subset approach for the models table: the catalogue is far too large to list
in full, so keep the strongest models per category and record the total entry count (and concrete /
router / alias breakdown) in the Overview. Update the "Last synced" date and the "Changes since"
bullets each run. Re-verify every table price and limit each run rather than only fixing removed
IDs, keep all 26 (or current live count) `~…-latest` aliases in the alias table, list every live
`:free` model exactly once in the Free table, and never list an ID that is absent from the live
V2 model API. Only use `tools: true` models for agent slots and tool-using recommendations.

Selection policy — cheap first, expensive fallback:
- Keep `Agent quick model map` YAML block, its prose bullets, the agent-slot table, Quick
  recommendations by task and Examples in sync with each other and with `models.openrouter.json`.
- Each category `primary` (and each agent slot's configured model) is a GOOD CHEAP model for that
  intent. Each category `fallback` list holds MORE EXPENSIVE models (or same-price different-vendor
  alternatives), ordered from cheaper step-ups to flagship frontier models. The `free` category
  keeps $0 `:free` fallbacks and documents the cheapest paid escape hatch in prose.
- Remember OpenCode config has no automatic model-fallback field: never put `fallback` keys or
  model arrays into `models.openrouter.json` (and `__deploy.sh` requires string model values).

After updating the README, reconcile models.openrouter.json from the available model list:
- Use the exact provider IDs from the filtered V2 model API (`openrouter/<id>`, including `~` aliases).
- Preserve native V2 structure: `$schema`, `model`, and `agents` entries for `title`,
  `plan`, `build`, `explore`, `implementer`, `code-reviewer`, `spec-reviewer`.
- Optimal cheap-first flow: use a DIFFERENT vendor family for `code-reviewer` than `build`/`implementer`
  to avoid shared blind spots. Target mapping (adjust to live cheap picks when prices shift):
  - `model` -> `openrouter/openrouter/free` (free default chat) unless user asks to change it
  - `title`, `explore`, `plan`, `spec-reviewer` -> cheap fast/reasoning lane (e.g. `openrouter/~deepseek/deepseek-flash-latest`)
  - `build`, `implementer` -> cheap agentic coding lane from a fixed family (e.g. `openrouter/~z-ai/glm-flash-latest`)
  - `code-reviewer` -> cheap coding model from a DIFFERENT family than `build`/`implementer` (e.g. `openrouter/qwen/qwen3-coder-next` for Z.ai builders)
- Compare alias pricing against the concrete model it currently tracks: skip an alias when it costs
  much more than the pinned concrete model for the same job, and skip `:tee` variants unless asked.
- Ensure every model in `models.openrouter.json` is also present in `MODEL_IDS["openrouter"]` in
  `tests/test_deploy.py` so deploy validation tests pass.

Fix markdownlint issues in README_openrouter_models.md
```

---

References:

- Model catalogue: [OpenRouter models](https://openrouter.ai/models)
- Models API: [OpenRouter models endpoint](https://openrouter.ai/api/v1/models)
- Billing and fees: [OpenRouter FAQ](https://openrouter.ai/docs/faq)
- Data policy tiers: [OpenRouter zero data retention](https://openrouter.ai/docs/features/zdr)
- Provider routing: [OpenRouter provider routing](https://openrouter.ai/docs/guides/routing/provider-selection)
- Model metadata: [models.dev dataset](https://models.dev/api.json)
- OpenCode gateway setup: [OpenCode providers documentation](https://opencode.ai/docs/providers/)
- OpenCode Models config: [OpenCode Models documentation](https://opencode.ai/docs/models/)
