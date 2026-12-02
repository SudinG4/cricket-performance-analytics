-- ============================================================================
-- VENUE NAME STANDARDISATION | SETUP FOR MATCH ANALYSIS AND POWER BI
-- Database: cricket_analysis (MariaDB)
--
-- A few venues appear under different spellings or historical city names.
-- Instead of editing source records, this small reference table keeps a list
-- of reviewed aliases. A view applies those aliases whenever it is queried.
--
-- This setup can be run again: existing mappings will be updated rather than
-- inserted twice. Review new aliases before adding them to the table.
-- ============================================================================

USE cricket_analysis;

-- 1 | Keep the approved source-to-reporting-name mappings in one place.
CREATE TABLE IF NOT EXISTS venue_mapping (
    source_venue VARCHAR(200) PRIMARY KEY,
    canonical_venue VARCHAR(200) NOT NULL,
    verified BOOLEAN NOT NULL DEFAULT FALSE
);

-- 2 | Add the venue-name pairs identified during the data review.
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

-- 3 | Keep every match, retain the raw venue, and expose its reporting name.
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

-- 4 | Check which source names have changed in the reporting result.
SELECT
    original_venue,
    standardised_venue,
    COUNT(*) AS affected_matches
FROM vw_matches_clean
WHERE original_venue <> standardised_venue
GROUP BY original_venue, standardised_venue
ORDER BY standardised_venue, original_venue;

-- 5 | Verify the combined totals for the first three mapped stadiums.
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

-- At the time of the venue review, the expected totals were 10, 5 and 23.
-- Recheck them after new data is loaded. Unmapped venues retain their original
-- names until an alias has been reviewed and added to venue_mapping.
