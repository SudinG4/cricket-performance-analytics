-- ============================================================================
-- T20 CRICKET PERFORMANCE INTELLIGENCE
-- 03 | MATCH ANALYSIS + VENUE STANDARDISATION
-- Database: cricket_analysis (MariaDB)
--
-- Match activity, yearly trends, team participation and venue reporting.
-- Approved venue aliases are maintained separately from source records.
-- The reporting view includes new matches when the source table changes.
-- ============================================================================

USE cricket_analysis;

-- ============================================================================
-- PART A | VENUE STANDARDISATION
-- ============================================================================

-- Venue aliases stored separately from original Cricsheet names.
CREATE TABLE IF NOT EXISTS venue_mapping (
    source_venue VARCHAR(200) PRIMARY KEY,
    canonical_venue VARCHAR(200) NOT NULL,
    verified BOOLEAN NOT NULL DEFAULT FALSE
);

-- Approved venue aliases; repeat executions update existing mapping rows.
INSERT INTO venue_mapping (source_venue, canonical_venue, verified)
VALUES
    ('M Chinnaswamy Stadium, Bangalore',
     'M Chinnaswamy Stadium, Bengaluru', TRUE),
    ('M Chinnaswamy Stadium, Bengaluru',
     'M Chinnaswamy Stadium, Bengaluru', TRUE),
    ('St George''s Park, Port Elizabeth',
     'St George''s Park, Gqeberha', TRUE),
    ('St George''s Park, Gqeberha',
     'St George''s Park, Gqeberha', TRUE),
    ('Zahur Ahmed Chowdhury Stadium, Chittagong',
     'Zahur Ahmed Chowdhury Stadium, Chattogram', TRUE),
    ('Zahur Ahmed Chowdhury Stadium, Chattogram',
     'Zahur Ahmed Chowdhury Stadium, Chattogram', TRUE)
ON DUPLICATE KEY UPDATE
    canonical_venue = VALUES(canonical_venue),
    verified = VALUES(verified);

-- Original and standardised names are retained side by side.
CREATE OR REPLACE VIEW vw_matches_clean AS
SELECT
    m.match_id,
    m.match_date,
    m.team1,
    m.team2,
    m.venue AS original_venue,
    COALESCE(vm.canonical_venue, m.venue) AS standardised_venue
FROM matches AS m
LEFT JOIN venue_mapping AS vm
    ON m.venue = vm.source_venue
   AND vm.verified = TRUE;

-- Matches affected by venue alias mapping.
SELECT
    original_venue,
    standardised_venue,
    COUNT(*) AS affected_matches
FROM vw_matches_clean
WHERE original_venue <> standardised_venue
GROUP BY original_venue, standardised_venue
ORDER BY standardised_venue, original_venue;

-- Match totals under the approved reporting names.
SELECT
    standardised_venue,
    COUNT(*) AS total_matches
FROM vw_matches_clean
WHERE standardised_venue IN (
    'M Chinnaswamy Stadium, Bengaluru',
    'St George''s Park, Gqeberha',
    'Zahur Ahmed Chowdhury Stadium, Chattogram'
)
GROUP BY standardised_venue
ORDER BY total_matches DESC;

-- Initial venue review: 10, 5 and 23 recorded matches, respectively.


-- ============================================================================
-- PART B | MATCH ANALYSIS
-- ============================================================================

-- ---------------------------------------------------------------------------
-- 3.1 | ANNUAL MATCH ACTIVITY
-- Annual match counts using recorded match dates.
-- ---------------------------------------------------------------------------
SELECT
    YEAR(match_date) AS match_year,
    COUNT(*) AS total_matches
FROM matches
GROUP BY YEAR(match_date)
ORDER BY match_year ASC;

-- Note: The earliest and latest years may have incomplete coverage.
-- Annual counts describe the records in this dataset, not every T20 played.


-- ---------------------------------------------------------------------------
-- 3.2 | MOST ACTIVE TEAMS
-- Match appearances from team1 and team2 combined.
-- ---------------------------------------------------------------------------
WITH team_counts AS (
    SELECT team1 AS team_name, COUNT(*) AS appearances
    FROM matches
    GROUP BY team1

    UNION ALL

    SELECT team2 AS team_name, COUNT(*) AS appearances
    FROM matches
    GROUP BY team2
)
SELECT
    team_name,
    SUM(appearances) AS matches_played
FROM team_counts
GROUP BY team_name
ORDER BY matches_played DESC, team_name ASC
LIMIT 10;



-- ---------------------------------------------------------------------------
-- 3.3 | BUSIEST VENUES
-- Venue counts use approved aliases from vw_matches_clean.
-- ---------------------------------------------------------------------------
SELECT
    standardised_venue AS venue,
    COUNT(*) AS total_matches
FROM vw_matches_clean
GROUP BY standardised_venue
ORDER BY total_matches DESC, venue ASC
LIMIT 10;

-- Earlier ranking using raw venue text (before applying aliases):
-- Gahanga International Cricket Stadium: 124
-- Al Amerat Cricket Ground Oman Cricket (Ministry Turf 1): 108
-- Dubai International Cricket Stadium: 95
-- Bayuemas Oval, Kuala Lumpur: 88
-- Udayana Cricket Ground, Bali: 80
-- Historical dataset snapshot, before venue alias mapping.


-- ---------------------------------------------------------------------------
-- 3.4 | YEAR-OVER-YEAR MATCH ACTIVITY
-- Annual match volume compared with the previous recorded year.
-- ---------------------------------------------------------------------------

WITH tabul AS (
    SELECT
        YEAR(match_date) AS played_year,
        COUNT(*) AS total_matches,
        LAG(COUNT(*)) OVER (
            ORDER BY YEAR(match_date) ASC
        ) AS previous_year_matches
    FROM matches
    GROUP BY YEAR(match_date)
)

SELECT
    played_year,
    total_matches,
    previous_year_matches,
    total_matches - previous_year_matches AS change_in_matches,
    ROUND(
        (total_matches - previous_year_matches) * 100.0
        / NULLIF(previous_year_matches, 0),
        2
    ) AS pct_change
FROM tabul
ORDER BY played_year ASC;

-- LAG compares the previous recorded year; a gap in dataset years would
-- mean it is not necessarily the immediately preceding calendar year.


-- ---------------------------------------------------------------------------
-- 3.5 | SEASONAL MATCH ACTIVITY
-- Match distribution by calendar month across available records.
-- ---------------------------------------------------------------------------

SELECT month(match_date) as match_month, COUNT(*) as total_matches, monthname(match_date) as match_month_name
FROM matches
group by month(match_date)
order by 2 desc;


-- ---------------------------------------------------------------------------
-- 3.6 | TEAM ACTIVITY BY YEAR
-- Annual appearances across both team columns, with calendar-year comparisons.
-- ---------------------------------------------------------------------------

WITH cte AS (
    SELECT team1 AS team_name, COUNT(*) AS appearances,YEAR(match_date) as year_ap
    FROM matches
    GROUP BY team1, YEAR(match_date)

    UNION ALL

    SELECT team2 AS team_name, COUNT(*) AS appearances,YEAR(match_date) as year_ap
    FROM matches
    GROUP BY team2, YEAR(match_date)
), abc as (
SELECT team_name, year_ap, SUM(appearances) as total_appearances,
  CASE
    WHEN year_ap - LAG(year_ap) OVER (PARTITION BY team_name ORDER BY year_ap ASC) = 1
    THEN LAG(SUM(appearances)) OVER (PARTITION BY team_name ORDER BY year_ap ASC)
    ELSE NULL
  END as prev_yr
FROM cte
GROUP BY team_name, year_ap
  )
SELECT team_name, year_ap, total_appearances, prev_yr,
   (total_appearances - prev_yr ) as change_yr,
 ROUND((total_appearances - prev_yr ) * 100  / NULLIF(prev_yr, 0), 2) as pct_change
FROM abc
ORDER BY year_ap ASC, total_appearances DESC, team_name ASC;

-- year has no recorded matches for a team, prev_yr and changes remain NULL.
