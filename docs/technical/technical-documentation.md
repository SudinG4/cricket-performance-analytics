# Technical Documentation | TD-001 | v1.1

**Author:** Sudin Giri  
**Project:** T20 International Cricket Analytics & Performance Intelligence  
**Last updated:** 2 December 2026  
**Status:** Source-code reviewed; runtime validation ongoing.

## 1. Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data extraction, transformation and loading |
| Requests | Downloading source datasets |
| PyMySQL | Python-to-MariaDB connectivity |
| MariaDB | Relational database management |
| XAMPP | Local database hosting |
| Beekeeper Studio | SQL development and validation |
| SHA-256 | File-level change detection |
| macOS Keychain | Secure database password storage |
| macOS launchd | Scheduled pipeline execution |
| Zsh | Pipeline orchestration and execution monitoring |
| Power BI Desktop | Data modelling and interactive reporting |
| GitHub | Source control and portfolio documentation |

## 2. System Architecture

```mermaid
flowchart TD
    A[Cricsheet T20I JSON Archive] --> B[Python Data Extraction]
    S[macOS launchd] --> T[Shell Orchestration]
    T --> B
    B --> C[Local JSON Storage]
    C --> D[SHA-256 Change Detection]
    D --> E{New or Modified File?}
    E -->|Yes| F[Transform and Synchronise]
    E -->|No| G[Skip Unchanged Match]
    F --> H[(MariaDB)]
    H --> I[SQL Data Quality Checks]
    H --> J[SQL Reporting Views]
    J --> K[Power BI Import Model]
    T --> L[Timestamped Execution Logs]
    T --> M[CSV Execution History]
```

### Data Source

- Provider: Cricsheet
- Dataset: Men's T20 International matches
- Format: JSON compressed archive
- Source: https://cricsheet.org/downloads/
- Initial match count: 3,649
- Initial delivery count: 820,658
- Latest reported match count: 3,657 (30 November 2026)

Historical counts represent project observations and may change as the source dataset grows.

## 3. Relational Database Design

Database: `cricket_analysis`

```mermaid
erDiagram
    MATCHES ||--o{ INNINGS : contains
    INNINGS ||--o{ DELIVERIES : contains
    MATCHES ||--o| MATCH_SYNC : logically_tracks
```

### Core Tables

| Table | Grain | Primary Key |
|---|---|---|
| matches | One record per match | match_id |
| innings | One record per innings | match_id, innings_number |
| deliveries | One record per recorded delivery | match_id, innings_number, over_number, delivery_number |
| match_sync | One synchronisation record per match | match_id |

### Supporting Table

`venue_mapping` stores reviewed venue aliases and standardised reporting names without modifying original source venue values.

### Referential Integrity

The supplied schema defines:

- A foreign key from innings to matches.
- A composite foreign key from deliveries to innings.
- Primary keys that enforce uniqueness at each table's defined grain.
- InnoDB storage supporting transactional operations.

The match_sync relationship is logical rather than enforced through a foreign key.

See [Data Dictionary](data-dictionary.xlsx) and [Database Schema](../../sql/schema.sql).

## 4. Python ETL Pipeline

### Script Responsibilities

| Script | Responsibility |
|---|---|
| fetch_cricket.py | Download archive, identify changed local files and trigger database synchronisation |
| load_deliveries.py | Synchronise matches, innings, deliveries and file hashes |
| load_matches.py | Original standalone match loader |
| load_innings.py | Original standalone innings loader |

The standalone match and innings loaders represent earlier development stages and are not required for the current automated execution flow.

### Execution Sequence

```text
run_cricket.sh
    |
    +-- fetch_cricket.py
            |
            +-- Download Cricsheet archive
            +-- Extract new or modified JSON files
            +-- Execute load_deliveries.py
                    |
                    +-- Calculate SHA-256 fingerprints
                    +-- Compare stored hashes
                    +-- Synchronise changed records
                    +-- Commit successful transactions
```

### Incremental Processing

For each JSON match file:

1. Obtain the match identifier from its filename.
2. Calculate its SHA-256 fingerprint.
3. Compare the fingerprint against match_sync.
4. Skip the match when its fingerprint is unchanged.
5. Insert or update match attributes.
6. Delete existing child deliveries and innings for changed matches.
7. Rebuild innings and delivery records from the updated source.
8. Save the successful fingerprint.
9. Commit the transaction.

When a database-processing exception occurs, the transaction is rolled back and the exception is raised.

Transaction behaviour is implemented in the supplied code. Formal changed-file and failure-recovery tests remain necessary.

## 5. Automation and Monitoring

The pipeline uses macOS launchd to schedule execution through a shell orchestration script.

### Implemented Monitoring Features

The supplied run_cricket.sh implements:

- Timestamped execution start and finish messages.
- Up to three attempts for eligible network failures.
- Increasing retry delays.
- Exit-code and completion-message validation.
- Standard output and error capture.
- New, updated and unchanged file counts.
- CSV execution history.
- Success and failure exit statuses.

Retries are restricted to recognised network failures before database synchronisation begins.

### Execution History

The pipeline-history.csv file records:

| Field | Description |
|---|---|
| started | Pipeline start timestamp |
| finished | Pipeline completion timestamp |
| status | SUCCESS or FAILED |
| attempts | Number of execution attempts |
| new | Newly extracted JSON files |
| updated | Modified JSON files |
| unchanged | Unchanged JSON files |
| reason | Failure classification or NONE |

These file counts describe extraction activity and should not be interpreted automatically as committed database row counts.

The execution-history mechanism is implemented in the shell script. Actual scheduled execution, missed-run detection and failure recovery require separate runtime verification.

## 6. Credential Management

Database passwords are not hardcoded in the supplied Python scripts.

The automated loader retrieves its database password from macOS Keychain using the security command.

- Database host: localhost
- Port: 3306
- Database: cricket_analysis
- Pipeline account: cricket_pipeline

Earlier standalone loaders use getpass() for interactive password entry.

Credentials, sensitive environment files, private network details and local configuration should not be committed to GitHub.

## 7. SQL Analytics Layer

| Script | Purpose |
|---|---|
| 01_database_overview.sql | Dataset volume and coverage |
| 02_data_quality.sql | Completeness, integrity and consistency checks |
| 03_match_analysis.sql | Match trends, participation and venue analysis |
| 04_batting_analysis.sql | Individual batting contributions |
| 05_bowling_analysis.sql | Bowling workload and scoring analysis |
| 06_advanced_analysis.sql | Team trends, scoring phases and statistical outliers |
| 07_reporting__views.sql | Reusable reporting views |
| venue_standardisation.sql | Venue alias management |
| schema.sql | Database creation and relational constraints |

### SQL Techniques Demonstrated

- Inner and outer joins
- Composite-key joins
- Common table expressions
- Recursive CTEs
- Window functions
- DENSE_RANK and LAG
- Conditional aggregation
- Subqueries
- UNION ALL
- Database views
- Standard deviation
- Z-score analysis
- NULL and duplicate checks

### Reporting Views

The SQL reporting layer defines nine reusable views:

| View | Purpose |
|---|---|
| vw_reporting_matches | Match attributes and standardised venues |
| vw_reporting_innings | Innings-level totals |
| vw_reporting_deliveries | Detailed delivery records |
| vw_reporting_batter_innings | Batter-level innings summaries |
| vw_reporting_bowler_innings | Bowler-level innings summaries |
| vw_reporting_team_appearances | Team participation records |
| vw_reporting_team_year | Annual team participation |
| vw_reporting_venue_activity | Venue activity summaries |
| vw_reporting_phase_year | Annual scoring-phase analysis |

The supporting vw_matches_clean view provides standardised venue names.

## 8. Power BI Reporting

Power BI Desktop runs on Windows and accesses the MariaDB database hosted on macOS.

The report uses Import mode.

### Refresh Process

1. Ensure MariaDB is running.
2. Ensure Windows can reach the database host.
3. Open the Power BI report.
4. Select Refresh.
5. Verify refreshed record counts and KPI calculations.

SQL reporting views reflect underlying database changes when queried. Power BI imported data remains a snapshot until refreshed.

Automated Power BI Service refresh is outside the current project scope.

## 9. Data Quality and Validation

Historical SQL checks include:

- Match and innings coverage.
- Innings and delivery coverage.
- Missing match attributes.
- Missing batter and bowler values.
- Potential business duplicates.
- Invalid run arithmetic.
- Missing delivery sequence numbers.
- Match synchronisation coverage.
- SHA-256 fingerprint format.
- Source-to-reporting-view row counts.
- Source-to-reporting-view run totals.

Earlier checks identified 56 groups of potentially repeated match details. These are investigation candidates rather than confirmed duplicate matches.

Multiple innings may represent additional innings or Super Overs and must not be removed automatically.

See [Testing and Validation](../testing/testing-and-validation.xlsx).

## 10. Environment Setup

### Prerequisites

- Python 3
- MariaDB
- Beekeeper Studio or another SQL client
- Power BI Desktop on Windows
- macOS for the supplied scheduling and Keychain implementation

Python packages used by the current pipeline:

```bash
pip install requests pymysql
```

### Database Setup Order

1. Execute sql/schema.sql.
2. Configure the pipeline database account and credentials.
3. Run the Python extraction and synchronisation pipeline.
4. Execute sql/venue_standardisation.sql.
5. Execute sql/07_reporting__views.sql.
6. Run the SQL validation scripts.
7. Configure or refresh the Power BI report.

Section 03 also contains venue-standardisation setup logic. Running both setup sections is redundant but designed to update existing mappings rather than create duplicates.

### Repository Structure

```text
cricket-performance-analytics/
├── automation/
├── data-model/
├── docs/
├── player-performance/
├── power-bi/
├── python/
├── screenshots/
├── sql/
├── .gitignore
└── README.md
```

### Original Working Environment

The original local pipeline operates from:

```text
~/cricket-analysis/
```

The public GitHub repository separates Python and automation scripts into dedicated folders for readability.

The supplied shell script and Python data paths reflect the original working environment. To execute directly from the reorganised repository, these paths must be adapted or the original working layout reproduced.

The repository should not be treated as a fully portable one-command deployment until this setup has been tested.

## 11. Operational Monitoring

Run the following commands from the original working environment:

```bash
launchctl list | grep cricket

launchctl print gui/$(id -u)/com.cricket.pipeline

tail -n 30 pipeline.log

tail -n 10 pipeline-history.csv
```

See [Scheduling Notes](../../automation/SCHEDULING_NOTES.md) for schedule configuration guidance.

The precise active scheduling interval should be confirmed from the installed launchd configuration.

### Database Validation

```sql
SELECT COUNT(*) AS total_matches
FROM cricket_analysis.matches;

SELECT COUNT(*) AS total_deliveries
FROM cricket_analysis.deliveries;

SELECT COUNT(DISTINCT match_id) AS covered_matches
FROM cricket_analysis.deliveries;

SELECT DATE(last_processed) AS processing_date,
       COUNT(*) AS tracked_matches
FROM cricket_analysis.match_sync
GROUP BY DATE(last_processed)
ORDER BY processing_date DESC;
```

The match_sync timestamp describes the latest tracking-record update for each match, not the complete pipeline execution history.

## 12. Known Limitations

- Local database and machine availability dependencies.
- macOS-specific automation and credential management.
- Manual Power BI Import refresh.
- No real-time cricket feed.
- Match outcomes are not stored in the current schema.
- Dismissal details are not stored.
- Detailed extra types and reliable legal-ball indicators are unavailable.
- Official batting averages, strike rates, wickets, bowling economy and team win rates cannot be reliably calculated from the current relational schema.
- Source-ID reconciliation and formal regression testing remain incomplete.
- Some historical analytical queries include additional innings, while reporting views separate them in scoring-phase analysis.
- Automated missed-run detection and portable deployment remain future improvements.

## 13. Future Enhancements

- Expand the schema to support official cricket performance metrics.
- Introduce reusable environment-based configuration.
- Make repository execution paths portable.
- Add automated source-to-database reconciliation.
- Introduce automated regression tests.
- Implement missed-run detection and failure notifications.
- Evaluate Power BI Service gateway-based refresh.
- Establish measured processing-time and manual-effort baselines.

## 14. Related Documentation

- [Project Charter](../business-analysis/project-charter.md)
- [Business Case](../business-analysis/business-case.md)
- [Business Requirements](../business-analysis/business-requirements.md)
- [Process Analysis](../business-analysis/process-analysis.md)
- [Requirements Traceability](../business-analysis/requirements-traceability.xlsx)
- [Data Dictionary](data-dictionary.xlsx)
- [Testing and Validation](../testing/testing-and-validation.xlsx)
- [Reporting and Insights](../../power-bi/reporting-and-insights.md)

---

*Independent portfolio project. Business scenarios and stakeholder requirements are simulated. Technical implementation is based on actual project source code. Proposed benefits and acceptance criteria are not represented as independently verified results.*
