<!-- markdownlint-disable MD013 -->

# OpenRouter Models Overview

This document tracks which OpenRouter models are available to this workspace (via
`opencode api get /api/model`) along with their strengths, pricing, and recommended task
mappings.

Last synced: 2026-11-15 (opencode v2.2.7)

## Overview

- Provider id: `openrouter`. The catalogue for this workspace holds **355 entries**: 336 concrete
  models plus 19 rolling `~…-latest` aliases.
- OpenRouter is a **gateway**, not a model vendor. One OpenAI-compatible API fronts many upstream
  providers, and OpenRouter picks the upstream endpoint per request (with automatic failover).
- The models table below is a **curated subset** (frontier, reasoning, coding, multimodal, fast,
  research). For the rest of the catalogue use `opencode api get /api/model`, the models
  API (`https://openrouter.ai/api/v1/models`), or models.dev (`.openrouter.models`).
- **Pricing is pass-through**: OpenRouter adds no markup on inference, but charges a **5.5% fee
  ($0.80 minimum)** when credits are bought (5% for crypto payments).
- **Free models** exist as `:free` catalogue variants and through the `openrouter/free` router. They
  are rate limited to 50 requests/day, rising to 1000/day once at least $10 of credits have been
  purchased.
- Five **OpenRouter-native routers** (`openrouter/auto`, `openrouter/free`, `openrouter/fusion`,
  `openrouter/pareto-code`, `openrouter/bodybuilder`) sit on top of the model catalogue.
- Changes since the initial OpenRouter sync (2026-11-15):
  - Converted this document from the OpenCode Zen catalogue to OpenRouter; the Zen model list,
    the SystemOne endpoint and the Zen billing rules are gone.
  - Added the current flagships of Anthropic (Fable 5.2, Opus 5.5, Sonnet 5.5, Haiku 5.5), OpenAI
    (GPT-6.1 Sol / Terra, GPT-6 Luna, GPT-6 Astra), Google (Gemini 4 Carbon, Gemini 3.8 Flash), xAI
    (Grok 4.7, Grok 4.20), Moonshot (Kimi K3, Kimi K2.7 Code), DeepSeek (V4 Pro, V4.1 Flash), Zhipu
    (GLM-5.3, GLM-5.3-Flash, GLM 5.3 FlashX), Qwen (3.8 Max Prime, Qwen3 Coder Next), Mistral
    (Devstral 2), NVIDIA (Nemotron 3.5), MiniMax (M3, M3.1-Flash), Tencent (Hy4), Reflection
    (Beam 1.0), Thinking Machines (Inkling 2 Small), Cohere (Command A+), ByteDance (Seed 2.0 Mini),
    Perplexity (Sonar Deep Research) and Sakana (Fugu Ultra).
  - Replaced the Zen free-model lane with OpenRouter's `:free` variants and the `openrouter/free`
    router.
  - Added the 19 `~…-latest` aliases and the five OpenRouter-native routers.
  - Prices in the tables come from the OpenRouter models API, which is the billing source of truth;
    models.dev occasionally carries stale numbers for the same model.

## Setup

- Connect OpenRouter with `/connect` (choose **OpenRouter**) or hand the server an API key:
  `OPENROUTER_API_KEY`.
- Model ids are the full OpenRouter slug after the provider prefix:
  `openrouter/anthropic/claude-sonnet-5.5`. The provider segment ends at the first `/`; the model
  segment may contain further `/`.
- Reasoning effort is a **variant**: `openrouter/anthropic/claude-opus-5.5#high`.
- When overriding the endpoint (`providers.openrouter.settings.baseURL`), keep the native
  OpenRouter package so OpenRouter request and reasoning behaviour is preserved.

## Agent quick model map

Deployment uses `models.openrouter.json`: Sonnet 5.5 for the default/build agent,
Opus 5.5 for planning/implementation/spec review, GPT-6 Luna for exploration/title,
and GPT-6.1 Sol for independent code review. These exact catalog IDs were checked
on 2026-11-15 using OpenCode v2.2.7. This profile includes paid models; it is not
the free-only `opencode` profile. Fallbacks below are recommendations, not automatic
failover settings.

Machine-readable selection map for the `/model` command: the first pick is the `primary`, the rest
are `fallback` options.

```yaml
profile: openrouter
categories:
  general:    { primary: "openrouter/anthropic/claude-sonnet-5.5", fallback: ["openrouter/openai/gpt-6.1-terra", "openrouter/z-ai/glm-5.3"] }
  fast:       { primary: "openrouter/openai/gpt-6-luna",         fallback: ["openrouter/anthropic/claude-haiku-5.5", "openrouter/z-ai/glm-5.3-flash"] }
  reasoning:  { primary: "openrouter/anthropic/claude-opus-5.5",  fallback: ["openrouter/openai/gpt-6.1-sol", "openrouter/deepseek/deepseek-v4-pro"] }
  multimodal: { primary: "openrouter/google/gemini-4-carbon",     fallback: ["openrouter/moonshotai/kimi-k3", "openrouter/z-ai/glm-5.3-flashx"] }
  agentic:    { primary: "openrouter/anthropic/claude-opus-5.5",  fallback: ["openrouter/openai/gpt-6-astra", "openrouter/qwen/qwen3-coder-next"] }
  free:       { primary: "openrouter/openrouter/free",            fallback: ["openrouter/nvidia/nemotron-3.5-lightning:free", "openrouter/recursive/flint-v1.0:free"] }
```

Capability-first primary picks, with a lower-cost fallback:

- **General-purpose coding and writing**: `openrouter/anthropic/claude-sonnet-5.5` (primary),
  `openrouter/openai/gpt-6.1-terra` (fallback), `openrouter/z-ai/glm-5.3` (cheap 1M-context fallback).
- **Fast/repetitive tasks**: `openrouter/openai/gpt-6-luna` (primary, $0.10/$0.50),
  `openrouter/anthropic/claude-haiku-5.5` (fallback), `openrouter/z-ai/glm-5.3-flash` (cheapest
  1M-context lane).
- **Deep reasoning/debugging**: `openrouter/anthropic/claude-opus-5.5` (primary),
  `openrouter/openai/gpt-6.1-sol` (fallback), `openrouter/deepseek/deepseek-v4-pro` (cheap 1M
  fallback).
- **Multimodal/visual tasks**: `openrouter/google/gemini-4-carbon` (primary, image/video/audio/pdf),
  `openrouter/moonshotai/kimi-k3` (fallback), `openrouter/z-ai/glm-5.3-flashx` (cheap video-capable
  fallback).
- **Agentic multi-step workflows**: `openrouter/anthropic/claude-opus-5.5` (primary),
  `openrouter/openai/gpt-6-astra` (long-horizon fallback), `openrouter/qwen/qwen3-coder-next`
  (cheap repo-edit fallback).
- **Free lane**: `openrouter/openrouter/free` (primary), `openrouter/nvidia/nemotron-3.5-lightning:free`
  and `openrouter/recursive/flint-v1.0:free` (fallbacks).
- **Cross-family review**: OpenRouter carries every vendor, so the reviewer can use a different
  family from the builder (`anthropic/*` builds, `openai/*` or `deepseek/*` reviews) instead of
  relying on a different tier of the same model.

## Models table

<!-- markdownlint-disable MD060 -->

| Model                   | opencode ID                                | Context | Max output | Input | Output | Cache read | Modalities           | Strengths                                                                        |
| ----------------------- | ------------------------------------------ | ------: | ---------: | ----: | -----: | ---------: | -------------------- | -------------------------------------------------------------------------------- |
| Claude Fable 5.2        | `openrouter/anthropic/claude-fable-5.2`    |     1M  |      128K  |  $8   |  $40   |    $0.20   | text+image+pdf       | Frontier: highest-capability Claude; creative writing, analysis, controlled agents. |
| Claude Opus 5.5         | `openrouter/anthropic/claude-opus-5.5`     |     1M  |      128K  |  $4   |  $20   |    $0.20   | text+image+pdf       | Frontier reasoning: flagship Claude for deep reasoning and long-horizon agents.    |
| GPT-6 Astra             | `openrouter/openai/gpt-6-astra`            |  1.05M  |      128K  |  $10  |  $50   |    $1.00   | text+image+pdf       | Frontier: long-horizon autonomous coding, planning, batched diagnosis.            |
| GPT-6.1 Sol             | `openrouter/openai/gpt-6.1-sol`            |  1.05M  |      128K  |  $2   |  $10   |    $0.10   | text+image+pdf       | Frontier value: near-Astra complex coding and computer use at a fifth of the price. |
| Gemini 4 Carbon         | `openrouter/google/gemini-4-carbon`        |     1M  |      944K  |  $2   |  $10   |    $0.10   | text+image+video+pdf | Frontier multimodal: text, image, video, audio and document tasks.                |
| Grok 4.20               | `openrouter/x-ai/grok-4.20`                |     2M  |      1.8M  |$1.25  | $2.50  |    $0.20   | text+image+pdf       | Deep reasoning on a 2M window; the cheapest reasoning per token up top.           |
| Grok 4.7                | `openrouter/x-ai/grok-4.7`                 |   500K  |      450K  |  $2   |   $6   |    $0.50   | text+image+pdf       | Deep reasoning: agentic tool use and live assistance from a non-Anthropic family.  |
| Beam 1.0 501B A23B      | `openrouter/reflection/beam-1.0-501b-a23b`  |     1M  |      944K  | $0.30 |  $1.00 |    $0.04   | text                 | Deep reasoning: sparse MoE (23B active) for deliberate multi-step analysis.        |
| DeepSeek V4 Pro         | `openrouter/deepseek/deepseek-v4-pro`      |     1M  |      393K  | $0.90 |  $1.50 |    $0.25   | text                 | Coding & agentic: open MoE flagship, million-token context for long agent runs.   |
| Kimi K3                 | `openrouter/moonshotai/kimi-k3`             |     1M  |      944K  |$0.192 |   $16  |    $0.182  | text+image+video     | Multimodal agentic: visual understanding, coding and planning on a 1M window.     |
| Claude Sonnet 5.5       | `openrouter/anthropic/claude-sonnet-5.5`   |     1M  |      128K  |  $2   |  $10   |    $0.10   | text+image+pdf       | Coding & agentic: best speed/intelligence balance; the default build model.      |
| GPT-6.1 Terra           | `openrouter/openai/gpt-6.1-terra`          |  1.05M  |      128K  |  $1   |   $5   |    $0.05   | text+image+pdf       | Coding & agentic: fast visual reasoning and precise computer use.                 |
| GLM-5.3                 | `openrouter/z-ai/glm-5.3`                  |     1M  |      944K  |$0.084 |  $3.60 |    $0.079  | text                 | Coding & agentic: flagship GLM, hybrid reasoning at 1M context.                   |
| Qwen 3.8 Max Prime      | `openrouter/qwen/qwen3.8-max-prime`        |     1M  |      131K  |  $4   |  $12   |    $0.50   | text+image+video     | Coding & agentic: Qwen flagship for visual reasoning and agent tasks.             |
| Qwen3 Coder Next        | `openrouter/qwen/qwen3-coder-next`         |   262K  |      236K  | $0.12 |  $0.80 |    $0.07   | text                 | Coding & agentic: repository edits and code reasoning, cheap per token.            |
| Devstral 2              | `openrouter/mistralai/devstral-2512`        |   262K  |      210K  | $0.40 |   $2   |    $0.04   | text+pdf             | Coding & agentic: Mistral repository-task model, reads PDFs.                      |
| Kimi K2.7 Code          | `openrouter/moonshotai/kimi-k2.7-code`      |   262K  |      236K  | $0.60 |  $3.50 |    $0.16   | text+image           | Coding & agentic: long-horizon repo work with less overthinking.                   |
| Hy4                     | `openrouter/tencent/hy4`                   |     1M  |       66K  |$0.417 |$1.2505 |   $0.021   | text+image           | Coding & agentic: Tencent hybrid reasoning with very cheap cache reads.           |
| MiniMax-M3              | `openrouter/minimax/minimax-m3`             |     1M  |      512K  | $0.30 |  $1.20 |    $0.06   | text+image+video     | Coding & agentic: long-context coding, perception and agent planning.             |
| Command A+              | `openrouter/cohere/command-a-plus`          |   192K  |       64K  | $0.30 |  $1.50 |    $0.15   | text+image           | Agentic: multilingual enterprise tool use with structured output.                 |
| GLM 5.3 FlashX          | `openrouter/z-ai/glm-5.3-flashx`           |     1M  |      131K  | $0.37 |  $1.25 |    $0.075  | text+image+video     | Multimodal: GLM vision line for screenshots, documents and video.                 |
| Nemotron 3.5 Super VL   | `openrouter/nvidia/nemotron-3.5-super-vl`   |     1M  |      944K  | $0.15 |  $0.47 |    $0.02   | text+image+video     | Multimodal: NVIDIA vision-language reasoning, cheap and large-context.             |
| Seed 2.0 Mini           | `openrouter/bytedance-seed/seed-2.0-mini`   |   262K  |      131K  | $0.10 |  $0.40 |       -    | text+image+video     | Multimodal: ByteDance seed; fast image and video understanding.                    |
| Particle-1              | `openrouter/particle-ai/particle-1`         |     1M  |      131K  | $0.06 |  $0.50 |    $0.003  | text+image           | Multimodal: reasoning model for visual analysis, planning and tool use.            |
| Inkling 2 Small         | `openrouter/thinkingmachines/inkling-2-small` |   1M  |      944K  | $0.30 |  $1.00 |    $0.03   | text+image           | Multimodal reasoning: visual analysis, planning and tool use.                      |
| GPT-6 Luna              | `openrouter/openai/gpt-6-luna`             |  1.05M  |      128K  | $0.10 |  $0.50 |    $0.01   | text+image+pdf       | Fast: cheapest frontier-tier lane, still with a 1M window.                          |
| Claude Haiku 5.5        | `openrouter/anthropic/claude-haiku-5.5`     |     1M  |      128K  | $0.10 |  $0.50 |    $0.01   | text+image+pdf       | Fast: Claude-tier answers at Haiku price; classification and light agents.        |
| GPT-5.4 mini            | `openrouter/openai/gpt-5.4-mini`           |   400K  |      128K  | $0.75 |  $4.50 |    $0.075  | text+image+pdf       | Fast: coding subagents, quick tool use, high-volume work.                          |
| GPT-5.4 nano            | `openrouter/openai/gpt-5.4-nano`           |   400K  |      128K  | $0.20 |  $1.25 |    $0.02   | text+image+pdf       | Fast: routing, extraction and bulk automation.                                     |
| Gemini 3.8 Flash        | `openrouter/google/gemini-3.8-flash`        |     1M  |       66K  |$0.825 | $4.125 |   $0.0825  | text+image+video+pdf | Fast: multimodal reasoning, tool use and cost balance.                              |
| GLM-5.3-Flash           | `openrouter/z-ai/glm-5.3-flash`            |     1M  |      131K  |$0.0399|$0.0784|    $0.03   | text+image+video     | Fast: cheapest 1M-context multimodal lane in the catalogue.                        |
| MiniMax-M3.1-Flash      | `openrouter/minimax/minimax-m3.1-flash`     |     1M  |      524K  | $0.15 |  $0.60 |    $0.015  | text+image+video     | Fast: long-context coding and agent tasks.                                         |
| Nemotron 3.5 Lightning  | `openrouter/nvidia/nemotron-3.5-lightning`  |   262K  |      236K  | $0.07 |  $0.20 |    $0.04   | text                 | Fast: NVIDIA MoE for efficient reasoning and specialised agents.                   |
| Ling 3.1 Flash          | `openrouter/inclusionai/ling-3.1-flash`     |     1M  |      262K  | $0.045 |$0.135 |    $0.009  | text                 | Fast: low-latency extraction and routine automation.                               |
| MiMo-V2.6-Flash         | `openrouter/xiaomi/mimo-v2.6-flash`         |  1.05M  |      131K  | $0.14 |  $0.28 |    $0.0028 | text+image+video     | Fast: multimodal assistant and agent loops with cheap cache reads.                 |
| DeepSeek V4.1 Flash     | `openrouter/deepseek/deepseek-v4.1-flash`  |     1M  |      944K  |$0.0507|$0.2028|   $0.001   | text+image           | Fast: cheap 1M-context reasoning and coding help.                                  |
| Fugu Ultra              | `openrouter/sakana/fugu-ultra`              |     1M  |      128K  |  $5   |  $30   |    $0.50   | text+image           | Research: quality-first multi-agent model for hard analysis.                       |
| Sonar Deep Research     | `openrouter/perplexity/sonar-deep-research` |   128K  |      115K  |  $2   |   $8   |       -    | text                 | Research: web-grounded multi-step research with citations (no tool calls).          |

<!-- markdownlint-enable MD060 -->

Prices are USD per 1M tokens and come from the OpenRouter models API. `Cache read` is the prompt
cache-read price; Anthropic and GPT-6 models also charge **1.25x the input price for a cache
write**, which the table leaves out for width. The Perplexity, Cohere and ByteDance entries show
`-` where the provider exposes no cache-read price. Research models such as the Sonar family
answer with citations but do not implement tool calls, so they cannot drive an agent loop.

## OpenRouter-native routers

These are OpenRouter products rather than upstream models; their price depends on the model the
router picks, so the API reports `-1` instead of a fixed rate.

<!-- markdownlint-disable MD060 -->

| Router               | opencode ID                       | Context | Purpose                                                                                       |
| -------------------- | --------------------------------- | ------: | --------------------------------------------------------------------------------------------- |
| Auto Router          | `openrouter/openrouter/auto`      |     2M  | Picks a cost-optimal model per request and tunes reasoning effort to the task.                 |
| Free Models Router   | `openrouter/openrouter/free`      |   200K  | Routes to a free model; the simplest way to get free inference (rate limited).                 |
| Fusion               | `openrouter/openrouter/fusion`    |     1M  | Small multi-model deliberation with web search and web fetch enabled.                          |
| Pareto Code Router   | `openrouter/openrouter/pareto-code` |    2M  | Coding shortlist ranked by coding benchmarks; tunable per request.                            |
| Body Builder (beta)  | `openrouter/openrouter/bodybuilder` | 128K  | Turns a natural-language request into an OpenRouter API request object.                        |

<!-- markdownlint-enable MD060 -->

## Rolling `~latest` aliases

An alias always redirects to the newest release of its family, so it survives a model refresh
without a config change. The alias carries its own price, which can differ from the concrete model
it currently points at.

<!-- markdownlint-disable MD060 -->

| Alias                            | opencode ID                                        | Context | Input  | Output | Family           |
| -------------------------------- | -------------------------------------------------- | ------: | -----: | -----: | ---------------- |
| `~anthropic/claude-fable-latest` | `openrouter/~anthropic/claude-fable-latest`         |     1M  |   $8   |  $40   | Claude Fable     |
| `~anthropic/claude-opus-latest`  | `openrouter/~anthropic/claude-opus-latest`          |     1M  |   $4   |  $20   | Claude Opus      |
| `~anthropic/claude-sonnet-latest`| `openrouter/~anthropic/claude-sonnet-latest`        |     1M  |   $2   |  $10   | Claude Sonnet    |
| `~anthropic/claude-haiku-latest` | `openrouter/~anthropic/claude-haiku-latest`         |     1M  | $0.10  | $0.50  | Claude Haiku     |
| `~openai/gpt-astra-latest`       | `openrouter/~openai/gpt-astra-latest`               |  1.05M  |  $10   |  $50   | GPT Astra        |
| `~openai/gpt-sol-latest`         | `openrouter/~openai/gpt-sol-latest`                 |  1.05M  |   $2   |  $10   | GPT Sol          |
| `~openai/gpt-terra-latest`       | `openrouter/~openai/gpt-terra-latest`               |  1.05M  |   $1   |   $5   | GPT Terra        |
| `~openai/gpt-luna-latest`        | `openrouter/~openai/gpt-luna-latest`                |  1.05M  | $0.10  | $0.50  | GPT Luna         |
| `~openai/gpt-mini-latest`        | `openrouter/~openai/gpt-mini-latest`                |   400K  | $0.75  | $4.50  | GPT mini         |
| `~google/gemini-pro-latest`      | `openrouter/~google/gemini-pro-latest`              |     1M  |   $2   |  $10   | Gemini Pro       |
| `~google/gemini-flash-latest`    | `openrouter/~google/gemini-flash-latest`            |     1M  | $1.50  | $7.50  | Gemini Flash     |
| `~deepseek/deepseek-pro-latest`  | `openrouter/~deepseek/deepseek-pro-latest`          |     1M  |$0.0999 |   $8   | DeepSeek Pro     |
| `~deepseek/deepseek-flash-latest`| `openrouter/~deepseek/deepseek-flash-latest`        |     1M  | $0.038 | $0.50  | DeepSeek Flash   |
| `~deepseek/deepseek-v4-flash-latest` | `openrouter/~deepseek/deepseek-v4-flash-latest`  |     1M  |$0.0434 | $0.30  | DeepSeek V4 Flash|
| `~z-ai/glm-latest`               | `openrouter/~z-ai/glm-latest`                       |     1M  |$0.0699 | $1.40  | GLM              |
| `~z-ai/glm-flash-latest`         | `openrouter/~z-ai/glm-flash-latest`                 |     1M  |$0.0399 |$0.0784 | GLM Flash        |
| `~moonshotai/kimi-latest`        | `openrouter/~moonshotai/kimi-latest`                |     1M  |$0.1824 | $11.01 | Kimi             |
| `~x-ai/grok-latest`              | `openrouter/~x-ai/grok-latest`                      |   500K  |   $2   |   $6   | Grok             |
| `~unbiased/pareto-latest`        | `openrouter/~unbiased/pareto-latest`                |     1M  | $0.80  | $3.20  | Pareto           |

<!-- markdownlint-enable MD060 -->

## Free models

Free variants cost nothing but are rate limited to 50 requests/day in total, rising to 1000/day
once at least $10 of credits have been purchased.

<!-- markdownlint-disable MD060 -->

| Model                        | opencode ID                                            | Context | Max output | Modalities            |
| ---------------------------- | ------------------------------------------------------ | ------: | ---------: | --------------------- |
| Free Models Router          | `openrouter/openrouter/free`                           |   200K  |       8K   | text+image            |
| ERNIE-5.5-Flash-Preview     | `openrouter/baidu/ernie-5.5-flash-preview:free`        |     1M  |     921K   | text                  |
| North Mini Code             | `openrouter/cohere/north-mini-code:free`                |   256K  |      64K   | text                  |
| Gemma 4 26B A4B             | `openrouter/google/gemma-4-26b-a4b-it:free`             |   262K  |      32K   | text+image+video      |
| Gemma 4 31B                 | `openrouter/google/gemma-4-31b-it:free`                |   262K  |      32K   | text+image+video      |
| LFM3-1.7B                   | `openrouter/liquid/lfm-3-1.7b:free`                     |   262K  |       8K   | text                  |
| Nemotron 3 Nano Omni        | `openrouter/nvidia/nemotron-3-nano-omni-30b-a3b-reasoning:free` | 256K | 65K | text+image+video+audio |
| Nemotron 3 Ultra            | `openrouter/nvidia/nemotron-3-ultra-550b-a55b:free`     |     1M  |      65K   | text                  |
| Nemotron 3.5 Lightning      | `openrouter/nvidia/nemotron-3.5-lightning:free`         |     1M  |      65K   | text                  |
| Nemotron 3.5 Super VL       | `openrouter/nvidia/nemotron-3.5-super-vl:free`          |     1M  |     131K   | text+image+video      |
| Particle-1                  | `openrouter/particle-ai/particle-1:free`                |     1M  |     131K   | text+image            |
| Flint                      | `openrouter/recursive/flint-v1.0:free`                  |   262K  |     236K   | text                  |
| Inkling 2 Small             | `openrouter/thinkingmachines/inkling-2-small:free`      |     1M  |     131K   | text+image            |

<!-- markdownlint-enable MD060 -->

## Quick recommendations by task

- **General-purpose coding & writing**: `openrouter/anthropic/claude-sonnet-5.5`, `openrouter/openai/gpt-6.1-terra`, `openrouter/z-ai/glm-5.3`.
- **Fast / repetitive work**: `openrouter/openai/gpt-6-luna`, `openrouter/anthropic/claude-haiku-5.5`, `openrouter/z-ai/glm-5.3-flash`, `openrouter/inclusionai/ling-3.1-flash`.
- **Research & analysis**: `openrouter/deepseek/deepseek-v4-pro`, `openrouter/reflection/beam-1.0-501b-a23b`, `openrouter/sakana/fugu-ultra`.
- **Deep reasoning & debugging**: `openrouter/anthropic/claude-opus-5.5`, `openrouter/openai/gpt-6.1-sol`, `openrouter/x-ai/grok-4.20`, `openrouter/deepseek/deepseek-v4-pro`.
- **Working with visuals & multimodal prompts**: `openrouter/google/gemini-4-carbon`, `openrouter/moonshotai/kimi-k3`, `openrouter/z-ai/glm-5.3-flashx`, `openrouter/nvidia/nemotron-3.5-super-vl`.
- **Agentic workflows**: `openrouter/anthropic/claude-opus-5.5`, `openrouter/openai/gpt-6-astra`, `openrouter/qwen/qwen3-coder-next`, `openrouter/mistralai/devstral-2512`, `openrouter/moonshotai/kimi-k2.7-code`.
- **Web-grounded research with citations**: `openrouter/perplexity/sonar-deep-research`.
- **Budget-friendly / free**: `openrouter/openrouter/free` and the `:free` variants above.

## Examples

- **Coding prompt**: "Write a Python function that normalizes timestamps, document it, and add pytest coverage." Recommended: `openrouter/anthropic/claude-sonnet-5.5`, `openrouter/qwen/qwen3-coder-next`.
- **README or docs**: "Generate a usage section with badges, CLI examples, and troubleshooting notes." Recommended: `openrouter/anthropic/claude-sonnet-5.5`, `openrouter/openai/gpt-6.1-terra`.
- **Zabbix config**: "Create a Zabbix item/trigger for disk occupancy > 85% with macros and recovery actions." Recommended: `openrouter/openai/gpt-6-luna` (fast), `openrouter/mistralai/devstral-2512`.
- **Ansible refactor**: "Refactor roles into a common collection and sync handlers across playbooks." Recommended: `openrouter/qwen/qwen3-coder-next`, `openrouter/deepseek/deepseek-v4-pro`.
- **Visual debugging**: "Analyze this screenshot of the UI and suggest CSS/layout fixes." Recommended: `openrouter/google/gemini-4-carbon`, `openrouter/z-ai/glm-5.3-flashx`, `openrouter/moonshotai/kimi-k3`, `openrouter/nvidia/nemotron-3.5-super-vl`.
- **Bulk extraction**: "Pull the hostname, IP, and last-seen timestamp from 500 lines of pasted log output as CSV." Recommended: `openrouter/z-ai/glm-5.3-flash`, `openrouter/inclusionai/ling-3.1-flash`, `openrouter/openai/gpt-5.4-nano`.
- **Document analysis**: "Summarize a 300-page PDF and extract every table into Markdown." Recommended: `openrouter/google/gemini-4-carbon`, `openrouter/mistralai/devstral-2512` (reads PDFs).
- **Long-running agent task**: "Analyze a large codebase, diagnose a cross-service deadlock, and implement a verified fix." Recommended: `openrouter/anthropic/claude-opus-5.5` (1M, 128K output), `openrouter/openai/gpt-6-astra` (1.05M), `openrouter/x-ai/grok-4.20` (2M).
- **Cross-family review**: "Review this migration for correctness." Recommended: `openrouter/openai/gpt-6.1-sol` when the build used an Anthropic model, or `openrouter/deepseek/deepseek-v4-pro` when it did not.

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
  provider automatically on error. Routing variants change the sort: `:nitro` (throughput),
  `:floor` (price), `:exacto` (tool-call reliability); `:online` is deprecated in favour of the
  `openrouter:web_search` server tool. `:free` and `:batch` are catalogue variants with their own
  pricing.
- **Data policy tiers**: ZDR (no routine storage of prompts or completions), Safety Retention
  (retained for abuse prevention only, never for training) and Retention and Training. Providers
  that log or train are not routed to unless the training toggle is enabled in the privacy
  settings; a request that matches no allowed provider fails instead of leaking to a weaker tier.
- **EU data residency**: requests to `eu.openrouter.ai` are decrypted in the EU and routed only to
  shared European endpoints. Account and billing data may still live in the US.
- **Prompt caching**: most providers expose a cache-read price, and Anthropic and GPT-6 models also
  charge 1.25x the input price for a cache write. Caching pays off quickly on long agent loops.

### Per-token pricing (per 1M tokens)

- Prices are per model and change as upstream providers reprice; the OpenRouter models API is the
  source of truth (`https://openrouter.ai/api/v1/models`).
- The models table lists input, output and cache-read prices. Anthropic and GPT-6 models add a
  **cache-write** price of 1.25x the input price.
- Router models (`openrouter/auto`, `openrouter/fusion`, `openrouter/pareto-code`) report no fixed
  price; you pay whatever the routed model costs.
- Free models cost $0 for every token class but are rate limited and unavailable for production
  traffic.
- models.dev mirrors the catalogue and is convenient for capability flags, but it can lag behind
  the API on price — check the API before quoting a rate.

## Updater prompt

```text
Run `opencode api get /api/model` and filter its `data` array for enabled chat models
with `providerID == "openrouter"`. Build exact references as `providerID + "/" + id`.
The list contains both concrete models and rolling `~…-latest` aliases.

Fetch the latest OpenRouter model data at these URLs (source of truth for pricing/lifecycle):
- https://openrouter.ai/api/v1/models
- https://openrouter.ai/models
- https://openrouter.ai/docs/faq
- https://openrouter.ai/docs/features/zdr

For per-model capabilities (context/output limits, modalities, reasoning/toolcall flags, cost),
fetch the models.dev dataset and read the `openrouter` provider, e.g.
`https://models.dev/api.json` -> `.openrouter.models["<model-id>"]`. Treat models.dev as secondary
for price: the OpenRouter models API is what the account is billed on.

Parse the data for:
- per-token pricing (input / cached read / cached write / output per 1M tokens)
- model categories, strengths, and capabilities
- context window sizes and max output
- free variants (`:free`), routing variants (`:nitro`, `:floor`, `:exacto`) and the `:batch` variant
- provider routing and failover behaviour
- data policy tiers (ZDR, Safety Retention, Retention and Training)

Update README_openrouter_models.md using ONLY models that appear in the filtered V2 model API output.
Keep the top-level structure (Overview, Setup, Agent quick model map, Models table, OpenRouter-native
routers, Rolling `~latest` aliases, Free models, Quick recommendations, Examples, Availability &
billing, Updater prompt).
Preserve the curated-subset approach for the models table: the catalogue is far too large to list
in full, so keep the strongest models per category and record the total entry count in the
Overview. Update the "Last synced" date and the "Changes since" bullets each run, and keep the
`Agent quick model map` YAML selection block in sync with the prose picks.

After updating the README, regenerate models.openrouter.json from the available model list:
- Use the exact provider IDs from the filtered V2 model API (e.g. `openrouter/anthropic/claude-sonnet-5.5`).
- Preserve native V2 structure: `$schema`, `model`, and `agents` entries for `title`,
  `plan`, `build`, `explore`, `implementer`, `code-reviewer`, `spec-reviewer`.
- Optimal flow: use a DIFFERENT model family for `code-reviewer` than `build`/`implementer` to avoid
  shared blind spots. Mapping:
  - `plan` -> strongest reasoning model (e.g. `openrouter/anthropic/claude-opus-5.5`)
  - `build` -> general coding model (e.g. `openrouter/anthropic/claude-sonnet-5.5`)
  - `implementer` -> agentic model (e.g. `openrouter/anthropic/claude-opus-5.5`)
  - `code-reviewer` -> strong reasoning from a DIFFERENT family (e.g. `openrouter/openai/gpt-6.1-sol`)
  - `spec-reviewer` -> strongest reasoning model
  - `explore` and `title` -> fast/lightweight (e.g. `openrouter/openai/gpt-6-luna`)
  - Keep the free lane in mind for budget-conscious setups
- Only rewrite the file if a model in it has left the available list; otherwise leave it untouched.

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
