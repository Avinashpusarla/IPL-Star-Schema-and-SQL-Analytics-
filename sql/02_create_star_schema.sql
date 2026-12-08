-- 02: Dimensional model. Run after creating and loading stg_matches.
DROP TABLE IF EXISTS fact_match_results CASCADE;
DROP TABLE IF EXISTS dim_team CASCADE;
DROP TABLE IF EXISTS dim_venue CASCADE;
DROP TABLE IF EXISTS dim_date CASCADE;

CREATE TABLE dim_team (
    team_id   SERIAL PRIMARY KEY,
    team_name VARCHAR(120) UNIQUE NOT NULL
);

CREATE TABLE dim_venue (
    venue_id   SERIAL PRIMARY KEY,
    venue_name VARCHAR(200) NOT NULL,
    city       VARCHAR(100) NOT NULL,
    UNIQUE (venue_name, city)
);

CREATE TABLE dim_date (
    date_id    SERIAL PRIMARY KEY,
    match_date DATE UNIQUE NOT NULL,
    season     VARCHAR(20),
    year       INTEGER,
    month      INTEGER,
    day        INTEGER
);

-- Grain: one row per IPL match.
CREATE TABLE fact_match_results (
    match_id         INTEGER PRIMARY KEY,
    date_id          INTEGER NOT NULL REFERENCES dim_date(date_id),
    venue_id         INTEGER NOT NULL REFERENCES dim_venue(venue_id),
    team1_id         INTEGER NOT NULL REFERENCES dim_team(team_id),
    team2_id         INTEGER NOT NULL REFERENCES dim_team(team_id),
    toss_winner_id   INTEGER REFERENCES dim_team(team_id),
    toss_decision    VARCHAR(20),
    winner_id        INTEGER REFERENCES dim_team(team_id),
    result           VARCHAR(30),
    dl_applied       INTEGER NOT NULL DEFAULT 0,
    win_by_runs      INTEGER NOT NULL DEFAULT 0,
    win_by_wickets   INTEGER NOT NULL DEFAULT 0,
    player_of_match  VARCHAR(120)
);

CREATE INDEX idx_fact_date_id  ON fact_match_results(date_id);
CREATE INDEX idx_fact_venue_id ON fact_match_results(venue_id);
CREATE INDEX idx_fact_team1_id ON fact_match_results(team1_id);
CREATE INDEX idx_fact_team2_id ON fact_match_results(team2_id);
