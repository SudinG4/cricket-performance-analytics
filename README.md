# T20 International Cricket | Performance Intelligence

### End-to-End Data Analytics, Business Analysis & Business Intelligence Project

**Developed by Sudin Giri**

![Python](https://img.shields.io/badge/Python-Data%20Engineering-3776AB?logo=python&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Data%20Analytics-4479A1)
![MariaDB](https://img.shields.io/badge/MariaDB-Database-003545?logo=mariadb)
![Power BI](https://img.shields.io/badge/Power%20BI-Business%20Intelligence-F2C811?logo=powerbi&logoColor=black)
![Business Analysis](https://img.shields.io/badge/Business%20Analysis-Requirements%20%26%20Process-00897B)
![Automation](https://img.shields.io/badge/Automation-macOS%20launchd-555555)

---

## Project Overview

An end-to-end cricket analytics solution that transforms publicly available men's T20 International cricket data into structured, interactive performance intelligence.

The project combines automated Python data ingestion, relational database design, advanced SQL analytics, Power BI reporting and structured Business Analysis documentation.

It demonstrates the complete analytical lifecycle, from defining a business problem and documenting requirements to developing a technical solution, validating data and delivering interactive reporting.

The business scenario is simulated, while the Python pipeline, database, SQL scripts and demonstrated Power BI functionality represent actual technical implementation.

## Project at a Glance

| Metric | Project Snapshot |
|---|---|
| Initial Matches | 3,649 |
| Latest Recorded Match Count | 3,657 — 30 November 2026 |
| Initial Delivery Records | 820,658 |
| Core Database Tables | 4 |
| Supporting Mapping Tables | 1 |
| SQL Reporting Views | 9 |
| Python Scripts | 4 |
| SQL Scripts | 9 |
| Data Acquisition | Automated Python pipeline |
| Database Synchronisation | SHA-256 incremental processing |
| Scheduling | macOS launchd |
| Reporting | Power BI Import mode |

Dataset counts are historical project observations and may change as the automated pipeline processes new source data.

---

## Table of Contents

- [Business Problem](#business-problem)
- [Proposed Solution](#proposed-solution)
- [System Architecture](#system-architecture)
- [Power BI Dashboard](#power-bi-dashboard)
- [Analytical Insights](#analytical-insights)
- [Technology Stack](#technology-stack)
- [Python ETL Pipeline](#python-etl-pipeline)
- [Database Architecture](#database-architecture)
- [SQL Analytics](#sql-analytics)
- [Data Quality and Validation](#data-quality-and-validation)
- [Business Analysis Documentation](#business-analysis-documentation)
- [Repository Structure](#repository-structure)
- [Setup and Execution](#setup-and-execution)
- [Project Status](#project-status)
- [Limitations](#limitations)
- [Future Enhancements](#future-enhancements)
- [Skills Demonstrated](#skills-demonstrated)
- [Author](#author)

---

## Business Problem

In a simulated sports analytics environment, analysts rely on manual data extraction, preparation and reporting to investigate cricket performance.

This approach can introduce several challenges:

- Repetitive manual data preparation.
- Delays in accessing updated information.
- Inconsistent reporting definitions.
- Potential data-quality issues.
- Difficulty maintaining historical datasets.
- Limited visibility into data-processing failures.
- Inefficient use of analytical resources.

The project investigates how an automated data pipeline and centralised reporting solution can address these challenges.

### Business Objectives

1. Reduce repetitive manual data-processing activities.
2. Improve data consistency and availability.
3. Establish a centralised relational database.
4. Enable repeatable performance analysis.
5. Provide interactive team and player insights.
6. Improve traceability and execution monitoring.

Proposed business benefits are documented as acceptance targets, not independently measured organisational savings.

## Proposed Solution

Develop an integrated analytics platform that:

- Automatically downloads historical cricket data.
- Identifies new and modified match files.
- Avoids unnecessary database reprocessing.
- Stores structured records in MariaDB.
- Validates data using SQL.
- Creates reusable analytical reporting views.
- Delivers interactive Power BI dashboards.
- Records pipeline execution history.
- Maintains requirements and testing documentation.

---

## System Architecture

![T20 Cricket Performance Intelligence Architecture](screenshots/architecture/T20%20Cricket%20Performance%20Intelligence%20Workflow.png)

### End-to-End Workflow

| Stage | Process |
|---|---|
| 1. Source | Cricsheet men's T20I JSON archive |
| 2. Scheduling | macOS launchd triggers the pipeline |
| 3. Orchestration | Shell script manages execution and retries |
| 4. Extraction | Python downloads and extracts match files |
| 5. Change Detection | SHA-256 identifies modified match records |
| 6. Transformation | JSON records are converted into relational structures |
| 7. Loading | MariaDB stores matches, innings and deliveries |
| 8. Validation | SQL checks completeness and consistency |
| 9. Reporting Layer | Reusable SQL views prepare analytical datasets |
| 10. Visualisation | Power BI delivers interactive performance reporting |

Source ingestion and database synchronisation are automated. Power BI Import refresh remains manual.

---

## Power BI Dashboard

### Team Performance — Nepal, 2022

![Nepal Team Performance](screenshots/team-performance/team_performance.png)

### Team Performance — Australia, 2023

![Australia Team Performance](screenshots/team-performance/team_perfomanceaus.png)

### Multi-Year Analysis — Nepal, 2020–2022

![Nepal Multi-Year Performance](screenshots/team-performance/team_performance1.png)

### Reporting Features

- Dynamic team selection.
- Single-year and multiple-year filtering.
- Context-sensitive KPI cards.
- Previous-year comparisons.
- Percentage change indicators.
- Conditional formatting.
- Dynamic selected-year labels.
- Latest recorded match identification.
- Historical match participation trends.
- Historical scoring trends.
- Top five batters by runs.
- Top five bowlers by zero-run rate.

Previous-year comparison cards display "Select one year" when multiple years are selected, avoiding ambiguous period comparisons.

Detailed reporting definitions and dashboard observations are available in the [Reporting and Insights Document](power-bi/reporting-and-insights.md).

---

## Analytical Insights

### Nepal: Increased Match Participation in 2022

| Indicator | 2021 | 2022 | Change |
|---|---:|---:|---:|
| Recorded Matches | 5 | 17 | +240.0% |
| Recorded Runs | 915 | 2,484 | +171.5% |
| Batting Innings | 5 | 17 | +240.0% |

Nepal's recorded match participation increased substantially in 2022, accompanied by higher aggregate scoring output.

However, greater aggregate runs do not independently establish improved batting efficiency. Normalising runs by recorded innings would provide a more meaningful performance comparison.

DS Airee was the leading displayed batter for Nepal in 2022, with 623 runs.

### Australia: Reduced Match Activity in 2023

| Indicator | 2022 | 2023 | Change |
|---|---:|---:|---:|
| Recorded Matches | 20 | 8 | -60.0% |
| Recorded Runs | 3,001 | 1,517 | -49.5% |
| Batting Innings | 21 | 8 | -61.9% |

Australia's aggregate scoring output decreased alongside lower recorded match participation.

The reduction in total runs should therefore be interpreted in the context of reduced playing opportunities rather than automatically attributed to weaker batting performance.

TM Head was the leading displayed batter for Australia in 2023, with 209 runs.

### Nepal: Multi-Year Performance

Across the selected years 2020–2022, the dashboard displays:

- 24 recorded matches.
- 3,582 total runs.
- 24 batting innings.
- DS Airee as the leading displayed batter with 775 runs.
- Karan KC with the highest displayed zero-run rate of 51.49%.

These observations demonstrate dynamic aggregation across multiple selected reporting periods.

All dashboard figures are screenshot-based observations. Independent SQL-to-DAX reconciliation remains pending.

---

## Technology Stack

| Technology | Application |
|---|---|
| Python | Data extraction, transformation and loading |
| Requests | HTTP-based source acquisition |
| PyMySQL | Database connectivity |
| MariaDB | Relational data storage |
| SQL | Data validation and analytical reporting |
| XAMPP | Local database hosting |
| Beekeeper Studio | SQL development and testing |
| SHA-256 | File fingerprinting and change detection |
| macOS Keychain | Secure credential retrieval |
| Zsh | Pipeline orchestration |
| macOS launchd | Scheduled execution |
| Power BI Desktop | Interactive reporting and data modelling |
| DAX | Dynamic reporting calculations |
| Markdown | Project documentation |
| Excel | Requirements traceability and testing |
| GitHub | Version control and portfolio presentation |

---

## Python ETL Pipeline

The Python pipeline downloads Cricsheet JSON data and synchronises structured records into MariaDB.

### Python Scripts

| Script | Responsibility |
|---|---|
| [fetch_cricket.py](python/fetch_cricket.py) | Download and extract new or modified source files |
| [load_deliveries.py](python/load_deliveries.py) | Synchronise matches, innings, deliveries and file hashes |
| [load_matches.py](python/load_matches.py) | Original standalone match loader |
| [load_innings.py](python/load_innings.py) | Original standalone innings loader |

The standalone match and innings loaders demonstrate earlier development stages.

The current automated pipeline uses fetch_cricket.py followed by load_deliveries.py, which handles all core database synchronisation.

### Incremental Data Processing

Instead of rebuilding the complete database during every execution, the pipeline calculates a SHA-256 fingerprint for each source match file.

```mermaid
flowchart TD
    A[Read Match JSON] --> B[Calculate SHA-256 Hash]
    B --> C[Compare with Stored Hash]
    C --> D{Hash Unchanged?}
    D -->|Yes| E[Skip Match]
    D -->|No or New File| F[Synchronise Match]
    F --> G[Replace Previous Child Records]
    G --> H[Insert Innings and Deliveries]
    H --> I[Update File Fingerprint]
    I --> J[Commit Transaction]
    F -.-> K[Rollback on Processing Failure]
    H -.-> K
    I -.-> K
```

This approach is designed to reduce unnecessary database processing while supporting new and revised source records.

### Automation and Monitoring

The [Pipeline Orchestration Script](automation/run_cricket.sh) implements:

- Timestamped execution messages.
- Automatic retries for eligible network failures.
- Increasing retry delays.
- Standard output and error capture.
- Pipeline exit-status validation.
- Successful completion-message checks.
- New, updated and unchanged file counts.
- CSV execution history.
- Failure classification.

The automated loader retrieves its database password from macOS Keychain instead of embedding credentials in the source code.

See [Scheduling Notes](automation/SCHEDULING_NOTES.md) for scheduler configuration guidance.

---

## Database Architecture

The relational database is named `cricket_analysis`.

### Entity Relationship Diagram

```mermaid
erDiagram
    MATCHES ||--o{ INNINGS : contains
    INNINGS ||--o{ DELIVERIES : contains
    MATCHES ||--o| MATCH_SYNC : logically_tracks

    MATCHES {
        varchar match_id PK
        date match_date
        varchar team1
        varchar team2
        varchar venue
    }

    INNINGS {
        varchar match_id PK, FK
        int innings_number PK
        varchar batting_team
    }

    DELIVERIES {
        varchar match_id PK, FK
        int innings_number PK, FK
        int over_number PK
        int delivery_number PK
        varchar batter
        varchar bowler
        int batter_runs
        int extras
        int total_runs
    }

    MATCH_SYNC {
        varchar match_id PK
        char file_hash
        timestamp last_processed
    }
```

The match_sync relationship is logical rather than enforced through a foreign key.

### Database Tables

| Table | Purpose |
|---|---|
| matches | Match metadata, participating teams and venues |
| innings | Innings-level information and batting teams |
| deliveries | Recorded delivery-level performance |
| match_sync | File fingerprints and processing timestamps |
| venue_mapping | Reviewed venue aliases and standardised names |

### Database Design Features

- Primary key constraints.
- Composite primary keys.
- Foreign key constraints.
- One-to-many relationships.
- InnoDB transactional storage.
- Transaction commits and rollbacks.
- Defined table granularity.
- Source-preserving venue standardisation.

Resources:

- [Database Schema](sql/schema.sql)
- [Data Dictionary](docs/technical/data-dictionary.xlsx)
- [Technical Documentation](docs/technical/technical-documentation.md)

---

## SQL Analytics

The SQL component is organised into progressive analytical modules, from database exploration to reusable reporting views.

| Module | Analytical Focus |
|---|---|
| [01 — Database Overview](sql/01_database_overview.sql) | Record counts, dataset volume and match coverage |
| [02 — Data Quality](sql/02_data_quality.sql) | Missing values, integrity, duplicates and synchronisation |
| [03 — Match Analysis](sql/03_match_analysis.sql) | Team participation, annual trends and venue activity |
| [04 — Batting Analysis](sql/04_batting_analysis.sql) | Run scorers, innings performance and player contribution |
| [05 — Bowling Analysis](sql/05_bowling_analysis.sql) | Bowling workload, scoring rates and matchups |
| [06 — Advanced Analysis](sql/06_advanced_analysis.sql) | Scoring phases, statistical variation and outlier detection |
| [07 — Reporting Views](sql/07_reporting__views.sql) | Reusable datasets for business intelligence |
| [Venue Standardisation](sql/venue_standardisation.sql) | Venue alias mapping and data cleansing |
| [Database Schema](sql/schema.sql) | Relational database creation |

### SQL Techniques Demonstrated

- INNER JOIN and LEFT JOIN.
- Composite-key joins.
- Common table expressions.
- Recursive CTEs.
- Window functions.
- DENSE_RANK.
- LAG.
- CASE expressions.
- Conditional aggregation.
- Subqueries.
- UNION ALL.
- NULL handling.
- Duplicate detection.
- Database views.
- Standard deviation.
- Z-score analysis.
- Year-over-year comparisons.

### Advanced Analytical Questions

The SQL scripts investigate questions such as:

- Which teams have the highest average recorded innings scores?
- Which batters contribute the largest share of their team's runs?
- How has team scoring changed year over year?
- Which bowlers record the lowest runs per delivery after applying workload thresholds?
- Which batter-bowler matchups occur most frequently?
- How does scoring intensity vary across innings phases?
- Which individual innings are statistical outliers relative to historical team performance?

### Reusable Reporting Views

| SQL View | Reporting Purpose |
|---|---|
| vw_reporting_matches | Match metadata and standardised venues |
| vw_reporting_innings | Innings-level aggregates |
| vw_reporting_deliveries | Detailed delivery analytics |
| vw_reporting_batter_innings | Individual batting summaries |
| vw_reporting_bowler_innings | Individual bowling summaries |
| vw_reporting_team_appearances | Team participation records |
| vw_reporting_team_year | Annual team activity |
| vw_reporting_venue_activity | Venue-level reporting |
| vw_reporting_phase_year | Annual scoring-phase analysis |

An additional supporting view, vw_matches_clean, exposes standardised venue names without overwriting original source records.

---

## Data Quality and Validation

Data validation is an essential component of the project.

Historical SQL checks investigated:

| Validation Area | Historical Observation |
|---|---|
| Matches without innings | 0 identified |
| Missing match dates | 0 identified |
| Missing team names | 0 identified |
| Missing venues | 0 identified |
| NULL batter or bowler names | 0 identified |
| Invalid run arithmetic | 0 identified |
| Internal delivery-number gaps | 0 identified |
| Matches without deliveries | 0 identified |
| Match/sync ID mismatches | 0 identified |
| Invalid stored hash formats | 0 identified |
| Potential business duplicate groups | 56 groups requiring investigation |

These observations relate to historical November 2026 database checks and should be rerun after subsequent data updates.

Potential business duplicates are not automatically removed because identical match dates, teams and venues can represent legitimate separate matches.

Additional innings are also preserved because matches may contain Super Overs.

### Validation Approach

- Record-count reconciliation.
- Referential integrity checks.
- Source and reporting-view comparisons.
- Duplicate investigation.
- Missing-value analysis.
- Business-rule validation.
- Delivery sequence checks.
- Hash-format validation.
- Requirements traceability.
- Proposed SQL-to-Power BI reconciliation.

See [Data Quality SQL](sql/02_data_quality.sql) and [Testing and Validation](docs/testing/testing-and-validation.xlsx).

---

## Business Analysis Documentation

The project demonstrates Business Analysis alongside technical development.

The documentation applies a simulated business scenario to the actual analytical solution and clearly separates proposed business requirements from implemented functionality.

### Business Analysis Deliverables

| Document | Description |
|---|---|
| [Project Charter](docs/business-analysis/project-charter.md) | Business objectives, project scope, stakeholders, constraints and success criteria |
| [Business Case](docs/business-analysis/business-case.md) | Options analysis, proposed benefits, costs, risks and justification |
| [Business Requirements Document](docs/business-analysis/business-requirements.md) | Requirements, business rules, user stories, prioritisation and acceptance criteria |
| [Process Analysis](docs/business-analysis/process-analysis.md) | As-Is process, To-Be process and gap analysis |
| [Requirements Traceability Matrix](docs/business-analysis/requirements-traceability.xlsx) | Requirements-to-deliverable and requirements-to-test mapping |

### Supporting Technical and Validation Documents

| Document | Description |
|---|---|
| [Technical Documentation](docs/technical/technical-documentation.md) | Architecture, database design, ETL implementation and operational procedures |
| [Data Dictionary](docs/technical/data-dictionary.xlsx) | Database fields, definitions and source mappings |
| [Testing and Validation](docs/testing/testing-and-validation.xlsx) | Test cases, documented observations and pending validation |
| [Reporting and Insights](power-bi/reporting-and-insights.md) | Dashboard functionality, KPI definitions, findings and limitations |

### Business Analysis Techniques Applied

- Business problem definition.
- Business case development.
- Options analysis.
- Stakeholder identification.
- Scope definition.
- Functional and non-functional requirements.
- User stories.
- MoSCoW prioritisation.
- As-Is and To-Be process mapping.
- Gap analysis.
- Acceptance criteria.
- Requirements traceability.
- Risk and constraint identification.
- Test planning.

No external stakeholder interviews, organisational approval or independently measured business benefits are claimed.

---

## Repository Structure

```text
cricket-performance-analytics/
│
├── automation/
│   ├── run_cricket.sh
│   └── SCHEDULING_NOTES.md
│
├── data-model/
│
├── docs/
│   ├── business-analysis/
│   │   ├── project-charter.md
│   │   ├── business-case.md
│   │   ├── business-requirements.md
│   │   ├── process-analysis.md
│   │   └── requirements-traceability.xlsx
│   │
│   ├── technical/
│   │   ├── technical-documentation.md
│   │   └── data-dictionary.xlsx
│   │
│   └── testing/
│       └── testing-and-validation.xlsx
│
├── player-performance/
│
├── power-bi/
│   └── reporting-and-insights.md
│
├── python/
│   ├── fetch_cricket.py
│   ├── load_matches.py
│   ├── load_innings.py
│   └── load_deliveries.py
│
├── screenshots/
│   ├── architecture/
│   │   └── T20 Cricket Performance Intelligence Workflow.png
│   └── team-performance/
│       ├── team_performance.png
│       ├── team_performance1.png
│       └── team_perfomanceaus.png
│
├── sql/
│   ├── schema.sql
│   ├── 01_database_overview.sql
│   ├── 02_data_quality.sql
│   ├── 03_match_analysis.sql
│   ├── 04_batting_analysis.sql
│   ├── 05_bowling_analysis.sql
│   ├── 06_advanced_analysis.sql
│   ├── 07_reporting__views.sql
│   └── venue_standardisation.sql
│
├── .gitignore
└── README.md
```

---

## Setup and Execution

### Prerequisites

- Python 3
- MariaDB
- SQL client
- Power BI Desktop on Windows
- macOS for the supplied automation and Keychain implementation

### 1. Clone the Repository

```bash
git clone https://github.com/SudinG4/cricket-performance-analytics.git
cd cricket-performance-analytics
```

### 2. Install Python Dependencies

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install requests pymysql
```

### 3. Initialise the Database

Execute:

```text
sql/schema.sql
```

Create a restricted database account for the pipeline and configure its credentials securely.

### 4. Prepare the Working Environment

The supplied pipeline was originally developed under:

```text
~/cricket-analysis/
```

The public repository separates Python and automation scripts for readability.

Before executing the supplied automation script, reproduce the original working layout or adapt the script paths and virtual environment configuration.

The current repository is a documented portfolio implementation rather than a tested one-command deployment.

### 5. Run Data Ingestion

From the correctly configured working environment:

```bash
python fetch_cricket.py
```

The extraction script automatically invokes the database synchronisation loader.

### 6. Create Reporting Views

Execute the following SQL scripts in order:

```text
sql/venue_standardisation.sql
sql/07_reporting__views.sql
```

### 7. Validate the Database

Execute:

```text
sql/01_database_overview.sql
sql/02_data_quality.sql
```

Confirm record counts, integrity checks and reporting-view reconciliation.

### 8. Refresh Power BI

1. Ensure MariaDB is running.
2. Ensure the Windows environment can access MariaDB.
3. Configure the Power BI database connection.
4. Refresh the imported data.
5. Compare selected reporting metrics against SQL results.

For complete implementation guidance, see the [Technical Documentation](docs/technical/technical-documentation.md).

---

## Project Status

| Component | Status |
|---|---|
| Python data extraction | Implemented |
| Relational database | Implemented |
| SHA-256 incremental synchronisation | Implemented |
| Secure credential retrieval | Implemented |
| Scheduled pipeline configuration | Implemented; runtime verification ongoing |
| Execution history and retry logic | Implemented in source code |
| SQL data-quality checks | Implemented |
| SQL analytical queries | Implemented |
| Venue standardisation | Implemented |
| SQL reporting views | Implemented |
| Team Performance dashboard | Demonstrated |
| Business Analysis documentation | Documented |
| Source-to-database ID reconciliation | Pending full verification |
| SQL-to-DAX reconciliation | Pending |
| Formal regression testing | Pending |
| Business benefit measurement | Pending |
| Portable deployment | Pending |

---

## Limitations

- The current database is hosted locally.
- Pipeline execution depends on machine, network and database availability.
- Power BI uses Import mode and requires manual refresh.
- Dataset coverage depends on Cricsheet.
- Match outcomes and dismissal events are not retained in the current schema.
- Detailed extras classifications and reliable legal-ball indicators are unavailable.
- Player workload differences may influence performance comparisons.
- Additional innings and shortened matches require consideration during analysis.
- Proposed time and manual-effort savings have not been independently measured.

The current implementation therefore does not claim to calculate official batting averages, strike rates, wickets, bowling economy rates or team win rates.

Recorded delivery counts should not be confused with legal-ball counts, and zero-run rate should not be represented as an official dot-ball percentage without further validation.

---

## Future Enhancements

- Expand the database schema to support official cricket performance metrics.
- Retain match outcomes, dismissals and detailed extras.
- Extend player-performance reporting.
- Automate SQL-to-Power BI reconciliation.
- Introduce automated regression tests.
- Implement missed-run detection and failure notifications.
- Establish measured manual-processing and automated-processing baselines.
- Improve deployment portability.
- Introduce configurable database and directory settings.
- Evaluate gateway-based automated Power BI refresh.

---

## Skills Demonstrated

| Discipline | Demonstrated Capabilities |
|---|---|
| Business Analysis | Requirements, business cases, process mapping, gap analysis, prioritisation and traceability |
| Data Analytics | Exploratory analysis, KPI definitions, trend analysis and interpretation |
| SQL | Advanced querying, joins, CTEs, window functions, statistical analysis and views |
| Data Engineering | Python ETL, incremental loading, relational storage and automation |
| Business Intelligence | Power BI reporting, DAX-driven calculations, dynamic filtering and visualisation |
| Data Quality | Integrity checks, reconciliation, duplicate investigation and business-rule validation |
| Technical Documentation | Architecture, data dictionaries, operational procedures and testing |
| Security | Secure credential retrieval and exclusion of sensitive files |

---

## Data Source

[Cricsheet](https://cricsheet.org/downloads/)

Men's T20 International cricket JSON dataset.

The source data remains subject to its applicable usage terms. Raw datasets are excluded from this repository.

---

## Author

**Sudin Giri**

Information Technology Graduate | Microsoft Certified Power BI Data Analyst (PL-300)

Interests: Data Analytics, Business Analysis, Business Intelligence and Data Automation.

- [LinkedIn](https://linkedin.com/in/sudin-giri-995a84226)
- [GitHub](https://github.com/SudinG4)

---

*This independent portfolio project demonstrates the integration of Business Analysis, Python automation, relational databases, SQL analytics and Power BI reporting. Business stakeholders and organisational requirements are simulated. Technical functionality is supported by actual project source code and dashboard evidence, with outstanding validation transparently documented.*
