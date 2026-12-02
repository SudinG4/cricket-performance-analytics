-- ============================================================================
-- T20 CRICKET PERFORMANCE INTELLIGENCE
-- 04 | BATTING ANALYSIS
-- Database: cricket_analysis (MariaDB)
---- AUTHOR: Sudin Giri
-- This section looks at individual batting contributions across matches.
-- I'll write the SQL for each question, run it in Beekeeper Studio, and add
-- findings only after checking the actual results.
--
-- Data note: deliveries contains batter_runs, but it does not currently
-- provide dismissal details or a reliable legal-ball indicator. So I won't
-- present batting averages or official strike rates from this dataset.
-- ============================================================================

USE cricket_analysis;

-- ---------------------------------------------------------------------------
-- TASK 4.1 | LEADING RUN SCORERS
-- Question: Which 15 batters have scored the most runs in the dataset?
-- Return batter, total_runs, and sort highest first.
-- Only runs credited to the batter should count, not extras.
-- ---------------------------------------------------------------------------

SELECT * FROM deliveries limit 10;

select batter, SUM(batter_runs) as batter_total
FROM deliveries
GROUP BY batter
ORDER BY 2 DESC
LIMIT 15;
-- ---------------------------------------------------------------------------
-- TASK 4.2 | HIGH-SCORING DELIVERIES
-- Question: Which 10 batters have the most deliveries recording exactly
-- four batter runs and exactly six batter runs?
-- Return batter, four_run_deliveries, six_run_deliveries, total_boundary_runs.
-- Sort by total_boundary_runs descending, then batter name.
-- These are run-value counts, not confirmed official boundary events.
-- ---------------------------------------------------------------------------

SELECT batter, 
  SUM(CASE WHEN batter_runs = 4 THEN 1 ELSE 0 END) as four_runs,
  SUM(CASE WHEN batter_runs = 6 THEN 1 ELSE 0 END) as six_runs,
  (SUM(CASE WHEN batter_runs = 4 THEN 1 ELSE 0 END) * 4) + (SUM(CASE WHEN batter_runs = 6 THEN 1 ELSE 0 END) * 6) as boundary_runs
FROM deliveries
GROUP BY batter
Order by 4 desc, batter asc
Limit 10;


-- ---------------------------------------------------------------------------
-- TASK 4.3 | TOP INDIVIDUAL INNINGS
-- Question: What are the 15 highest individual innings scores?
-- Return match_id, innings_number, batter, innings_runs.
-- A player's innings is identified by match_id + innings_number + batter.
-- Sort from highest to lowest score.
-- ---------------------------------------------------------------------------

SELECT match_id, innings_number, batter, SUM(batter_runs) as innings_runs
FROM deliveries
GROUP BY match_id, innings_number, batter
Order by 4 desc
LIMIT 15;

-- ---------------------------------------------------------------------------
-- TASK 4.4 | BATTING ACTIVITY BY YEAR
-- Question: How have batters' run totals changed across calendar years?
-- Join deliveries to matches using match_id.
-- Return match_year, batter, total_runs.
-- Show the top 5 batters within each year, including ties if applicable.
-- Sort by year ascending, then runs descending and batter ascending.
-- ---------------------------------------------------------------------------

SELECT * FROM deliveries limit 10;
SELECT * FROM matches limit 10;

with cte as(
  select d.batter, Year(m.match_date) as year_played, SUM(d.batter_runs) as batter_runs_yr,
  DENSE_RANK() OVER (partition by Year(m.match_date) ORDer by SUM(d.batter_runs) desc ) as rnk
FROM deliveries d left join matches m on d.match_id = m.match_id
GROUP BY d.batter, Year(m.match_date)
  ORder by 2
)
SELECT * from cte where rnk <= 5
ORDER by year_played asc, batter_runs_yr desc, batter asc;


-- ---------------------------------------------------------------------------
-- TASK 4.5 | CONSISTENCY ACROSS RECORDED INNINGS
-- Question: Among batters with at least 10 recorded batting innings, who has
-- the highest average runs per recorded innings?
-- Return batter, innings_played, total_runs, average_runs_per_innings,
-- highest_innings_score.
-- Count distinct combinations of match_id + innings_number for each batter.
-- This is NOT the official batting average (dismissals aren't available).
-- Show the top 15 batters by average runs per recorded innings.
-- ---------------------------------------------------------------------------

SELECT * FROM deliveries limit 10;
SELECT * FROM matches limit 10;


with cte as (
  select batter, SUM(batter_runs) as batter_total
from deliveries
group by match_id, innings_number, batter
)
select batter, count(batter) as innings_played, sum(batter_total) as total_runs,
       avg(batter_total) as batter_avg, max(batter_total) as highest_innings_score
from cte 
group by batter
having count(batter) >= 10
order by 4 desc
Limit 15;

-- ---------------------------------------------------------------------------
-- TASK 4.6 | SHARE OF TEAM INNINGS RUNS
-- Question: Which 15 individual innings contributed the largest percentage
-- of their team's total runs in that same innings?
-- Join deliveries to innings on match_id AND innings_number.
-- Return match_id, innings_number, batting_team, batter, batter_runs,
-- team_total_runs, share_pct.
-- Team totals include extras; individual batter runs do not.
-- This version filters to team innings scoring more than 70 runs to reduce
-- the influence of very short, low-scoring innings on the leaderboard.
-- Sort by share_pct descending, then batter_runs descending.
-- ---------------------------------------------------------------------------

SELECT * FROM deliveries limit 10;
SELECT * FROM innings limit 10;

SELECT match_id, innings_number, batter, sum(batter_runs) as total_batter
  from deliveries
  group by match_id, innings_number, batter;
SELECT match_id, innings_number,sum(total_runs) as team_runs
  from deliveries
  group by match_id, innings_number;


with del as (
  SELECT match_id, innings_number, batter, sum(batter_runs) as total_batter
  from deliveries
  group by match_id, innings_number, batter
), inni as(
  SELECT match_id, innings_number, sum(total_runs) as team_runs
  from deliveries
  group by match_id, innings_number
  having sum(total_runs) > 70
  )
SELECT del.match_id, del.innings_number, del.batter, del.total_batter, inni.team_runs, i.batting_team,
    ROUND(del.total_batter * 100 / NULLIF(inni.team_runs, 0), 2)as pct_contribution
from del inner join inni on del.match_id = inni.match_id and del.innings_number = inni.innings_number 
  left join innings i on del.match_id = i.match_id and del.innings_number = i.innings_number
ORDER BY 7 desc, 4 desc
Limit 15;




-- ============================================================================
-- END OF SECTION 04 | 
-- ============================================================================
