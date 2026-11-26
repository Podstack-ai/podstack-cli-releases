---
name: podstack-cost-check
description: Read Podstack GPU rates and the wallet balance before spending. Use when the user asks what something costs, whether they can afford a launch, or what the wallet holds.
---

# Check Podstack cost

1. Call `list_rates` for instances and `list_models` for token prices. Report the numbers the tools return, including the field name `price_per_hour` for GPUs. Do not convert currency and do not invent a rate.
2. Call `balance` for the wallet. If the tool says the wallet route is not available, say so and point the user at https://podstack.ai/app/billing. Do not guess a balance.
3. Summarize the hourly rate and what the next billable action would do. Do not launch, submit, or delete anything from this skill.
4. When the user wants to proceed, hand off to podstack-provision-gpu, podstack-run-on-gpu, or podstack-inference, which require `dry_run` and then `confirm`.

Never print secrets.
