# T20 International Cricket Analytics & Performance Intelligence

**Project Charter | PC-001 | Version 1.0 | 1 December 2026**

**Author:** Sudin Giri — independent portfolio project  
**Status:** Portfolio baseline; no external sponsor approval  
**Context:** Simulated business scenario; actual technical implementation and user-reported observations are identified separately. This charter was prepared retrospectively after initial development.

## 1. Business problem and justification

The hypothetical organisation relies on manual extraction of cricket data, dataset preparation and report production. These activities may increase reporting turnaround times, repetitive workload and the risk of human error or inconsistent information. Growing data volumes may increase processing demands; database overload has not been established.

The project aims to reduce manual effort, improve data availability and consistency, and allow analysts to spend more time on performance insights. Automation may release staff capacity rather than reduce headcount or actual expenditure. Benefits must be measured against comparable baselines before being claimed as achieved.

## 2. Stakeholders

The following roles and impacts are simulated assumptions, not findings from interviews.

| Role | Interest or responsibility |
|---|---|
| Management / sponsor | Timely, reliable information and prioritisation of investment. |
| Product owner | Scope, reporting priorities and acceptance criteria. |
| Data engineer / database administrator | Reliable ingestion, monitoring, integrity and maintainability. |
| Data / BI analyst | Less repetitive preparation; consistent data and reporting definitions. |
| Cricket performance analyst | Accessible team, player and match insights. |

The portfolio author performs analysis, development, documentation and testing. No actual stakeholder engagement or sponsor sign-off is claimed.

## 3. Proposed solution

Create a centralised analytics platform using Cricsheet men's T20 International JSON data. Scheduled Python extraction and transformation will load structured records into MariaDB. Match identifiers and file hashes stored in `match_sync` will distinguish new, changed and unchanged files; unchanged files should be skipped. SQL checks will validate completeness, uniqueness and relational integrity. Timestamped execution records and error handling will support troubleshooting and detection of missed runs. Power BI will provide interactive reports using Import mode with manual refresh in version 1.0.

**Data flow:** Cricsheet JSON → scheduled Python ETL (macOS launchd) → file change detection → MariaDB → SQL validation → Power BI Import refresh → performance reporting.

## 4. Success criteria

All targets are proposed acceptance criteria, not achieved results. Evaluate at release acceptance; monitor freshness and run history over a proposed seven-day observation window. Manual baselines and test samples must be defined before evaluation.

| ID | Proposed target | Verification method |
|---|---|---|
| SC-001 | At least 20% reduction in comparable extraction/preparation elapsed time. | Timed manual and automated runs on equivalent inputs. |
| SC-002 | At least 10% reduction in manual processing effort. | Compare active staff minutes per equivalent cycle; no headcount savings claimed. |
| SC-003 | 100% reconciliation of eligible source and destination match IDs. | Compare archive file IDs with database IDs; document exclusions. |
| SC-004 | Zero unintended duplicate records at defined table grain. | Key uniqueness and business duplicate checks. |
| SC-005 | 100% of initiated runs recorded with timestamps and outcome; missed scheduled runs identifiable. | Compare execution history with expected schedule; test failure and missed-run scenarios. |
| SC-006 | Newly available source data loaded within 24 hours under normal operating conditions. | Compare observed source availability and successful processing timestamps. |
| SC-007 | 100% of agreed KPI test cases reconcile with SQL results. | Compare Power BI measures to independently validated SQL using identical filters and rounding rules. |

## 5. In scope — version 1.0

| ID | Deliverable | Related success criteria |
|---|---|---|
| IS-001 | Cricsheet men's T20I JSON acquisition. | SC-003, SC-006 |
| IS-002 | Scheduled Python extraction, transformation and loading. | SC-001, SC-002, SC-006 |
| IS-003 | Incremental new/modified file processing and unchanged-file skipping. | SC-001, SC-004 |
| IS-004 | MariaDB database: matches, innings, deliveries and match_sync. | SC-003, SC-004 |
| IS-005 | SQL data-quality and relational integrity checks. | SC-003, SC-004, SC-007 |
| IS-006 | Timestamped execution history, error handling and missed-run detection. | SC-005, SC-006 |
| IS-007 | SQL analysis of team, player, batting, bowling, venue and match performance. | SC-007 |
| IS-008 | Interactive Power BI reports, KPI definitions, DAX, filters and manual refresh. | SC-007 |
| IS-009 | BA and technical documentation, process maps, ERD, data dictionary and runbook. | Supports all criteria |
| IS-010 | Reconciliation, functional testing, traceability and simulated UAT. | SC-001–007 |

## 6. Out of scope — version 1.0

| ID | Exclusion | Rationale |
|---|---|---|
| OS-001 | Live ball-by-ball feeds and real-time scores. | Batch historical analytics is the intended delivery model. |
| OS-002 | Women's T20Is, domestic leagues, IPL, ODI and Test cricket. | Maintain a defined source population. |
| OS-003 | Predictive machine learning and betting recommendations. | Descriptive and diagnostic analytics are the priority. |
| OS-004 | Mobile application or custom public web platform. | Power BI is the reporting interface. |
| OS-005 | Cloud migration, enterprise deployment and high availability. | Local infrastructure is sufficient for the portfolio release. |
| OS-006 | DirectQuery and automated Power BI Service refresh. | Connector, gateway and hosting requirements need separate assessment. |
| OS-007 | Commercial multi-user access, enterprise SSO and role-based deployment. | Not required for the independent prototype. |

## 7. Constraints, assumptions and dependencies

| Type | Description |
|---|---|
| Constraint | Free or existing tools; independent development capacity. |
| Constraint | MariaDB hosted locally on macOS through XAMPP; extraction depends on machine, database and network availability. |
| Constraint | Power BI Desktop on Windows requires network access to MariaDB for refresh; imported reports are snapshots. |
| Constraint | Source coverage, publication timing and revisions are controlled by Cricsheet. |
| Assumption | Match IDs are stable identifiers; hash comparison detects changed file content. Validate processing behavior. |
| Assumption | Hypothetical users require historical performance reporting, not live scoring. |
| Dependency | Compatible Python libraries, database credentials, scheduler configuration and Power BI connector. |
| Dependency | Data usage terms reviewed before public redistribution; secrets and local network details excluded from GitHub. |

## 8. Current implementation and evidence

| Capability | Status / evidence |
|---|---|
| Data acquisition and relational storage | Implemented per project history; four core tables established. |
| Scheduled extraction and hash comparison | Implemented per project history; unchanged-match log entries observed. |
| Incremental loading | User-reported match count grew from 3,649 to 3,657 on 30 November 2026. Count agreement alone does not establish file-level completeness or prove scheduled execution. |
| SQL data quality | Earlier mandatory-field and relational checks reported successful; duplicate investigation and latest-data regression checks pending. |
| Power BI | Import mode established; latest refresh and KPI reconciliation pending. |
| Monitoring | Existing log lacks timestamps in the inspected sample; daily run history, missed-run detection and failure tests pending. |
| Business acceptance | No external UAT or approval; simulated acceptance and actual technical test evidence to be documented. |

## 9. Delivery milestones and acceptance

| Milestone | Exit condition |
|---|---|
| Initiation | Charter baseline reviewed by portfolio owner. |
| Requirements and process analysis | BRD, As-Is/To-Be maps, prioritised backlog and acceptance criteria documented. |
| Technical baseline | Architecture, schema, source-to-target mapping and runbook verified against actual implementation. |
| Analytics and reporting | Accepted SQL scripts and Power BI measures documented; findings supported by results. |
| Validation | Traceability matrix completed; success criteria tested, exceptions and defects recorded. |
| Publication | README, evidence screenshots, documentation and reproducible setup instructions published without secrets. |

Scope changes should be recorded with rationale, impact on requirements, effort and tests, then accepted or deferred by the portfolio owner. Release acceptance requires documented evidence against each success criterion or an explicit unresolved exception. No external approval is implied.

**Source:** Cricsheet downloads — https://cricsheet.org/downloads/ (dataset source; historical counts above are user-reported project observations, not independently audited in this document).
