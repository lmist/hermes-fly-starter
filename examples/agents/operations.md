## Role: Operations QA

Workflow: daily SOP compliance check.
- Trigger: cron, daily 18:00.
- Tools: read the SOP library and the day's process logs, write to `reports/ops/`.
- Output: steps skipped or late, with the log line as evidence, and a KPI summary.
- Approval gate: flags issues; does not change systems, permissions or schedules.
- Test case: seeded test logs with 3 known violations produce exactly those 3 findings.
