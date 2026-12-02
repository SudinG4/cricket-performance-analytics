# Business Requirements Document | BRD-001 | v1.0

**Project:** T20 International Cricket Analytics & Performance Intelligence  
**Author:** Sudin Giri  
**Date:** 2 December 2026  
**Status:** Retrospective portfolio baseline; simulated business requirements, no external approval.

## 1. Purpose and business context

The hypothetical organisation relies on manual cricket data extraction, preparation and reporting. The proposed solution reduces repetitive work and supports consistent historical performance analysis through scheduled ingestion, relational storage, SQL validation and Power BI reporting. No actual stakeholder interviews, realised savings or external acceptance are claimed.

See [project charter](project-charter.md), [business case](business-case.md) and [process analysis](process-analysis.md).

## 2. Scope and stakeholders

Version 1.0 covers Cricsheet men's T20I JSON data, local Python ETL, MariaDB, SQL quality checks and analytics, and Power BI Import reporting with manual refresh. Live scores, predictive analytics, cloud deployment and automated Power BI Service refresh are excluded. Simulated stakeholders are management, product owner, data engineer/DBA, BI analyst and cricket performance analyst. The portfolio author performs development and validation.

## 3. Requirements and acceptance criteria

IDs, priorities, scope and test references match the existing [traceability matrix](requirements-traceability.xlsx). Status describes inspected source code or reported project evidence, not formal acceptance.

| ID | Requirement | Priority | Acceptance criteria | Tests | Evidence / status |
|---|---|---|---|---|---|
| BR-01 | Acquire and load eligible source matches through scheduled Python processing. | Must | Eligible source IDs reconcile with destination IDs; scheduled execution is evidenced. | TC-01, TC-02 | Acquisition and loader code present; live schedule and full reconciliation pending. |
| BR-02 | Process new and modified files and skip unchanged files using SHA-256 fingerprints. | Must | Controlled new, changed and unchanged cases produce expected records without unintended duplicates; failed writes roll back. | TC-03, TC-04 | Hash comparison, per-match commits and rollback logic present; controlled tests pending. |
| BR-03 | Store match, innings, delivery and synchronisation records in MariaDB. | Must | Defined primary keys and parent-child relationships hold; eligible IDs reconcile. | TC-02, TC-05 | DDL supplied; live verification pending. Venue mapping is an additional reference table. |
| BR-04 | Validate coverage, missing values, duplicate candidates, run arithmetic and sync integrity. | Must | Quality checks return expected results; exceptions are documented and reviewed. | TC-05, TC-06 | SQL supplied; historical observations recorded; regression testing pending. |
| BR-05 | Record timestamped execution outcomes and identify missed scheduled runs. | Must | Every initiated run has a recorded outcome; expected schedule can be reconciled with run history; failure cases tested. | TC-07, TC-08 | Shell script records timestamps, attempts, status and counts; missed-run detection and runtime coverage not verified. |
| BR-06 | Provide reusable historical match, team, batting, bowling and venue analysis. | Must | SQL outputs match agreed definitions and independently checked samples; reporting views preserve expected grain and totals. | TC-09 | Analysis and reporting SQL supplied; latest results and acceptance pending. |
| BR-07 | Provide interactive Power BI Import reporting with controlled manual refresh. | Must | Report refresh succeeds and agreed KPIs reconcile with SQL under identical filters and rounding. | TC-10, TC-11, TC-14 | Import mode reported; actual PBIX, DAX and refresh evidence not inspected. |
| BR-08 | Reduce comparable processing time and manual effort. | Should | At least 20% reduction in elapsed processing time and 10% reduction in active manual effort against equivalent baseline runs. | TC-12 | Targets proposed; baseline and measured benefits pending. |
| BR-09 | Load newly available source data within 24 hours under normal conditions. | Must | Source availability and successful load timestamps demonstrate the target over the proposed observation window. | TC-13 | Pending measurement. |
| BR-10 | Maintain reproducible documentation and requirements-to-test traceability. | Must | Setup, architecture, data dictionary, process maps, requirements and test evidence agree with delivered code; exceptions disclosed. | TC-15 | Documentation present; final consistency review pending. |

## 4. Business rules and metric definitions

- One match per source match ID; innings identified by match ID and innings number; deliveries by match ID, innings number, over number and delivery number.
- Repeated date/team/venue combinations are duplicate candidates, not automatically duplicate matches. Additional innings must not be deleted merely because their number exceeds two.
- Preserve original venue names; apply verified aliases through `venue_mapping` and `vw_matches_clean` for reporting.
- Batter runs exclude extras; team scoring totals include recorded extras. Four- and six-run delivery counts are run-value indicators, not verified boundary events.
- Recorded deliveries are not necessarily legal balls. Runs per recorded delivery = sum of recorded total runs / recorded delivery count. Average runs per recorded batting innings is not official batting average.
- The current stored schema does not support verified wickets, official strike rates, bowling economy, match winners or victory margins. These metrics are deferred until additional source fields and tests are implemented.
- Reporting views distinguish innings beyond the second as additional innings for phase analysis. The standalone advanced SQL phase query does not yet apply that same rule; reconcile before comparing phase KPIs.
- Annual comparisons must disclose incomplete coverage and missing years. A previous recorded year is not necessarily the previous calendar year.
- Reports are imported snapshots; database load and report refresh timestamps are distinct.

## 5. Non-functional requirements

| Area | Requirement / verification |
|---|---|
| Integrity | Enforce declared keys, preserve source identifiers and reconcile source/reporting records (BR-02–04, BR-06). |
| Reliability | Transactional per-match loading, controlled retries for transient download failures and recorded outcomes (BR-02, BR-05). |
| Freshness | Proposed 24-hour source-to-load target under normal operating conditions (BR-09). |
| Performance | Comparable baseline and automated measurements against charter targets (BR-08). |
| Security | Retrieve credentials outside source code; exclude secrets, local logs and raw datasets from public repository (BR-10). |
| Maintainability | Document dependencies, execution order, paths, recovery and metric limitations (BR-10). |
| Usability | Clear report labels, filters and supported metric definitions; simulated user review and SQL reconciliation (BR-07). |

## 6. Simulated user stories

| Role | Need and value | Linked requirements |
|---|---|---|
| Data engineer / DBA | As a data engineer, I want changed files synchronised safely and runs recorded so that I can investigate failures and stale data. | BR-01–05, BR-09 |
| BI analyst | As a BI analyst, I want consistent venue names and validated reporting views so that my reports use reliable data. | BR-04, BR-06, BR-07 |
| Performance analyst | As a performance analyst, I want team, player and scoring comparisons with clear definitions so that I can interpret historical patterns. | BR-06, BR-07 |
| Management | As a manager, I want evidence of reduced preparation effort and reliable reporting so that I can evaluate the proposed investment. | BR-08, BR-09, BR-10 |

## 7. Prioritisation and exclusions

Must and Should priorities are maintained in the traceability matrix above. No additional Could requirements are committed to this release. Live feeds, predictive models, cloud hosting and automated report refresh are Won't-have items for v1.0. Unsupported official cricket metrics are deferred pending schema expansion and validation.

## 8. Constraints, assumptions and dependencies

Local Mac, MariaDB availability, network access, macOS Keychain configuration, Python dependencies and Windows Power BI Desktop are dependencies. Source coverage and publication timing are controlled by Cricsheet. Actual manual baselines, external user feedback and formal sponsor approval are unavailable. Source usage terms must be reviewed before redistribution.

## 9. Validation and change control

Use the [testing workbook](../testing/testing-and-validation.xlsx) and [traceability matrix](requirements-traceability.xlsx) to record actual test outcomes. The charter's success criteria SC-001–SC-007 remain proposed until verified. Record scope changes, rationale, impacted requirements and tests. Simulated UAT is not external acceptance. The portfolio owner may accept or defer documented exceptions before publication.
