<!-- markdownlint-disable MD013 -->

# GitHub Copilot Models Overview

This document tracks which GitHub Copilot models are available in the current subscription (via the `opencode` models API for `github-copilot`) along with their strengths, pricing, and recommended task mappings.

Last synced: 2026-12-15

## Overview

- Available models for the `github-copilot` provider:
  - OpenAI: `GPT-5.3 Codex`, `GPT-5.6 Luna`, `GPT-5.6 Sol`, `GPT-6 Luna`, `GPT-6 Sol`, `GPT-6 Astra`, `GPT-6.1 Sol`, `GPT-6.1 Terra`, `GPT-6.2 Sol`, `GPT-6.2 Astra`
  - Anthropic: `Claude Haiku 4.5`, `Claude Haiku 5.5`, `Claude Sonnet 5`, `Claude Sonnet 5.5`, `Claude Opus 5.5`
  - Google: `Gemini 3.8 Flash`, `Gemini 4 Argon`, `Gemini 4 Carbon`, `Gemini 4 Hydrogen`, `Gemini 4 Neon`
  - xAI: `Grok 4.6`, `Grok 4.7`
  - Meta-selector: `Auto` (automatic model routing; excluded from the pricing table below since its effective model/price varies per request)
- Extended capabilities include longer context windows and configurable reasoning levels on supported models.
- The subscription's model list has shifted substantially since the previous sync: `GPT-5 mini`, `GPT-5.4`, `GPT-5.4 mini`, `GPT-5.5`, `GPT-5.6 Terra`, `Claude Opus 4.8`, `Claude Opus 4.8 Fast`, `Claude Opus 5`, `Gemini 3.7 Flash`, and `Grok 4.5` are no longer present in the enabled model list and have been removed from this document.
- GitHub's supported-models documentation lists additional GA models (`GPT-5.4 nano`, `GPT-6.3 Astra`, `Claude Fable 5`/`5.1`/`5.2`, `Claude Sonnet 4`/`4.6`, `MAI-Code-1.1-Flash`, `MAI Code 2`, `MAI Code 2 Flash`, `Kimi K3`) that are not yet present in the current subscription's model list and are therefore excluded from this document.
- No currently available model is marked for retirement in GitHub's supported-model documentation.
- Billing is usage-based: interactions consume tokens that convert to GitHub AI Credits (1 credit = $0.01 USD).

## Agent quick model map

Machine-readable selection map for the `/model` command: the first pick is the `primary`, the rest
are `fallback` options.

```yaml
profile: copilot
categories:
  general:     { primary: "Claude Sonnet 5",   fallback: ["Claude Sonnet 5.5", "GPT-6.1 Terra"] }
  fast:        { primary: "GPT-6 Luna",        fallback: ["GPT-5.6 Luna", "Claude Haiku 5.5"] }
  reasoning:   { primary: "Claude Opus 5.5",   fallback: ["GPT-6.2 Astra", "GPT-6.2 Sol"] }
  multimodal:  { primary: "GPT-5.6 Luna" }
  agentic:     { primary: "Claude Sonnet 5",   fallback: ["GPT-6 Astra", "GPT-5.3 Codex"] }
  alternative: { primary: "Grok 4.7",          fallback: ["Grok 4.6"] }
```

Capability-first primary picks, with a lower-cost fallback:

- **General-purpose coding and writing**: `Claude Sonnet 5` (primary), `Claude Sonnet 5.5` (efficient-steps fallback), `GPT-6.1 Terra` (fast/low-cost fallback).
- **Fast/repetitive tasks**: `GPT-6 Luna` (primary, cheapest lightweight model), `GPT-5.6 Luna` / `Claude Haiku 5.5` (fallbacks).
- **Deep reasoning/debugging**: `Claude Opus 5.5` (primary), `GPT-6.2 Astra` (long-horizon fallback), `GPT-6.2 Sol` (fallback).
- **Multimodal/visual tasks**: `GPT-5.6 Luna` (cheapest model with image input).
- **Agentic multi-step workflows**: `Claude Sonnet 5` (primary), `GPT-6 Astra` (long-horizon fallback), `GPT-5.3 Codex` (fallback).
- **General-purpose agent alternative (xAI)**: `Grok 4.7` (primary), `Grok 4.6` (fallback).

## Models table

<!-- markdownlint-disable MD060 -->

| Model                                 | Input  | Cached input | Cache write | Output | Category                     | Strengths                                                             | Status / Notes              | Provider  |
| ------------------------------------- | ------ | ------------ | ----------- | ------ | ---------------------------- | --------------------------------------------------------------------- | --------------------------- | --------- |
| GPT-5.3 Codex                         | $1.75  | $0.175       | —           | $14.00 | Agentic software development | High-quality codegen for refactors, tests, multi-file diffs.           | GA                          | OpenAI    |
| GPT-5.6 Luna                          | $0.20  | $0.02        | $0.25       | $1.20  | Fast & lightweight           | Low-cost, low-latency lightweight coding answers; supports images.     | GA                          | OpenAI    |
| GPT-5.6 Luna (long context > 200K)    | $0.40  | $0.04        | $0.50       | $1.80  | Fast & lightweight           | Low-cost, low-latency lightweight coding answers; supports images.     | GA                          | OpenAI    |
| GPT-5.6 Sol                           | $4.00  | $0.40        | $5.00       | $20.00 | Deep reasoning & debugging   | Complex reasoning over large codebases and long-running agentic work.  | GA                          | OpenAI    |
| GPT-5.6 Sol (long context > 272K)     | $8.00  | $0.80        | $10.00      | $30.00 | Deep reasoning & debugging   | Complex reasoning over large codebases and long-running agentic work.  | GA                          | OpenAI    |
| GPT-6 Luna                            | $0.10  | $0.01        | $0.125      | $0.50  | Fast & lightweight           | Cheapest lightweight model; quick, cost-efficient responses.           | GA                          | OpenAI    |
| GPT-6 Luna (long context > 272K)      | $0.20  | $0.02        | $0.25       | $0.75  | Fast & lightweight           | Cheapest lightweight model; quick, cost-efficient responses.           | GA                          | OpenAI    |
| GPT-6 Sol                             | $2.00  | $0.20        | $2.50       | $10.00 | Coding & agentic             | All-round development tasks needing careful, multistep validation.     | GA                          | OpenAI    |
| GPT-6 Sol (long context > 272K)       | $4.00  | $0.40        | $5.00       | $15.00 | Coding & agentic             | All-round development tasks needing careful, multistep validation.     | GA                          | OpenAI    |
| GPT-6 Astra                           | $10.00 | $1.00        | $12.50      | $50.00 | Coding & agentic             | Long-horizon autonomous coding; planning, batched diagnosis.            | GA                          | OpenAI    |
| GPT-6 Astra (long context > 272K)     | $20.00 | $2.00        | $25.00      | $75.00 | Coding & agentic             | Long-horizon autonomous coding; planning, batched diagnosis.            | GA                          | OpenAI    |
| GPT-6.1 Sol                           | $2.00  | $0.10        | $2.50       | $10.00 | Coding & agentic             | Successor to GPT-6 Sol with lower cached-input cost.                    | GA                          | OpenAI    |
| GPT-6.1 Sol (long context > 272K)     | $4.00  | $0.20        | $5.00       | $15.00 | Coding & agentic             | Successor to GPT-6 Sol with lower cached-input cost.                    | GA                          | OpenAI    |
| GPT-6.1 Terra                         | $1.00  | $0.05        | $1.25       | $5.00  | General-purpose              | Balanced everyday interactive and agentic coding at mid-tier cost.      | GA                          | OpenAI    |
| GPT-6.1 Terra (long context > 272K)   | $2.00  | $0.10        | $2.50       | $7.50  | General-purpose              | Balanced everyday interactive and agentic coding at mid-tier cost.      | GA                          | OpenAI    |
| GPT-6.2 Sol                           | $2.00  | $0.10        | $2.50       | $10.00 | Coding & agentic             | Latest Sol-tier model; careful, multistep validation.                   | GA                          | OpenAI    |
| GPT-6.2 Sol (long context > 272K)     | $4.00  | $0.20        | $5.00       | $15.00 | Coding & agentic             | Latest Sol-tier model; careful, multistep validation.                   | GA                          | OpenAI    |
| GPT-6.2 Astra                         | $8.00  | $0.40        | $10.00      | $40.00 | Deep reasoning & debugging   | Latest Astra-tier model for long-horizon autonomous coding.             | GA                          | OpenAI    |
| GPT-6.2 Astra (long context > 272K)   | $16.00 | $0.80        | $20.00      | $60.00 | Deep reasoning & debugging   | Latest Astra-tier model for long-horizon autonomous coding.             | GA                          | OpenAI    |
| Claude Haiku 4.5                      | $1.00  | $0.10        | $1.25       | $5.00  | General-purpose              | Balanced quality/cost for everyday tasks.                               | GA                          | Anthropic |
| Claude Haiku 5.5                      | $0.10  | $0.01        | $0.125      | $0.50  | Fast & lightweight           | Fast responses at good quality for small tasks.                        | GA                          | Anthropic |
| Claude Haiku 5.5 (long context > 100K)| $0.50  | $0.05        | $0.625      | $2.50  | Fast & lightweight           | Fast responses at good quality for small tasks.                        | GA                          | Anthropic |
| Claude Opus 5.5                       | $4.00  | $0.20        | $5.00       | $20.00 | Deep reasoning & debugging   | Anthropic's most powerful available reasoning model.                    | GA                          | Anthropic |
| Claude Sonnet 5                       | $2.00  | $0.20        | $2.50       | $10.00 | Coding & agentic             | Strong coding/agent model; 1M-context.                                  | GA                          | Anthropic |
| Claude Sonnet 5.5                     | $2.00  | $0.10        | $2.50       | $10.00 | Coding & agentic             | Efficient task completion with fewer steps, tokens, and tool calls.     | GA                          | Anthropic |
| Gemini 3.8 Flash                      | $0.75  | $0.075       | —           | $3.75  | Fast & lightweight           | Fast, reliable answers to lightweight coding questions.                | GA; promo through 2026-12-31 | Google    |
| Gemini 4 Argon                        | $4.00  | $0.20        | —           | $20.00 | Deep reasoning & debugging   | Complex reasoning and code analysis.                                    | GA                          | Google    |
| Gemini 4 Carbon                       | $4.00  | $0.20        | —           | $20.00 | Deep reasoning & debugging   | Complex reasoning and code analysis.                                    | GA                          | Google    |
| Gemini 4 Hydrogen                     | $1.50  | $0.075       | —           | $7.50  | General-purpose              | Balanced everyday coding and writing tasks.                             | GA                          | Google    |
| Gemini 4 Neon                         | $3.00  | $0.15        | —           | $15.00 | General-purpose              | Balanced everyday coding and writing tasks.                             | GA                          | Google    |
| Grok 4.6                              | $2.00  | $0.50        | —           | $6.00  | Coding & agentic             | General-purpose coding/agent; complex problem solving.                 | GA                          | xAI       |
| Grok 4.6 (long context > 200K)        | $4.00  | $1.00        | —           | $12.00 | Coding & agentic             | General-purpose coding/agent; complex problem solving.                 | GA                          | xAI       |
| Grok 4.7                              | $2.00  | $0.50        | —           | $6.00  | Coding & agentic             | General-purpose coding/agent; complex problem solving.                 | GA                          | xAI       |
| Grok 4.7 (long context > 200K)        | $4.00  | $1.00        | —           | $12.00 | Coding & agentic             | General-purpose coding/agent; complex problem solving.                 | GA                          | xAI       |

<!-- markdownlint-enable MD060 -->

## Availability & billing

- Billing is **usage-based**: interactions consume input, cached, and output tokens that convert to GitHub AI Credits (**1 AI credit = $0.01 USD**). Included allowances vary by plan; usage beyond the allowance is billed at the per-token rates below.
- Code completions and next edit suggestions are **not** billed in AI credits and remain unlimited on paid plans.

### Per-token pricing (per 1M tokens)

- Prices are per 1M tokens; `—` means the pricing page does not list a cache-write charge for that model. Cached-input prices are separate from cache-write prices.
- Anthropic models incur a cache-write cost in addition to cached input; Google and xAI models do not. The GPT-5.6 and GPT-6 families (Luna/Sol/Astra/Terra) include a cache-write cost, while `GPT-5.3 Codex` does not.
- `Gemini 3.8 Flash` pricing is promotional through 2026-12-31.
- `GPT-6.1 Sol` and `GPT-6.2 Sol` are priced the same as `GPT-6 Sol` at the input/output level but with a lower cached-input rate.

## Quick recommendations by task

- **General-purpose coding & writing**: `Claude Sonnet 5`, `Claude Sonnet 5.5`, `GPT-6.1 Terra`, `Gemini 4 Hydrogen`, then `GPT-5.6 Luna` as a fast default.
- **Fast / repetitive work**: `GPT-6 Luna`, `GPT-5.6 Luna`, `Claude Haiku 5.5`, `Gemini 3.8 Flash`.
- **Deep reasoning & debugging**: `Claude Opus 5.5`, `GPT-6.2 Astra`, `GPT-5.6 Sol`, `GPT-6.2 Sol`, `Gemini 4 Argon`, `Gemini 4 Carbon`.
- **Working with visuals & multimodal prompts**: `GPT-5.6 Luna`, `Claude Sonnet 5`.
- **Agentic workflows**: `Claude Sonnet 5`, `Claude Sonnet 5.5`, `GPT-6 Astra` (long-horizon autonomous), `GPT-6.2 Astra`, `GPT-5.3 Codex`, `GPT-6.1 Sol`, `Grok 4.6`, `Grok 4.7`.

## Examples

- **Coding prompt**: "Write a Python function that normalizes timestamps, document it, and add pytest coverage." Recommended: `Claude Sonnet 5`, `GPT-5.3 Codex`, `GPT-5.6 Luna`.
- **README or docs**: "Generate a usage section with badges, CLI examples, and troubleshooting notes." Recommended: `Claude Sonnet 5` or `GPT-6.1 Terra`.
- **Zabbix config**: "Create a Zabbix item/trigger for disk occupancy > 85% with macros and recovery actions." Recommended: `Claude Sonnet 5` or `Claude Haiku 5.5` (fast).
- **Ansible refactor**: "Refactor roles into a common collection and sync handlers across playbooks." Recommended: `Claude Sonnet 5`, `GPT-5.3 Codex`, or `GPT-6.1 Sol`.
- **Visual debugging**: "Analyze this screenshot of the UI and suggest CSS/layout fixes." Recommended: `GPT-5.6 Luna` or `Claude Sonnet 5`.
- **Long-running agent task**: "Analyze a large codebase, diagnose a cross-service deadlock, and implement a verified fix." Recommended: `GPT-6 Astra`, `GPT-6.2 Astra`, or `Claude Opus 5.5`.
- **Fast/cheap iteration**: "Rename this variable across the file and update the docstring." Recommended: `GPT-6 Luna` or `Claude Haiku 5.5`.

## Updater prompt

```text
Run `opencode api get /api/model` and filter its `data` array for enabled chat models
with `providerID == "github-copilot"`. Build exact references as `providerID + "/" + id`.

Fetch the latest GitHub Copilot model pages at these URLs (source of truth for pricing/lifecycle; the models list is cached models.dev data):
- https://docs.github.com/en/copilot/reference/ai-models/supported-models
- https://docs.github.com/en/copilot/reference/ai-models/model-comparison
- https://docs.github.com/en/copilot/reference/copilot-billing/models-and-pricing

Parse the pages for:
- per-token pricing (input / cached input / cache write / output per 1M tokens) and AI-credit conversion
- recommended task mappings and any new model categories

Update README_copilot_models.md using ONLY models that appear in the available `github-copilot` provider model list.
Preserve the top-level structure (Overview, Agent quick model map, Models table, Quick recommendations, Examples, Availability & billing, Updater prompt).
Mark retiring models with the retirement date, and update examples if new capabilities are advertised.
Keep the `Agent quick model map` YAML selection block in sync with the prose picks.

After updating the README, regenerate models.copilot.json from the available model list:
- Use the exact provider IDs from the available `github-copilot` model list (e.g. `github-copilot/claude-sonnet-5`).
- Preserve native V2 structure: `$schema`, `model`, and `agents` entries for `title`, `plan`, `build`, `explore`, `implementer`, `code-reviewer`, `spec-reviewer`.
- Set the top-level `model` to `github-copilot/auto`.
- Optimal flow: use a DIFFERENT model family for `code-reviewer` than `build`/`implementer` to avoid shared blind spots. Mapping:
  - `plan` -> strongest reasoning model
  - `build`/`implementer` -> strong coding model
  - `code-reviewer` -> strong reasoning from a DIFFERENT family than the builder
  - `spec-reviewer` -> strongest reasoning model
  - `explore` and `title` -> fast/lightweight

Fix markdownlint issues in README_copilot_models.md
```

---

References:

- Supported models: [GitHub Copilot -- Supported models](https://docs.github.com/en/copilot/reference/ai-models/supported-models)
- Model comparison: [GitHub Copilot -- Model comparison](https://docs.github.com/en/copilot/reference/ai-models/model-comparison)
- Models and pricing: [GitHub Copilot -- Models and pricing](https://docs.github.com/en/copilot/reference/copilot-billing/models-and-pricing)
