USE cricket_analysis;
SHOW tables;

DESCRIBE deliveries;
DESCRIBE innings;
DESCRIBE matches;

/*
============================================================
PROJECT: Cricket Match Performance Analysis
FILE: 01_database_overview.sql
SECTION: 01 - Database Exploration
AUTHOR: Sudin Giri
============================================================

BUSINESS OBJECTIVE:
Understand the volume and coverage of the cricket data
before conducting further analysis.

SOURCE TABLES:
1. matches
2. deliveries

============================================================
*/

-- =========================================================
-- TASK 1.1: Database Overview
-- =========================================================

-- Q1: How many matches are recorded in the matches table?
-- Exploration
SELECT *
FROM matches
LIMIT 10;

-- Write your SQL query below.

SELECT COUNT(*) as Total_matches
FROM matches;

-- Q2: How many delivery records exist in the deliveries table?
-- Exploration
SELECT *
FROM deliveries
LIMIT 10;
-- Write your SQL query below.

SELECT COUNT(*) as Total_deliveries
FROM deliveries;

-- Q3: How many unique match IDs exist in deliveries?

-- Write your SQL query below.

SELECT COUNT(DISTINCT(match_id)) as Unique_IDS
FROM deliveries;

-- Q4: Compare match coverage across both tables.



SELECT COUNT(DISTINCT(match_id)) as Unique_IDS, "deliveries_table" as source_table
FROM deliveries
UNION ALL
SELECT COUNT(DISTINCT(match_id)) as Unique_IDS, "matches_table" as source_table
FROM matches;

/*
============================================================
FINDINGS:
1. Total matches: 3,649
2. Total deliveries: 8,20,658
3. Unique matches in deliveries: 3,649
4. Match count comparison: True  - Both Tables have equal number of matches.

/*
BUSINESS INTERPRETATION:

The cricket database contains 3,649 matches and
820,658 delivery records.

The deliveries table contains 3,649 distinct
match IDs, matching the number of match records
in the matches table.

This suggests consistent match counts across
the two tables. However, matching counts alone
do not confirm that all match IDs correspond.

DATA QUALITY CONCERNS:

1. Match ID coverage requires further validation.

2. Matches without corresponding innings or delivery
   records have not yet been investigated.

3. Missing values and potential business duplicates
   have not yet been assessed.

These issues will be investigated in
02_data_quality.sql.

============================================================
END OF FILE
============================================================
*/









