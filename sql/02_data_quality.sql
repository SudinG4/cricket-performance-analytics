/*
CRICKET MATCH PERFORMANCE ANALYSIS | 02_data_quality.sql
Database: cricket_analysis (MariaDB)
Purpose: Test coverage, completeness, consistency and pipeline sync.
Run each SELECT separately in Beekeeper Studio. No data is modified.

Findings are snapshots from the November 2026 analysis.
The final exception checks (2.9–2.11B) were observed on 26 November 2026.
Rerun the queries whenever the source pipeline updates.
*/
USE cricket_analysis;

-- 2.1 | Match coverage: Which matches have no innings?
SELECT m.match_id, m.match_date, m.team1, m.team2
FROM matches AS m
LEFT JOIN innings AS i ON m.match_id = i.match_id
WHERE i.match_id IS NULL
ORDER BY m.match_id;
-- Reported: 0 rows. Every match had at least one innings.


-- 2.2 | How many innings does each multi-innings match contain?
SELECT match_id, COUNT(*) AS innings_count
FROM innings
GROUP BY match_id
HAVING COUNT(*) > 1
ORDER BY innings_count DESC, match_id;
-- Reported: 3,590 matches with multiple innings; maximum = 8.
-- Distribution: 3,557 had 2; 32 had 4; 1 had 8.


-- 2.3 | Investigate the match with eight innings.
SELECT m.match_id, m.match_date, m.team1, m.team2, m.venue,
       i.innings_number, i.batting_team
FROM matches AS m
JOIN innings AS i ON m.match_id = i.match_id
WHERE m.match_id = '1485939'
ORDER BY i.innings_number;
-- Reported: 8 innings, Netherlands vs Nepal, 2025-06-16.
-- Multiple Super Overs are plausible; do not label extra innings duplicates.


-- 2.4 | Which innings have no deliveries?
SELECT i.match_id, i.innings_number, i.batting_team
FROM innings AS i
LEFT JOIN deliveries AS d
    ON d.match_id = i.match_id
   AND d.innings_number = i.innings_number
WHERE d.match_id IS NULL
ORDER BY i.match_id, i.innings_number;
-- Earlier analysis indicated 0 rows; rerun this check to confirm.


-- 2.5 | How many deliveries have a NULL batter or bowler?
SELECT COUNT(*) AS missing_player_records
FROM deliveries
WHERE batter IS NULL OR bowler IS NULL;
-- Reported: 0. Does not detect blanks or misspellings.


-- 2.6 | Count missing match attributes and affected matches.
SELECT
    SUM(CASE WHEN match_date IS NULL THEN 1 ELSE 0 END) AS missing_dates,
    SUM(CASE WHEN team1 IS NULL THEN 1 ELSE 0 END) AS missing_team1,
    SUM(CASE WHEN team2 IS NULL THEN 1 ELSE 0 END) AS missing_team2,
    SUM(CASE WHEN venue IS NULL THEN 1 ELSE 0 END) AS missing_venues,
    SUM(CASE WHEN match_date IS NULL OR team1 IS NULL
                  OR team2 IS NULL OR venue IS NULL
             THEN 1 ELSE 0 END) AS affected_matches
FROM matches;
-- Reported: 0 for all five measures.


-- 2.7 | Find potentially repeated match details.
SELECT match_date, team1, team2, venue, COUNT(*) AS match_count
FROM matches
GROUP BY match_date, team1, team2, venue
HAVING COUNT(*) > 1
ORDER BY match_count DESC, match_date, team1, team2, venue;
-- Reported: 56 groups of 2 records each (112 records total).
-- These are potential matches to investigate, NOT proven duplicates.


-- 2.8 | Find invalid or inconsistent delivery-level runs.
SELECT match_id, innings_number, over_number, delivery_number,
       batter_runs, extras, total_runs
FROM deliveries
WHERE batter_runs IS NULL OR extras IS NULL OR total_runs IS NULL
   OR batter_runs < 0 OR extras < 0 OR total_runs < 0
   OR total_runs <> batter_runs + extras
ORDER BY match_id, innings_number, over_number, delivery_number;
-- Reported: 0 rows for these validation rules.


-- 2.9A | Identify overs with internal delivery-number gaps.
SELECT match_id, innings_number, over_number,
       COUNT(*) AS delivery_count,
       MIN(delivery_number) AS min_delivery,
       MAX(delivery_number) AS max_delivery
FROM deliveries
GROUP BY match_id, innings_number, over_number
HAVING COUNT(*) < MAX(delivery_number) - MIN(delivery_number) + 1
ORDER BY match_id, innings_number, over_number;
-- Observed 2026-11-26: 0 rows. Does not check outside the recorded range.


-- 2.9B | Advanced: return each exact missing number inside an over.
-- LAG locates jumps; the recursive CTE expands each jump into missing numbers.
WITH RECURSIVE ordered AS (
    SELECT match_id, innings_number, over_number, delivery_number,
           LAG(delivery_number) OVER (
               PARTITION BY match_id, innings_number, over_number
               ORDER BY delivery_number
           ) AS previous_delivery
    FROM deliveries
), missing AS (
    SELECT match_id, innings_number, over_number,
           previous_delivery + 1 AS missing_delivery_number,
           delivery_number AS next_delivery
    FROM ordered
    WHERE previous_delivery IS NOT NULL
      AND delivery_number > previous_delivery + 1

    UNION ALL

    SELECT match_id, innings_number, over_number,
           missing_delivery_number + 1, next_delivery
    FROM missing
    WHERE missing_delivery_number + 1 < next_delivery
)
SELECT match_id, innings_number, over_number, missing_delivery_number
FROM missing
ORDER BY match_id, innings_number, over_number, missing_delivery_number;
-- Observed 2026-11-26: 0 rows. Very large gaps may hit the recursion limit.


-- 2.10 | Confirm which matches, if any, lack all delivery data.
SELECT m.match_id, m.match_date, m.team1, m.team2, m.venue
FROM matches AS m
WHERE NOT EXISTS (
    SELECT 1 FROM deliveries AS d WHERE d.match_id = m.match_id
)
ORDER BY m.match_date, m.match_id;
-- Observed 2026-11-26: 0 rows. Every match had at least one delivery.


-- 2.11 | Compare match IDs loaded by the pipeline with tracked file IDs.
SELECT 'match_without_sync' AS issue_type, m.match_id
FROM matches AS m
LEFT JOIN match_sync AS s ON s.match_id = m.match_id
WHERE s.match_id IS NULL

UNION ALL

SELECT 'sync_without_match' AS issue_type, s.match_id
FROM match_sync AS s
LEFT JOIN matches AS m ON m.match_id = s.match_id
WHERE m.match_id IS NULL
ORDER BY issue_type, match_id;
-- Observed 2026-11-26: 0 rows. No unmatched match/sync IDs.

-- 2.11B | Check that stored file hashes have 64 hexadecimal characters.
SELECT match_id, file_hash
FROM match_sync
WHERE file_hash NOT REGEXP '^[0-9A-Fa-f]{64}$';
-- Observed 2026-11-26: 0 rows. Hash format does not prove source freshness.

/*
ANALYST CONCLUSION | November 2026 snapshots
- No matches without innings (2.1); innings-to-delivery result needs reconfirmation (2.4).
- No NULL batter/bowler, missing match attributes, or invalid run arithmetic (2.5-2.8).
- 56 groups with matching date/teams/venue merit review, NOT automatic removal (2.7).
- No internal delivery-number gaps found (2.9A-2.9B).
- Every match had deliveries; match IDs aligned with sync records (2.10-2.11).
- Stored sync hashes matched 64-hex-character format (2.11B), not proof of freshness.
- These checks validate specific constraints, not full match-event accuracy.
*/
