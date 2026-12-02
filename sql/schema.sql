
/*
============================================================
PROJECT: Cricket Match Performance Analysis
FILE: schema.sql
SECTION: Database Structure
AUTHOR: Sudin Giri
============================================================

PURPOSE:
Define the database structure required to store
cricket match, innings, delivery and pipeline
synchronisation records.

DATABASE: cricket_analysis
DATABASE ENGINE: MariaDB

TABLE CREATION ORDER:
1. matches
2. innings
3. deliveries
4. match_sync

============================================================
*/

-- =========================================================
-- SECTION 1: DATABASE INITIALISATION
-- =========================================================

CREATE DATABASE IF NOT EXISTS cricket_analysis;

USE cricket_analysis;


-- =========================================================
-- SECTION 2: MATCHES TABLE
-- =========================================================

-- Purpose:
-- Store match-level information, including match date,
-- participating teams and venue.

-- Primary Key: match_id

-- CREATE TABLE statement goes here.
CREATE TABLE IF NOT EXISTS `matches` (
  `match_id` varchar(50) NOT NULL,
  `match_date` date DEFAULT NULL,
  `team1` varchar(100) DEFAULT NULL,
  `team2` varchar(100) DEFAULT NULL,
  `venue` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`match_id`)
) 
ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- =========================================================
-- SECTION 3: INNINGS TABLE
-- =========================================================
-- Purpose:
-- Store innings-level information for each match,
-- including the batting team.
--
-- Primary Key: (match_id, innings_number)
-- Foreign Key: match_id references matches(match_id)
-- Relationship: One match can contain multiple innings.
CREATE TABLE IF NOT EXISTS `innings` (
  `match_id` varchar(50) NOT NULL,
  `innings_number` int(11) NOT NULL,
  `batting_team` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`match_id`,`innings_number`),
  CONSTRAINT `innings_ibfk_1` FOREIGN KEY (`match_id`) REFERENCES `matches` (`match_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;


-- =========================================================
-- SECTION 4: DELIVERIES TABLE
-- =========================================================

-- Purpose:
-- Store ball-by-ball cricket performance data.
--
-- Primary Key:
-- (match_id, innings_number, over_number, delivery_number)
--
-- Foreign Key:
-- (match_id, innings_number) references innings.
--
-- Relationship:
-- One innings can have multiple deliveries.

CREATE TABLE IF NOT EXISTS deliveries (
    match_id VARCHAR(50) NOT NULL,
    innings_number INT NOT NULL,
    over_number INT NOT NULL,
    delivery_number INT NOT NULL,
    batter VARCHAR(100) DEFAULT NULL,
    bowler VARCHAR(100) DEFAULT NULL,
    batter_runs INT DEFAULT NULL,
    extras INT DEFAULT NULL,
    total_runs INT DEFAULT NULL,

    PRIMARY KEY (
        match_id,
        innings_number,
        over_number,
        delivery_number
    ),

    CONSTRAINT deliveries_ibfk_1
        FOREIGN KEY (match_id, innings_number)
        REFERENCES innings(match_id, innings_number)
)
ENGINE=InnoDB
DEFAULT CHARSET=utf8mb4
COLLATE=utf8mb4_general_ci;

-- =========================================================
-- SECTION 5: MATCH SYNC TABLE
-- =========================================================

-- Purpose:
-- Track processed cricket match files.
-- Store a file hash to support change detection
-- and a timestamp to record tracking-row updates.
--
-- Primary Key: match_id
-- Foreign Key: None

CREATE TABLE IF NOT EXISTS match_sync (
    match_id VARCHAR(50) NOT NULL,
    file_hash CHAR(64) NOT NULL,
    last_processed TIMESTAMP NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (match_id)
)
ENGINE=InnoDB
DEFAULT CHARSET=utf8mb4
COLLATE=utf8mb4_general_ci;

