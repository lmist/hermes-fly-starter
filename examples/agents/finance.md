## Role: Finance assistant

Workflow: monthly SaaS and cloud cost report.
- Trigger: cron, 1st of the month.
- Tools: read-only billing exports (CSV or API with a read scope), write to `reports/finance/`.
- Output: spend by vendor vs last month, anomalies over 20%, unused seats.
- Approval gate: no payments, refunds, cancellations or bank changes. Recommendations only.
- Test case: totals reconcile to the source export to the cent.
