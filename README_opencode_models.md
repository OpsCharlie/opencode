<!-- markdownlint-disable MD013 -->

# OpenCode free models

The `opencode` deployment profile uses only free models from the `opencode`
provider. It is separate from the explicit `openrouter` profile. The old `home`
profile is no longer supported.

Last checked: 2026-11-15, OpenCode v2.2.7, using `opencode api get /api/model`.
Availability and prices below are a catalog snapshot, not a future guarantee.

## Overview

`models.opencode.json` is the source of truth for deployed agent assignments:

| Agent | Model ID |
| --- | --- |
| Default / build / implementer | `opencode/big-pickle` |
| Plan / spec-reviewer | `opencode/beam-free` |
| Explore / title | `opencode/flint-40b-free` |
| Code-reviewer | `opencode/deepseek-v4.1-flash-free` |

The current catalog does not contain `opencode/ling-3.0-flash-fin-free` or
`opencode/nemotron-3-ultra-free`; do not use them for deployed agents. The
separate review model helps avoid relying on the builder's conclusions alone.

## Agent quick model map

Machine-readable recommendations for `/model`. Fallbacks are suggestions, not
an automatic failover configuration. Every model ID below was in the checked
catalog with zero advertised input/output/cache prices.

```yaml
profile: opencode
categories:
  general:    { primary: "opencode/big-pickle", fallback: ["opencode/beam-free", "opencode/glm-5.3-flash-free"] }
  fast:       { primary: "opencode/flint-40b-free", fallback: ["opencode/nemotron-3.5-lightning-free", "opencode/deepseek-v4.1-flash-free"] }
  reasoning:  { primary: "opencode/beam-free", fallback: ["opencode/deepseek-v4.1-flash-free"] }
  multimodal: { primary: "opencode/mimo-v2.6-flash-free", fallback: ["opencode/nemotron-3.5-super-vl-free", "opencode/glm-5.3-flash-free"] }
  agentic:    { primary: "opencode/big-pickle", fallback: ["opencode/beam-free", "opencode/deepseek-v4.1-flash-free"] }
```

## Models table

All 12 currently exposed OpenCode models advertise tool support and text output.
Context/output limits are token counts, rounded below; input modalities come
from the V2 catalog. Capability metadata is not a comparative benchmark.

| Model ID (after `opencode/`) | Context | Max output | Input |
| --- | --- | --- | --- |
| `big-pickle` | 200K | 32K | text |
| `beam-free` | 1,049K | 131K | text |
| `deepseek-v4.1-flash-free` | 200K | 32K | text, image |
| `flint-40b-free` | 262K | 66K | text |
| `glm-5.3-flash-free` | 200K | 32K | text, image, video |
| `iceman-free` | 262K | 131K | text |
| `inkling-2-small-free` | 1,049K | 131K | text, image |
| `longcat-2.5-free` | 1,000K | 262K | text, image |
| `minimax-m3.1-flash-free` | 1,000K | 512K | text, image, video |
| `mimo-v2.6-flash-free` | 200K | 32K | text, image, audio, video |
| `nemotron-3.5-lightning-free` | 262K | 262K | text |
| `nemotron-3.5-super-vl-free` | 1,049K | 131K | text, image |

## Quick recommendations

- General coding and implementation: `opencode/big-pickle`.
- Exploration and small tasks: `opencode/flint-40b-free`.
- Planning and spec review: `opencode/beam-free`.
- Independent code review: `opencode/deepseek-v4.1-flash-free`.
- Screenshots and other media: select a model advertising the required modality,
  such as `opencode/mimo-v2.6-flash-free`.

## Examples

- Ansible change: implement with `opencode/big-pickle`, then independently review
  using `opencode/deepseek-v4.1-flash-free` and the repository's lint/test commands.
- Repository exploration: `opencode/flint-40b-free`.
- Multi-step implementation plan: `opencode/beam-free`.
- Screenshot analysis: `opencode/mimo-v2.6-flash-free`.

## Availability & billing

Deployment checks all selected models using the authenticated V2 catalog before
replacing installed files. Every pricing tier must advertise zero input/output
prices and no cache charges for the `opencode` profile. An unavailable or paid model stops deployment;
there is no automatic fallback to paid models or OpenRouter.

Free offers, account access, rate limits, and provider terms can change. Check
current data-use/retention terms before sending confidential infrastructure data;
free pricing does not imply private processing. The server's
`OPENCODE_DISABLE_FREE_MODELS` setting can hide free models.

## Updater prompt

```text
Read models.opencode.json and fetch the current catalog with:
  opencode api get /api/model
The response's data array contains model objects. Filter for providerID ==
"opencode", enabled == true, type == "chat", and zero input/output/cache prices
across every cost tier. Use exact providerID + "/" + id references.

Update the catalog snapshot, date, limits, modalities, and recommendation map in
README_opencode_models.md from verified metadata. Do not infer privacy policies
or model quality from names. Check https://opencode.ai/docs/models for current
behavior and linked provider documentation for pricing/privacy terms.

Keep models.opencode.json native V2: $schema, model, and agents. Use agents.title
for the lightweight title model; do not reintroduce small_model or agent.
Preserve agent roles and independent review. Replace unavailable or newly paid
assignments with available free models only, and explain each replacement.
Keep deployed assignments and the recommendation map consistent. Do not deploy
or commit without a user request.
```

References: [Models](https://opencode.ai/docs/models),
[Providers](https://opencode.ai/docs/providers),
[V2 migration](https://opencode.ai/docs/migrate-v1).
