-- ============================================================================
-- T20 CRICKET PERFORMANCE INTELLIGENCE
-- 05 | BOWLING ANALYSIS
-- Database: cricket_analysis (MariaDB)
-- AUTHOR: Sudin Giri
-- This section explores bowling workload, runs recorded on deliveries,
-- innings-level performance, yearly trends and batter-bowler matchups.
-- I'll write each query, check the results in Beekeeper Studio, and document
-- findings only after validating them against the database.
--
-- Data note: deliveries includes bowler, batter, batter_runs, extras and
-- total_runs, but it does not currently include dismissal details or a
-- reliable legal-ball indicator. A recorded delivery is not necessarily a
-- legal ball. Runs on a bowler's deliveries are not the same as official
-- bowling runs conceded (e.g. byes and leg-byes cannot be separated here).
-- 
-- ============================================================================

USE cricket_analysis;

-- ---------------------------------------------------------------------------
-- TASK 5.1 | MOST ACTIVE BOWLERS
-- Question: Which 15 bowlers have the most recorded deliveries?
-- Return bowler, recorded_deliveries.
-- Count the rows in deliveries for each bowler and sort highest first.
-- ---------------------------------------------------------------------------

SELECT
    bowler,
    COUNT(*) AS recorded_deliveries
FROM deliveries
GROUP BY bowler
ORDER BY recorded_deliveries DESC, bowler ASC
LIMIT 15;


-- ---------------------------------------------------------------------------
-- TASK 5.2 | RUNS SCORED ON BOWLERS' DELIVERIES
-- Question: Which 15 bowlers have the highest total runs recorded on their
-- deliveries across the dataset?
-- Return bowler, recorded_deliveries, total_runs_on_deliveries.
-- Use total_runs, which includes extras. Do not describe this as official
-- bowling runs conceded. Sort by total_runs_on_deliveries descending.
-- ---------------------------------------------------------------------------

SELECT
    bowler,
    COUNT(*) AS recorded_deliveries,
    SUM(total_runs) AS total_runs_on_deliveries
FROM deliveries
GROUP BY bowler
ORDER BY total_runs_on_deliveries DESC, bowler ASC
LIMIT 15;


-- ---------------------------------------------------------------------------
-- TASK 5.3 | RUNS PER RECORDED DELIVERY
-- Question: Among bowlers with at least 300 recorded deliveries, who have
-- the 15 lowest average runs recorded per delivery?
-- Return bowler, recorded_deliveries, total_runs_on_deliveries,
-- runs_per_delivery (rounded to two decimal places).
-- Filter the minimum workload using HAVING. Sort lowest rate first,
-- then recorded_deliveries descending.
-- This is NOT official bowling economy (runs per six legal balls).
-- ---------------------------------------------------------------------------

SELECT
    bowler,
    COUNT(*) AS recorded_deliveries,
    SUM(total_runs) AS total_runs_on_deliveries,
    ROUND(SUM(total_runs) / NULLIF(COUNT(*), 0), 2) AS runs_per_delivery
FROM deliveries
GROUP BY bowler
HAVING COUNT(*) >= 300
ORDER BY runs_per_delivery ASC, recorded_deliveries DESC
LIMIT 15;


-- ---------------------------------------------------------------------------
-- TASK 5.4 | BEST INDIVIDUAL BOWLING INNINGS BY RUN RATE
-- Question: Which 15 bowler performances had the lowest runs per recorded
-- delivery in a single innings, among performances with at least 18
-- recorded deliveries?
-- Return match_id, innings_number, bowler, recorded_deliveries,
-- total_runs_on_deliveries, runs_per_delivery.
-- Identify a bowling innings by match_id + innings_number + bowler.
-- Sort by runs_per_delivery ascending, then recorded_deliveries descending.
-- ---------------------------------------------------------------------------

SELECT
    match_id,
    innings_number,
    bowler,
    COUNT(*) AS recorded_deliveries,
    SUM(total_runs) AS total_runs_on_deliveries,
    ROUND(SUM(total_runs) / NULLIF(COUNT(*), 0), 2) AS runs_per_delivery
FROM deliveries
GROUP BY match_id, innings_number, bowler
HAVING COUNT(*) >= 18
ORDER BY runs_per_delivery ASC, recorded_deliveries DESC
LIMIT 15;


-- ---------------------------------------------------------------------------
-- TASK 5.5 | YEARLY BOWLING RUN-RATE LEADERS
-- Question: Who are the five bowlers with the lowest runs per recorded
-- delivery in each calendar year, among bowlers recording at least 60
-- deliveries in that year?
-- Join deliveries to matches on match_id to obtain match_date.
-- Return match_year, bowler, recorded_deliveries,
-- total_runs_on_deliveries, runs_per_delivery, and yearly_rank.
-- Rank bowlers within each year from lowest rate to highest; include ties.
-- Sort by year ascending, yearly_rank ascending, then bowler name.
-- ---------------------------------------------------------------------------

WITH yearly_totals AS (
    SELECT
        YEAR(m.match_date) AS match_year,
        d.bowler,
        COUNT(*) AS recorded_deliveries,
        SUM(d.total_runs) AS total_runs_on_deliveries
    FROM deliveries d
    INNER JOIN matches m ON d.match_id = m.match_id
    GROUP BY YEAR(m.match_date), d.bowler
    HAVING COUNT(*) >= 60
), ranked AS (
    SELECT
        match_year,
        bowler,
        recorded_deliveries,
        total_runs_on_deliveries,
        ROUND(total_runs_on_deliveries / NULLIF(recorded_deliveries, 0), 2) AS runs_per_delivery,
        DENSE_RANK() OVER (
            PARTITION BY match_year
            ORDER BY total_runs_on_deliveries / NULLIF(recorded_deliveries, 0) ASC
        ) AS yearly_rank
    FROM yearly_totals
)
SELECT
    match_year,
    bowler,
    recorded_deliveries,
    total_runs_on_deliveries,
    runs_per_delivery,
    yearly_rank
FROM ranked
WHERE yearly_rank <= 5
ORDER BY match_year ASC, yearly_rank ASC, bowler ASC;


-- ---------------------------------------------------------------------------
-- TASK 5.6 | BATTER-BOWLER MATCHUPS
-- Question: Which 20 batter-bowler pairs have faced each other most often
-- in the recorded deliveries?
-- Return batter, bowler, recorded_deliveries, batter_runs,
-- four_run_deliveries, six_run_deliveries.
-- Group by both batter and bowler. Count the deliveries faced, sum only
-- batter_runs for the batter's runs, and conditionally count deliveries
-- recording exactly four or six batter runs.
-- Sort by recorded_deliveries descending, then batter and bowler names.
-- Run-value counts are not confirmed official boundary events.
-- ---------------------------------------------------------------------------

SELECT
    batter,
    bowler,
    COUNT(*) AS recorded_deliveries,
    SUM(batter_runs) AS batter_runs,
    SUM(CASE WHEN batter_runs = 4 THEN 1 ELSE 0 END) AS four_run_deliveries,
    SUM(CASE WHEN batter_runs = 6 THEN 1 ELSE 0 END) AS six_run_deliveries
FROM deliveries
GROUP BY batter, bowler
ORDER BY recorded_deliveries DESC, batter ASC, bowler ASC
LIMIT 20;


-- ============================================================================
-- END OF SECTION 05 | 
-- ============================================================================
