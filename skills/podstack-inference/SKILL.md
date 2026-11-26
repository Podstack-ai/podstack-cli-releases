---
name: podstack-inference
description: Call a Podstack hosted model or manage a dedicated inference endpoint. Use for chat, model discovery, or an endpoint the user wants to create or delete. Confirm before spending credits.
---

# Podstack inference

Hosted inference is billed from the project wallet using the token prices returned by `list_models`. Do not invent model ids or prices.

## Chat

1. `list_models` and pick an id the user asked for, or show the list.
2. Tell the user the call spends wallet credits, then `run_inference` or `chat` with that model id.
3. CLI: `podstack infer chat --model <id> --prompt "..."`.

## Dedicated endpoint

1. Preview with `create_endpoint` and `dry_run: true`.
2. Create only with `confirm: true` (CLI: `podstack endpoints create ... --yes`).
3. `list_endpoints` to get the URL. `delete_endpoint` requires `confirm: true`.

`list_functions` lists GPU functions. Creating a function is not a REST call. Point the user at the Podstack Python package.

Never print API keys or secret values.
