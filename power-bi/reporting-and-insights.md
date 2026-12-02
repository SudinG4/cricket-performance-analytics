# Reporting and Insights | RI-001 | v1.2

**Author:** Sudin Giri  
**Project:** T20 International Cricket Analytics & Performance Intelligence  
**Last Updated:** 2 December 2026  
**Status:** Dashboard functionality reviewed; SQL-to-DAX reconciliation pending.

---

## 1. Reporting Purpose

The reporting solution transforms historical men's T20 International cricket data into interactive performance intelligence.

The intended users are simulated cricket performance analysts and management stakeholders seeking to understand:

- Historical team participation.
- Changes in scoring output.
- Individual batting contributions.
- Bowling performance indicators.
- Year-over-year performance trends.

The reporting requirements represent an independent portfolio scenario rather than an actual commissioned business solution.

## 2. Reporting Architecture

```mermaid
flowchart LR
    A[(MariaDB)] --> B[SQL Reporting Views]
    B --> C[Power BI Import Model]
    C --> D[DAX Measures]
    D --> E[Team Performance Dashboard]
    D --> F[Player Performance Analysis]
```

The SQL reporting layer provides reusable datasets at match, innings, delivery and player-performance grains.

Power BI uses imported data, which requires refreshing after the underlying database changes.

## 3. Team Performance Dashboard

The Team Performance dashboard allows users to explore historical cricket activity for a selected national team.

### Interactive Features

- Dynamic team selection.
- Single-year and multiple-year selection.
- Dynamic selected-year display.
- Context-sensitive KPI cards.
- Previous-year percentage comparisons.
- Conditional formatting for increases and decreases.
- Latest recorded match within the selected context.
- Historical match participation trends.
- Historical team scoring trends.
- Top five batters by runs.
- Top five bowlers by zero-run rate.

Historical trend charts retain the broader historical context while selected-period KPI cards and player rankings respond to selected years, as observed in the dashboard screenshots.

When multiple years are selected, previous-year comparison cards display "Select one year" instead of presenting an ambiguous comparison.

## 4. KPI Definitions

| KPI | Business Definition |
|---|---|
| Matches Played | Distinct recorded matches involving the selected team |
| Total Runs Scored | Recorded team innings runs, including extras, subject to measure validation |
| Batting Innings Played | Number of recorded batting innings for the selected team |
| Latest Match | Most recent recorded match within the selected context |
| Previous-Year Value | Corresponding metric for the preceding calendar year |
| Year-over-Year Change | Percentage difference between selected-year and previous-year values |
| Batter Runs | Runs credited to an individual batter, excluding extras |
| Recorded Deliveries | Number of delivery records, not necessarily legal balls |
| Zero-Run Rate | Intended proportion of recorded deliveries with zero total runs; exact DAX definition requires verification |
| Runs per Recorded Delivery | Total recorded runs divided by delivery records |

### Year-over-Year Calculation

```text
YoY Change (%) =
(Current Year Value - Previous Year Value)
÷ Previous Year Value × 100
```

Previous-year comparisons should not be displayed when multiple years are selected or when the comparison denominator is unavailable or zero.

An increase in match activity or aggregate runs does not necessarily indicate improved competitive performance.

---

## 5. Dashboard Evidence and Analytical Insights

### 5.1 Nepal — 2022

![Nepal Team Performance 2022](../screenshots/team-performance/team_performance.png)

| Metric | Displayed Value |
|---|---:|
| Matches Played | 17 |
| Previous-Year Matches | 5 |
| Match Activity Change | +240.0% |
| Total Runs Scored | 2,484 |
| Previous-Year Runs | 915 |
| Runs Change | +171.5% |
| Batting Innings Played | 17 |
| Leading Batter | DS Airee |
| Leading Batter Runs | 623 |
| Leading Displayed Bowler | Karan KC |
| Zero-Run Rate | 49.73% |
| Latest Recorded Match | Nepal vs Kenya — 30 August 2022 |

**Observation:** Nepal's recorded match participation increased substantially compared with 2021, accompanied by an increase in aggregate scoring output.

**Interpretation:** Greater match participation provided more scoring opportunities. Aggregate runs alone do not establish improved batting efficiency.

**Analytical Opportunity:** Compare average runs per recorded innings across both years to distinguish changes in scoring output from changes in match participation.

### 5.2 Australia — 2023

![Australia Team Performance 2023](../screenshots/team-performance/team_perfomanceaus.png)

| Metric | Displayed Value |
|---|---:|
| Matches Played | 8 |
| Previous-Year Matches | 20 |
| Match Activity Change | -60.0% |
| Total Runs Scored | 1,517 |
| Previous-Year Runs | 3,001 |
| Runs Change | -49.5% |
| Batting Innings Played | 8 |
| Leading Batter | TM Head |
| Leading Batter Runs | 209 |
| Leading Displayed Bowler | JP Behrendorff |
| Zero-Run Rate | 40.98% |
| Latest Recorded Match | India vs Australia — 3 December 2023 |

**Observation:** Australia's recorded match participation and aggregate scoring output decreased compared with 2022.

**Interpretation:** The decrease in aggregate runs should be considered alongside reduced match participation. It does not independently demonstrate weaker batting performance.

**Analytical Opportunity:** Normalise scoring output by recorded innings and compare player contributions across reporting periods.

### 5.3 Nepal — Multiple-Year Analysis (2020–2022)

![Nepal Multi-Year Performance](../screenshots/team-performance/team_performance1.png)

| Metric | Displayed Value |
|---|---:|
| Selected Years | 2020, 2021, 2022 |
| Matches Played | 24 |
| Total Runs Scored | 3,582 |
| Batting Innings Played | 24 |
| Leading Batter | DS Airee |
| Leading Batter Runs | 775 |
| Leading Displayed Bowler | Karan KC |
| Zero-Run Rate | 51.49% |

**Observation:** The dashboard aggregates team activity across multiple selected years and updates individual player rankings accordingly.

**Functional Evidence:** Previous-year comparison cards display "Select one year", demonstrating context-sensitive comparison handling.

**Analytical Opportunity:** Compare individual player contributions across different reporting periods while accounting for differences in recorded workload.

> All reported values are observations from actual dashboard screenshots. Independent SQL-to-DAX reconciliation remains pending.

---

## 6. Player Performance Analytics

The SQL analytical and reporting layers support detailed batting and bowling analysis.

### Batting Analysis

- Leading run scorers.
- Highest individual innings scores.
- Annual batting rankings.
- Four-run and six-run delivery counts.
- Average runs per recorded innings.
- Percentage contribution to team innings totals.

**Source:** [Batting Analysis SQL](../sql/04_batting_analysis.sql)

### Bowling Analysis

- Recorded delivery counts.
- Runs recorded on bowlers' deliveries.
- Runs per recorded delivery.
- Individual bowling innings comparisons.
- Annual bowling rankings.
- Batter-bowler matchups.

**Source:** [Bowling Analysis SQL](../sql/05_bowling_analysis.sql)

### Advanced Performance Analysis

- Team scoring profiles.
- Highest-scoring overs.
- Year-over-year team scoring trends.
- Scoring patterns across innings phases.
- First- and second-innings score comparisons.
- Statistical outlier detection using z-scores.

**Source:** [Advanced Analysis SQL](../sql/06_advanced_analysis.sql)

These analyses are supported by the supplied SQL implementation. Dedicated Power BI player-performance pages and their exact DAX measures require separate verification.

## 7. Semantic Model and Reporting Layer

The reporting architecture uses relational data at different levels of granularity.

| Reporting Dataset | Grain |
|---|---|
| vw_reporting_matches | One row per match |
| vw_reporting_innings | One row per match innings |
| vw_reporting_deliveries | One row per recorded delivery |
| vw_reporting_batter_innings | One row per batter per innings |
| vw_reporting_bowler_innings | One row per bowler per innings |
| vw_reporting_team_appearances | One row per team appearance |
| vw_reporting_team_year | One row per team per year |
| vw_reporting_venue_activity | One row per standardised venue |
| vw_reporting_phase_year | One row per scoring phase per year |

Composite innings identifiers support relationships between innings and delivery-level datasets.

The reporting views provide consistent analytical structures while retaining the underlying relational database.

Actual Power BI relationship cardinality, filter direction, dimension tables and DAX expressions require separate semantic-model inspection.

See [SQL Reporting Views](../sql/07_reporting__views.sql).

## 8. Data Refresh Procedure

The Python pipeline automates source-data extraction and database synchronisation. Power BI uses Import mode and therefore requires a separate refresh.

### Refresh Steps

1. Confirm successful Python pipeline execution.
2. Verify that MariaDB is running on macOS.
3. Ensure the Windows environment can access the database host.
4. Open the Power BI Desktop report.
5. Select Home > Refresh.
6. Confirm that updated records are available.
7. Reconcile selected KPI values against SQL results.

### Data Freshness

| Layer | Refresh Method |
|---|---|
| Source extraction | Scheduled Python pipeline |
| Database synchronisation | SHA-256 incremental processing |
| SQL reporting views | Reflect underlying database records when queried |
| Power BI Import model | Manual refresh |

Automated database ingestion does not automatically refresh Power BI imported data.

Automated Power BI Service refresh is outside the current project scope.

## 9. Reporting Validation

| Validation Test | Status |
|---|---|
| Team selection | Observed in screenshots |
| Single-year filtering | Observed in screenshots |
| Multiple-year filtering | Observed in screenshots |
| Dynamic selected-year display | Observed in screenshots |
| Previous-year comparison display | Observed in screenshots |
| Multi-year comparison suppression | Observed in screenshots |
| Conditional formatting | Observed in screenshots |
| Player ranking display | Observed in screenshots |
| Historical trend display | Observed in screenshots |
| SQL-to-DAX reconciliation | Pending |
| Relationship and filter-direction validation | Pending |
| Latest database refresh verification | Pending |
| Dedicated player dashboard verification | Pending |

Formal acceptance requires documented test results rather than visual observations alone.

See [Testing and Validation](../docs/testing/testing-and-validation.xlsx).

## 10. Data Limitations

The current relational schema does not retain:

- Match outcomes.
- Dismissal events.
- Detailed extras classifications.
- Reliable legal-ball indicators.

Consequently, the project does not claim to calculate official:

- Batting averages.
- Batting strike rates.
- Bowling economy rates.
- Wicket totals.
- Team win rates.

Zero-run rate should not be described as an official dot-ball percentage without validating the underlying definition.

Four-run and six-run delivery counts represent recorded run values, not necessarily confirmed boundary events.

Additional innings, shortened matches, incomplete dataset coverage and unequal player workloads may influence performance comparisons.

The latest calendar year may also represent an incomplete reporting period.

## 11. Potential Business Applications

The reporting solution demonstrates how historical sports data can support:

| Business Application | Potential Value |
|---|---|
| Team activity monitoring | Understand changes in recorded match participation |
| Scoring trend analysis | Identify changes in historical scoring output |
| Player comparisons | Explore individual batting and bowling contributions |
| Period comparisons | Monitor changes across reporting years |
| Reporting automation | Reduce repetitive data preparation |
| Performance investigation | Identify patterns requiring further analysis |

These are potential applications rather than independently measured organisational benefits.

## 12. Future Enhancements

- Extend the relational schema to include match outcomes and dismissal information.
- Retain detailed extras and legal-ball indicators.
- Develop independently validated official cricket KPIs.
- Document final DAX expressions and semantic-model relationships.
- Introduce automated SQL-to-Power BI reconciliation.
- Add workload thresholds to player rankings where appropriate.
- Verify reporting behaviour for additional innings and shortened matches.
- Evaluate automated Power BI Service refresh.
- Expand documented player-performance reporting.

## 13. Related Documentation

| Document | Purpose |
|---|---|
| [Project Charter](../docs/business-analysis/project-charter.md) | Project scope and objectives |
| [Business Case](../docs/business-analysis/business-case.md) | Business justification and proposed benefits |
| [Business Requirements](../docs/business-analysis/business-requirements.md) | Functional and non-functional requirements |
| [Process Analysis](../docs/business-analysis/process-analysis.md) | As-Is, To-Be and gap analysis |
| [Requirements Traceability](../docs/business-analysis/requirements-traceability.xlsx) | Requirements and acceptance criteria |
| [Technical Documentation](../docs/technical/technical-documentation.md) | Architecture and technical implementation |
| [Data Dictionary](../docs/technical/data-dictionary.xlsx) | Database fields and definitions |
| [Testing and Validation](../docs/testing/testing-and-validation.xlsx) | Validation evidence and outstanding tests |
| [SQL Reporting Views](../sql/07_reporting__views.sql) | Reusable reporting datasets |

---

## Author

Sudin Giri

Independent portfolio project demonstrating Business Analysis, Data Analytics, SQL, Python automation and Power BI reporting.

**Data Source:** [Cricsheet](https://cricsheet.org/downloads/)

---

*Business stakeholders and organisational requirements are simulated. Technical implementation is based on actual project source code. Dashboard observations originate from actual project screenshots. Formal acceptance, runtime verification and SQL-to-DAX reconciliation remain pending.*
