-- 03: Populate dimensions, then the match fact table.
-- Expected staging columns are defined in 01_create_staging.sql.

INSERT INTO dim_team (team_name)
SELECT DISTINCT team_name
FROM (
    SELECT NULLIF(TRIM(team1), '') AS team_name FROM stg_matches
    UNION
    SELECT NULLIF(TRIM(team2), '') FROM stg_matches
    UNION
    SELECT NULLIF(TRIM(toss_winner), '') FROM stg_matches
    UNION
    SELECT NULLIF(TRIM(winner), '') FROM stg_matches
) teams
WHERE team_name IS NOT NULL
ON CONFLICT (team_name) DO NOTHING;

INSERT INTO dim_venue (venue_name, city)
SELECT DISTINCT
    COALESCE(NULLIF(TRIM(venue), ''), 'Unknown Venue'),
    COALESCE(NULLIF(TRIM(city), ''), 'Unknown')
FROM stg_matches
ON CONFLICT (venue_name, city) DO NOTHING;

INSERT INTO dim_date (match_date, season, year, month, day)
SELECT DISTINCT
    date,
    season,
    EXTRACT(YEAR FROM date)::INTEGER,
    EXTRACT(MONTH FROM date)::INTEGER,
    EXTRACT(DAY FROM date)::INTEGER
FROM stg_matches
WHERE date IS NOT NULL
ON CONFLICT (match_date) DO NOTHING;

INSERT INTO fact_match_results (
    match_id, date_id, venue_id, team1_id, team2_id,
    toss_winner_id, toss_decision, winner_id, result,
    dl_applied, win_by_runs, win_by_wickets, player_of_match
)
SELECT
    s.match_id,
    d.date_id,
    v.venue_id,
    t1.team_id,
    t2.team_id,
    tw.team_id,
    s.toss_decision,
    w.team_id,
    s.result,
    COALESCE(s.dl_applied, 0),
    COALESCE(s.win_by_runs, 0),
    COALESCE(s.win_by_wickets, 0),
    s.player_of_match
FROM stg_matches s
JOIN dim_date d
  ON d.match_date = s.date
JOIN dim_venue v
  ON v.venue_name = COALESCE(NULLIF(TRIM(s.venue), ''), 'Unknown Venue')
 AND v.city = COALESCE(NULLIF(TRIM(s.city), ''), 'Unknown')
JOIN dim_team t1 ON t1.team_name = s.team1
JOIN dim_team t2 ON t2.team_name = s.team2
LEFT JOIN dim_team tw ON tw.team_name = s.toss_winner
LEFT JOIN dim_team w  ON w.team_name = s.winner
ON CONFLICT (match_id) DO NOTHING;

-- Basic load reconciliation.
SELECT
    (SELECT COUNT(*) FROM stg_matches) AS staged_rows,
    (SELECT COUNT(*) FROM fact_match_results) AS fact_rows;
