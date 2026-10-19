---
description: Select the best model for the active profile using current session context
agent: plan
---

Select the best model for the current session context and user request.

Instructions:
- Use `~/.config/opencode/README_models.md` as the source of truth. `__deploy.sh` installs the
  README for the active profile (`home`/opencode, `copilot`, or `claude`) under this name.
- Prefer its "Agent selection map" YAML block: pick the category that best matches the request and
  use its `primary` (and `fallback` when ambiguous).
- Infer the task type from this session's context (current request, files touched, and objective).
- Map the request to one of these categories: general, fast, reasoning, multimodal, or agentic.
- If the request is ambiguous, provide both a primary and fallback model.
- Keep the answer short and actionable.

Output format:

```text
Model selection:
- Primary: <model> - <one-line reason tied to the current session request> - <price>
- Fallback: <model> - <one-line reason> - <price>
```

If the user passed extra details (`$ARGUMENTS`), use them to refine the selection.
