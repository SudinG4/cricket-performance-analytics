-- ============================================================================
-- T20 CRICKET PERFORMANCE INTELLIGENCE
-- 07 | POWER BI REPORTING VIEWS
-- Database: cricket_analysis (MariaDB)
--
-- Reusable match, innings and delivery-level reporting views for Power BI.
-- Views use source tables without copying the underlying records.
-- Depends on vw_matches_clean from Section 03.
-- Recorded deliveries are not necessarily legal balls; match results and
-- dismissals are not represented in the current schema.
-- ============================================================================

USE cricket_analysis;

-- ---------------------------------------------------------------------------
-- 7.1 | MATCH REPORTING VIEW
-- Match attributes and standardised venues.
-- ---------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_reporting_matches AS
SELECT
    match_id,
    match_date,
    YEAR(match_date) AS match_year,
    MONTH(match_date) AS match_month,
    MONTHNAME(match_date) AS match_month_name,
    team1,
    team2,
    original_venue,
    standardised_venue
FROM vw_matches_clean;


-- ---------------------------------------------------------------------------
-- 7.2 | INNINGS REPORTING VIEW
-- One row per match innings, including runs, extras and delivery counts.
-- innings_key links the innings and delivery-level reporting views.
-- ---------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_reporting_innings AS
SELECT
    i.match_id,
    i.innings_number,
    CONCAT(i.match_id, ':', i.innings_number) AS innings_key,
    m.match_date,
    m.match_year,
    i.batting_team,
    m.standardised_venue,
    COUNT(d.delivery_number) AS recorded_deliveries,
    COUNT(DISTINCT d.over_number) AS recorded_overs,
    SUM(d.batter_runs) AS batter_runs,
    SUM(d.extras) AS extras,
    SUM(d.total_runs) AS team_innings_runs
FROM innings i
INNER JOIN vw_reporting_matches m
    ON i.match_id = m.match_id
LEFT JOIN deliveries d
    ON i.match_id = d.match_id
   AND i.innings_number = d.innings_number
GROUP BY
    i.match_id,
    i.innings_number,
    m.match_date,
    m.match_year,
    i.batting_team,
    m.standardised_venue;


-- ---------------------------------------------------------------------------
-- 7.3 | DELIVERY DETAIL VIEW
-- Recorded deliveries with match context and scoring-phase labels.
-- Four- and six-run indicators reflect batter_runs values.
-- ---------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_reporting_deliveries AS
SELECT
    d.match_id,
    d.innings_number,
    CONCAT(d.match_id, ':', d.innings_number) AS innings_key,
    d.over_number,
    d.delivery_number,
    m.match_date,
    m.match_year,
    i.batting_team,
    m.standardised_venue,
    d.batter,
    d.bowler,
    d.batter_runs,
    d.extras,
    d.total_runs,
    CASE WHEN d.batter_runs = 4 THEN 1 ELSE 0 END AS four_run_delivery,
    CASE WHEN d.batter_runs = 6 THEN 1 ELSE 0 END AS six_run_delivery,
    CASE
        WHEN d.innings_number > 2 THEN 'Additional innings'
        WHEN d.over_number BETWEEN 0 AND 5 THEN 'Powerplay (0-5)'
        WHEN d.over_number BETWEEN 6 AND 14 THEN 'Middle (6-14)'
        WHEN d.over_number BETWEEN 15 AND 19 THEN 'Death (15-19)'
        ELSE 'Other overs'
    END AS over_phase,
    CASE
        WHEN d.innings_number > 2 THEN 4
        WHEN d.over_number BETWEEN 0 AND 5 THEN 1
        WHEN d.over_number BETWEEN 6 AND 14 THEN 2
        WHEN d.over_number BETWEEN 15 AND 19 THEN 3
        ELSE 5
    END AS over_phase_sort
FROM deliveries d
INNER JOIN innings i
    ON d.match_id = i.match_id
   AND d.innings_number = i.innings_number
INNER JOIN vw_reporting_matches m
    ON d.match_id = m.match_id;


-- ---------------------------------------------------------------------------
-- 7.4 | BATTER INNINGS VIEW
-- One row per batter and innings, with run and delivery totals.
-- ---------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_reporting_batter_innings AS
SELECT
    d.match_id,
    d.innings_number,
    CONCAT(d.match_id, ':', d.innings_number) AS innings_key,
    m.match_date,
    m.match_year,
    i.batting_team,
    d.batter,
    COUNT(*) AS recorded_deliveries_faced,
    SUM(d.batter_runs) AS innings_runs,
    SUM(CASE WHEN d.batter_runs = 4 THEN 1 ELSE 0 END) AS four_run_deliveries,
    SUM(CASE WHEN d.batter_runs = 6 THEN 1 ELSE 0 END) AS six_run_deliveries
FROM deliveries d
INNER JOIN innings i
    ON d.match_id = i.match_id
   AND d.innings_number = i.innings_number
INNER JOIN vw_reporting_matches m
    ON d.match_id = m.match_id
GROUP BY
    d.match_id,
    d.innings_number,
    m.match_date,
    m.match_year,
    i.batting_team,
    d.batter;


-- ---------------------------------------------------------------------------
-- 7.5 | BOWLER INNINGS VIEW
-- One row per bowler and innings, with runs per recorded delivery.
-- Totals include extras and differ from official runs conceded.
-- ---------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_reporting_bowler_innings AS
SELECT
    d.match_id,
    d.innings_number,
    CONCAT(d.match_id, ':', d.innings_number) AS innings_key,
    m.match_date,
    m.match_year,
    i.batting_team,
    d.bowler,
    COUNT(*) AS recorded_deliveries,
    SUM(d.total_runs) AS total_runs_on_deliveries,
    ROUND(SUM(d.total_runs) / NULLIF(COUNT(*), 0), 2) AS runs_per_delivery
FROM deliveries d
INNER JOIN innings i
    ON d.match_id = i.match_id
   AND d.innings_number = i.innings_number
INNER JOIN vw_reporting_matches m
    ON d.match_id = m.match_id
GROUP BY
    d.match_id,
    d.innings_number,
    m.match_date,
    m.match_year,
    i.batting_team,
    d.bowler;


-- ---------------------------------------------------------------------------
-- 7.6 | TEAM PARTICIPATION BY YEAR
-- Match appearances from both team positions, summarised annually.
-- ---------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_reporting_team_appearances AS
SELECT
    match_id,
    match_year,
    team1 AS team_name
FROM vw_reporting_matches

UNION ALL

SELECT
    match_id,
    match_year,
    team2 AS team_name
FROM vw_reporting_matches;

CREATE OR REPLACE VIEW vw_reporting_team_year AS
SELECT
    match_year,
    team_name,
    COUNT(*) AS matches_played
FROM vw_reporting_team_appearances
GROUP BY match_year, team_name;


-- ---------------------------------------------------------------------------
-- 7.7 | VENUE ACTIVITY
-- Match counts and recorded date ranges by standardised venue.
-- ---------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_reporting_venue_activity AS
SELECT
    standardised_venue AS venue,
    COUNT(*) AS total_matches,
    MIN(match_date) AS first_recorded_match,
    MAX(match_date) AS latest_recorded_match
FROM vw_reporting_matches
GROUP BY standardised_venue;


-- ---------------------------------------------------------------------------
-- 7.8 | SCORING PHASES BY YEAR
-- Yearly scoring intensity by over-number phase.
-- ---------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_reporting_phase_year AS
SELECT
    match_year,
    over_phase,
    over_phase_sort,
    COUNT(*) AS recorded_deliveries,
    SUM(total_runs) AS total_runs,
    ROUND(SUM(total_runs) / NULLIF(COUNT(*), 0), 2) AS runs_per_delivery
FROM vw_reporting_deliveries
GROUP BY match_year, over_phase, over_phase_sort;


-- ============================================================================
-- PART B | VALIDATION CHECKS
-- Source and reporting view row counts, run totals and uniqueness checks.
-- ============================================================================

-- 7.9 | Match, innings and delivery row counts
SELECT
    'matches' AS dataset,
    (SELECT COUNT(*) FROM matches) AS source_rows,
    (SELECT COUNT(*) FROM vw_reporting_matches) AS reporting_rows
UNION ALL
SELECT
    'innings',
    (SELECT COUNT(*) FROM innings),
    (SELECT COUNT(*) FROM vw_reporting_innings)
UNION ALL
SELECT
    'deliveries',
    (SELECT COUNT(*) FROM deliveries),
    (SELECT COUNT(*) FROM vw_reporting_deliveries);

-- 7.10 | Source and reporting run totals
SELECT
    (SELECT SUM(total_runs) FROM deliveries) AS source_total_runs,
    (SELECT SUM(total_runs) FROM vw_reporting_deliveries) AS reporting_total_runs;

-- 7.11 | Duplicate match-innings keys
SELECT match_id, innings_number, COUNT(*) AS row_count
FROM vw_reporting_innings
GROUP BY match_id, innings_number
HAVING COUNT(*) > 1;

-- 7.12 | Reporting view samples
SELECT * FROM vw_reporting_matches LIMIT 10;
SELECT * FROM vw_reporting_innings LIMIT 10;
SELECT * FROM vw_reporting_batter_innings LIMIT 10;
SELECT * FROM vw_reporting_bowler_innings LIMIT 10;
SELECT * FROM vw_reporting_team_appearances LIMIT 10;
SELECT * FROM vw_reporting_team_year LIMIT 10;
SELECT * FROM vw_reporting_venue_activity LIMIT 10;
SELECT * FROM vw_reporting_phase_year LIMIT 10;

-- ============================================================================
-- REPORTING GRAIN
-- Matches: one row per match_id.
-- Innings: one row per innings_key.
-- Deliveries: one row per match, innings, over and delivery number.
-- Player innings: one row per player within a match innings.
-- Team appearances: one row per team position in each match.
-- ============================================================================
