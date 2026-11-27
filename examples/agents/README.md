# Department pilot agents

Each file is a role overlay. Append it to `infra/seed/SOUL.md` for a single-role deploy, or deploy one Fly app per department (`TF_VAR_app_name=hermes-finance`) so each gets its own volume, memory, secrets and least-privilege credentials.

Every pilot has: one bounded workflow, a trigger, the tools it may use, an approval gate, and a test case to verify the output.
