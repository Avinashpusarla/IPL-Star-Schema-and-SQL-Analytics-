-- 01: Raw landing table. Run this before importing the CSV.
DROP TABLE IF EXISTS stg_matches;

CREATE TABLE stg_matches (
    match_id          INTEGER PRIMARY KEY,
    season            VARCHAR(20),
    date              DATE,
    venue             VARCHAR(200),
    city              VARCHAR(100),
    team1             VARCHAR(120),
    team2             VARCHAR(120),
    toss_winner       VARCHAR(120),
    toss_decision     VARCHAR(20),
    winner            VARCHAR(120),
    result            VARCHAR(30),
    dl_applied        INTEGER,
    win_by_runs       INTEGER,
    win_by_wickets    INTEGER,
    player_of_match   VARCHAR(120)
);
