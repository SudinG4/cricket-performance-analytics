-- ============================================================================
-- T20 CRICKET PERFORMANCE INTELLIGENCE
-- 06 | ADVANCED ANALYSIS
-- Database: cricket_analysis (MariaDB)
--
-- This section combines match, innings and delivery data to compare team
-- scoring, identify unusual performances and explore scoring patterns.
-- Findings will be added after checking the results in Beekeeper Studio.
--
-- Data note: innings totals include extras. The dataset does not currently
-- contain confirmed dismissal or match-result information, so these queries
-- do not calculate winners, wickets, official run rates or victory margins.
-- ============================================================================

USE cricket_analysis;

-- ---------------------------------------------------------------------------
-- TASK 6.1 | TEAM SCORING PROFILES
-- Question: Which teams have the highest average runs per recorded innings?
-- Return batting_team, innings_played, total_runs, average_innings_runs,
-- highest_innings_runs and scoring_variation.
-- Include only teams with at least 10 recorded innings.
-- Standard deviation measures how much innings totals vary for each team.
-- ---------------------------------------------------------------------------

WITH innings_scores AS (
    SELECT
        i.match_id,
        i.innings_number,
        i.batting_team,
        SUM(d.total_runs) AS innings_runs
    FROM innings i
    INNER JOIN deliveries d
        ON i.match_id = d.match_id
       AND i.innings_number = d.innings_number
    GROUP BY i.match_id, i.innings_number, i.batting_team
)
SELECT
    batting_team,
    COUNT(*) AS innings_played,
    SUM(innings_runs) AS total_runs,
    ROUND(AVG(innings_runs), 2) AS average_innings_runs,
    MAX(innings_runs) AS highest_innings_runs,
    ROUND(STDDEV_POP(innings_runs), 2) AS scoring_variation
FROM innings_scores
GROUP BY batting_team
HAVING COUNT(*) >= 10
ORDER BY average_innings_runs DESC, batting_team ASC
LIMIT 15;


-- ---------------------------------------------------------------------------
-- TASK 6.2 | HIGHEST-SCORING OVERS
-- Question: Which 15 individual overs recorded the most runs?
-- Return match_id, innings_number, batting_team, over_number,
-- recorded_deliveries and over_runs.
-- Identify each over by match_id + innings_number + over_number.
-- Over numbers are stored as zero-based values in Cricsheet data.
-- ---------------------------------------------------------------------------

SELECT
    d.match_id,
    d.innings_number,
    i.batting_team,
    d.over_number,
    COUNT(*) AS recorded_deliveries,
    SUM(d.total_runs) AS over_runs
FROM deliveries d
INNER JOIN innings i
    ON d.match_id = i.match_id
   AND d.innings_number = i.innings_number
GROUP BY d.match_id, d.innings_number, i.batting_team, d.over_number
ORDER BY over_runs DESC, recorded_deliveries DESC, d.match_id ASC
LIMIT 15;


-- ---------------------------------------------------------------------------
-- TASK 6.3 | TEAM RUNS YEAR OVER YEAR
-- Question: How has each team's recorded batting output changed by year?
-- Return match_year, batting_team, innings_played, total_runs,
-- previous_year_runs, change_in_runs and pct_change.
-- Compare only with the immediately preceding calendar year.
-- Missing prior-year data returns NULL rather than comparing an older year.
-- Annual totals depend on how many innings are recorded in each season.
-- ---------------------------------------------------------------------------

WITH innings_scores AS (
    SELECT
        i.match_id,
        i.innings_number,
        i.batting_team,
        SUM(d.total_runs) AS innings_runs
    FROM innings i
    INNER JOIN deliveries d
        ON i.match_id = d.match_id
       AND i.innings_number = d.innings_number
    GROUP BY i.match_id, i.innings_number, i.batting_team
), yearly_totals AS (
    SELECT
        YEAR(m.match_date) AS match_year,
        s.batting_team,
        COUNT(*) AS innings_played,
        SUM(s.innings_runs) AS total_runs
    FROM innings_scores s
    INNER JOIN matches m ON s.match_id = m.match_id
    GROUP BY YEAR(m.match_date), s.batting_team
)
SELECT
    current_year.match_year,
    current_year.batting_team,
    current_year.innings_played,
    current_year.total_runs,
    previous_year.total_runs AS previous_year_runs,
    current_year.total_runs - previous_year.total_runs AS change_in_runs,
    ROUND(
        (current_year.total_runs - previous_year.total_runs) * 100.0
        / NULLIF(previous_year.total_runs, 0),
        2
    ) AS pct_change
FROM yearly_totals current_year
LEFT JOIN yearly_totals previous_year
    ON current_year.batting_team = previous_year.batting_team
   AND current_year.match_year = previous_year.match_year + 1
ORDER BY current_year.match_year ASC, current_year.total_runs DESC,
         current_year.batting_team ASC;


-- ---------------------------------------------------------------------------
-- TASK 6.4 | SCORING BY OVER PHASE
-- Question: How do recorded runs per delivery differ by phase of an innings?
-- Divide overs into powerplay (0-5), middle (6-14) and death (15-19).
-- Keep any other over numbers visible in a separate group.
-- Return over_phase, recorded_deliveries, total_runs and runs_per_delivery.
-- This is descriptive only: phases contain different numbers of overs and
-- recorded deliveries are not necessarily legal balls.
-- ---------------------------------------------------------------------------

WITH phased_deliveries AS (
    SELECT
        CASE
            WHEN over_number BETWEEN 0 AND 5 THEN 'Powerplay (0-5)'
            WHEN over_number BETWEEN 6 AND 14 THEN 'Middle (6-14)'
            WHEN over_number BETWEEN 15 AND 19 THEN 'Death (15-19)'
            ELSE 'Other overs'
        END AS over_phase,
        total_runs
    FROM deliveries
)
SELECT
    over_phase,
    COUNT(*) AS recorded_deliveries,
    SUM(total_runs) AS total_runs,
    ROUND(SUM(total_runs) / NULLIF(COUNT(*), 0), 2) AS runs_per_delivery
FROM phased_deliveries
GROUP BY over_phase
ORDER BY CASE over_phase
    WHEN 'Powerplay (0-5)' THEN 1
    WHEN 'Middle (6-14)' THEN 2
    WHEN 'Death (15-19)' THEN 3
    ELSE 4
END;


-- ---------------------------------------------------------------------------
-- TASK 6.5 | TWO-INNINGS MATCH SCORE COMPARISON
-- Question: Which recorded matches with exactly two innings show the
-- largest difference between first- and second-innings scores?
-- Return match_id, match_date, team1, team2, first_innings_runs,
-- second_innings_runs, combined_runs and score_gap.
-- Exclude multi-innings matches such as those with super overs.
-- A score gap is NOT a victory margin and does not identify the winner.
-- ---------------------------------------------------------------------------

WITH innings_scores AS (
    SELECT
        match_id,
        innings_number,
        SUM(total_runs) AS innings_runs
    FROM deliveries
    GROUP BY match_id, innings_number
), match_scores AS (
    SELECT
        match_id,
        COUNT(*) AS innings_count,
        MAX(CASE WHEN innings_number = 1 THEN innings_runs END) AS first_innings_runs,
        MAX(CASE WHEN innings_number = 2 THEN innings_runs END) AS second_innings_runs
    FROM innings_scores
    GROUP BY match_id
    HAVING COUNT(*) = 2
       AND COUNT(CASE WHEN innings_number = 1 THEN 1 END) = 1
       AND COUNT(CASE WHEN innings_number = 2 THEN 1 END) = 1
)
SELECT
    m.match_id,
    m.match_date,
    m.team1,
    m.team2,
    s.first_innings_runs,
    s.second_innings_runs,
    s.first_innings_runs + s.second_innings_runs AS combined_runs,
    ABS(s.first_innings_runs - s.second_innings_runs) AS score_gap
FROM match_scores s
INNER JOIN matches m ON s.match_id = m.match_id
ORDER BY score_gap DESC, combined_runs DESC, m.match_id ASC
LIMIT 15;


-- ---------------------------------------------------------------------------
-- TASK 6.6 | UNUSUAL TEAM INNINGS
-- Question: Which individual team innings were unusually high compared
-- with that team's typical recorded innings score?
-- Compare each innings against the same team's historical mean and
-- population standard deviation. Return the 15 highest z-scores.
-- Include only teams with at least 10 innings and nonzero variation.
-- A z-score describes a statistical outlier, not a match result.
-- ---------------------------------------------------------------------------

WITH innings_scores AS (
    SELECT
        i.match_id,
        i.innings_number,
        i.batting_team,
        SUM(d.total_runs) AS innings_runs
    FROM innings i
    INNER JOIN deliveries d
        ON i.match_id = d.match_id
       AND i.innings_number = d.innings_number
    GROUP BY i.match_id, i.innings_number, i.batting_team
), team_baselines AS (
    SELECT
        batting_team,
        COUNT(*) AS innings_played,
        AVG(innings_runs) AS average_innings_runs,
        STDDEV_POP(innings_runs) AS scoring_variation
    FROM innings_scores
    GROUP BY batting_team
    HAVING COUNT(*) >= 10
       AND STDDEV_POP(innings_runs) > 0
)
SELECT
    s.match_id,
    m.match_date,
    s.innings_number,
    s.batting_team,
    s.innings_runs,
    b.innings_played,
    ROUND(b.average_innings_runs, 2) AS average_innings_runs,
    ROUND((s.innings_runs - b.average_innings_runs)
          / NULLIF(b.scoring_variation, 0), 2) AS z_score
FROM innings_scores s
INNER JOIN team_baselines b ON s.batting_team = b.batting_team
INNER JOIN matches m ON s.match_id = m.match_id
ORDER BY z_score DESC, s.innings_runs DESC, s.match_id ASC
LIMIT 15;


-- ============================================================================
-- END OF SECTION 06 | 
-- ============================================================================
