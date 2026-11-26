---
name: podstack-provision-gpu
description: Launch a Podstack GPU instance after reading live catalogue rates. Use when the user wants a machine, a VM, or SSH access on Podstack. Confirm before any launch.
---

# Provision a Podstack GPU

Use the Podstack MCP server (`podstack mcp serve`) or the `podstack` CLI. The server reads the CLI login. Never paste an API key into a config file, a prompt, or a log.

## Steps

1. Call `list_gpus` and `list_rates`. Quote only the `price_per_hour` values those tools return. Do not invent a price, a GPU spec, or a region.
2. Show the user the GPU type, count, region, tier, and hourly rate, and ask them to confirm the spend.
3. Preview with `create_instance` and `dry_run: true` (CLI: `podstack gpu instances create ... --dry-run`).
4. Launch only after confirmation, with `confirm: true` (CLI: `--yes`). Pass `gpu_type` or `offering_id` from the rate row, plus `ssh_key_ids` when the user has a key (`podstack gpu keys`).
5. Poll `get_instance` until `ssh` is present, then share the SSH command. It does not contain the API key.

`stop_instance` and `start_instance` are not available. Terminating deletes the instance and its disk. Call `terminate_instance` only with `confirm: true`.

Never print secret values, API keys, or private keys.
