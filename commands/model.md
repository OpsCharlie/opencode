---
description: Recommend the best model for the active profile using current session context
agent: plan
---

Recommend the best model for the current session context and user request. This command only recommends a model; it does not switch the session model or change configuration.

Instructions:
- Read `README_models.md` from `$XDG_CONFIG_HOME/opencode` (default `~/.config/opencode`) as the profile
  recommendation source. Deployment installs the README for the active profile
  (`opencode`, `openrouter`, `copilot`, or `claude`) under this name.
  If it is missing or the profile is unclear, report that and ask rather than assuming a profile.
- Prefer its "Agent quick model map" YAML block: pick the category that best matches the request and
  use its `primary` (and `fallback` when ambiguous).
- Verify recommendations against the current OpenCode model catalog using the `opencode.models` tool,
  or `opencode api get /api/model` if the tool is unavailable (models are in the response's `data` array).
  Some guides use display names: resolve these by matching catalog names within the active provider,
  then return the exact catalog ID. Never derive a slug from a display name. If a name has multiple
  matches, ask which is intended rather than guessing.
  Return exact catalog `providerID/modelID` values, including any provider-specific prefixes within
  the model ID. IDs are not interchangeable between providers.
  If a profile recommendation is absent from the catalog, report that and choose a verified alternative
  for the same profile if available. If catalog verification fails, report the guide recommendation
  as unverified without inventing an exact ID.
- Use current catalog pricing when available, with units; otherwise show `price unavailable` rather than guessing.
- Infer the task type from this session's context (current request, files touched, and objective).
- Map the request to one of these categories: general, fast, reasoning, multimodal, or agentic.
- If the request is ambiguous, provide both a primary and fallback model.
- Keep the answer short and actionable.

Output format:

```text
Model recommendation (session model unchanged):
- Primary: <exact providerID/modelID> - <one-line reason tied to the current session request> - <price with units or price unavailable>
- Fallback: <exact providerID/modelID> - <one-line reason> - <price with units or price unavailable>
```

If the user passed extra details (`$ARGUMENTS`), use them to refine the selection.
