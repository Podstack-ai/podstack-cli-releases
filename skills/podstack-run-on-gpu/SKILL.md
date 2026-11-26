---
name: podstack-run-on-gpu
description: Run a command on a Podstack GPU by SSH exec or by submitting a job. Use when the user wants to execute code, a script, or a training step on Podstack. Confirm before a billed job.
---

# Run work on a Podstack GPU

Prefer MCP tools. The CLI equivalents are `podstack gpu instances exec` and `podstack jobs`.

## On an instance that is already running

1. `list_instances` or `get_instance` and confirm the instance id with the user.
2. `exec_command` with that id and one command. Output comes back in the tool result.
3. Move files with `upload_file` or `download_file`. Paths stay on the user's machine and the instance. Do not upload credential files.

## As a job

Jobs run a script and stop when it finishes. The user pays for the time the job runs.

1. `list_jobs` is safe. For a new job, call `submit_job` with `dry_run: true` first.
2. Show the GPU type, image, and script. Launch only with `confirm: true` (CLI: `podstack jobs submit ... --yes`).
3. Read progress with `job_logs`. Cancel with `cancel_job` and `confirm: true`.

There is no separate fine-tune API. A training script belongs in a job. See the podstack-fine-tune skill.

Never print secrets. If a tool says an action is not available yet, stop.
