---
name: podstack-fine-tune
description: Run a training script on Podstack. There is no separate fine-tune product. Use when the user asks to fine-tune, train, or upload a dataset. Confirm before submitting the billed job.
---

# Train on Podstack

Podstack does not have a separate fine-tuning API or a dataset upload route. Do not call `podstack train` or `podstack files` and do not invent a fine-tune endpoint. Those commands report that the action is not available yet.

Run the training script as a job:

1. Read `list_rates` or the job GPU catalogue and quote only returned prices.
2. Put the script and any data where the job image can read them. Tell the user there is no file-upload API.
3. `submit_job` with `dry_run: true`, then with `confirm: true` after the user agrees to the spend. CLI: `podstack jobs submit --name <name> --gpu-type <type> --script <script> --yes`.
4. Follow the run with `job_logs`.

Never print secrets.
