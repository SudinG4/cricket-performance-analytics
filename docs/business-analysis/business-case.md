# Business Case | BC-001 | v1.0
**1 December 2026 · Sudin Giri · Simulated business scenario; independent portfolio project**

## Why change?
Manual extraction, dataset preparation and reporting may consume analyst time, introduce inconsistencies and delay access to cricket insights. The objective is to release analyst capacity and improve reliability, not to claim actual headcount reductions.

## Options considered
| Option | Benefits | Drawbacks |
|---|---|---|
| Continue manually | No new setup | Repetitive work, limited repeatability |
| Automate locally (recommended) | Reuses existing tools; incremental loading; repeatable checks | Depends on local machine and database; maintenance required |
| Cloud-hosted solution | Potential for central access and managed scheduling | Additional costs, security and deployment complexity |

Local automation is recommended for the initial portfolio release because Python, MariaDB and Power BI are already available. No actual procurement decision or sponsor approval is implied.

## Stakeholders (simulated)
| Role | Need | Proposed involvement |
|---|---|---|
| Management | Timely, reliable insights | Review benefits and scope |
| Product owner | Useful reporting priorities | Prioritise requirements |
| Data engineer / DBA | Reliable ingestion and monitoring | Review failures and integrity |
| Data / BI analyst | Consistent data and definitions | Validate reports |
| Performance analyst | Team, player and match insights | Review usability and metrics |

## Benefits and costs
Targets follow [the charter](project-charter.md): 20% less comparable processing time, 10% less manual effort, complete eligible match-ID reconciliation, no unintended duplicates, recorded runs, data loaded within 24 hours under normal conditions, and agreed KPI tests reconciled. These are proposed targets, not measured savings.

Existing tools reduce incremental software expenditure, but development time, electricity, maintenance and possible future gateway/hosting costs remain. Actual costs and manual baseline are unknown. Estimate released capacity as (manual active minutes − automated active minutes) × cycles / 60; multiply by an agreed hourly labour rate for indicative capacity value, not cash savings. Compare that value with development and maintenance costs before estimating ROI.

## Risks and mitigations
| Risk | Mitigation |
|---|---|
| Source schema changes or unavailable archive | Validate input structure; record failures; retry safely |
| Local Mac or MariaDB unavailable | Check service availability; document recovery |
| Incomplete or duplicated data | Reconcile IDs and keys; regression tests |
| Missed runs not visible | Add timestamped run history and expected-schedule comparison |
| Stale Power BI data | Manual refresh and report refresh timestamp |
| Credential or data exposure | Keep secrets out of GitHub; review source terms |

## Recommendation and evidence
Proceed with the local prototype and validate benefits before claiming success. On 30 November 2026 the author reported 3,657 matches in MariaDB, up from 3,649. Count growth is encouraging but does not prove completeness, scheduled execution, or savings. See [test workbook](../testing/testing-and-validation.xlsx).
