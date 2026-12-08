-- 04: Business analysis queries (PostgreSQL).

-- 1. Total match wins by team.
SELECT t.team_name, COUNT(*) AS wins
FROM fact_match_results f
JOIN dim_team t ON t.team_id = f.winner_id
GROUP BY t.team_name
ORDER BY wins DESC, t.team_name;

-- 2. Matches played per season.
SELECT d.season, COUNT(*) AS total_matches
FROM fact_match_results f
JOIN dim_date d ON d.date_id = f.date_id
GROUP BY d.season
ORDER BY d.season;

-- 3. Top 10 venues by matches hosted.
SELECT v.venue_name, v.city, COUNT(*) AS matches_hosted
FROM fact_match_results f
JOIN dim_venue v ON v.venue_id = f.venue_id
GROUP BY v.venue_name, v.city
ORDER BY matches_hosted DESC
LIMIT 10;

-- 4. Percentage of recorded tosses where toss winner also won the match.
SELECT
    COUNT(*) FILTER (WHERE toss_winner_id = winner_id) AS toss_and_match_wins,
    COUNT(*) FILTER (WHERE toss_winner_id IS NOT NULL) AS matches_with_toss_winner,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE toss_winner_id = winner_id)
        / NULLIF(COUNT(*) FILTER (WHERE toss_winner_id IS NOT NULL), 0),
        2
    ) AS toss_winner_match_win_pct
FROM fact_match_results;

-- 5. Match result / victory-margin breakdown.
SELECT
    CASE
        WHEN win_by_runs > 0 THEN 'Won by runs'
        WHEN win_by_wickets > 0 THEN 'Won by wickets'
        ELSE COALESCE(result, 'Other / no result')
    END AS result_type,
    COUNT(*) AS match_count
FROM fact_match_results
GROUP BY result_type
ORDER BY match_count DESC;

-- 6. Biggest win by runs in each season (ties are retained).
WITH season_max AS (
    SELECT d.season, MAX(f.win_by_runs) AS max_runs
    FROM fact_match_results f
    JOIN dim_date d ON d.date_id = f.date_id
    GROUP BY d.season
)
SELECT sm.season, sm.max_runs, t.team_name AS winning_team, f.match_id
FROM season_max sm
JOIN dim_date d ON d.season = sm.season
JOIN fact_match_results f
  ON f.date_id = d.date_id AND f.win_by_runs = sm.max_runs
JOIN dim_team t ON t.team_id = f.winner_id
WHERE sm.max_runs > 0
ORDER BY sm.season, f.match_id;

-- 7. Top three teams by wins in each season (ties share rank).
WITH team_season_wins AS (
    SELECT d.season, t.team_name, COUNT(*) AS wins,
           RANK() OVER (PARTITION BY d.season ORDER BY COUNT(*) DESC) AS win_rank
    FROM fact_match_results f
    JOIN dim_date d ON d.date_id = f.date_id
    JOIN dim_team t ON t.team_id = f.winner_id
    GROUP BY d.season, t.team_name
)
SELECT season, team_name, wins, win_rank
FROM team_season_wins
WHERE win_rank <= 3
ORDER BY season, win_rank, team_name;

-- 8. Most recent match for each team.
WITH team_matches AS (
    SELECT t.team_name, d.match_date, f.match_id,
           ROW_NUMBER() OVER (
               PARTITION BY t.team_id
               ORDER BY d.match_date DESC, f.match_id DESC
           ) AS rn
    FROM fact_match_results f
    JOIN dim_date d ON d.date_id = f.date_id
    JOIN dim_team t ON t.team_id IN (f.team1_id, f.team2_id)
)
SELECT team_name, match_date, match_id
FROM team_matches
WHERE rn = 1
ORDER BY team_name;

-- 9. Cumulative match wins over time for each winning team.
WITH daily_wins AS (
    SELECT t.team_name, d.match_date, COUNT(*) AS wins_on_date
    FROM fact_match_results f
    JOIN dim_date d ON d.date_id = f.date_id
    JOIN dim_team t ON t.team_id = f.winner_id
    GROUP BY t.team_name, d.match_date
)
SELECT team_name, match_date, wins_on_date,
       SUM(wins_on_date) OVER (
           PARTITION BY team_name
           ORDER BY match_date
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS cumulative_wins
FROM daily_wins
ORDER BY team_name, match_date;

-- 10. Days between consecutive matches for each team.
WITH team_dates AS (
    SELECT t.team_name, d.match_date,
           LAG(d.match_date) OVER (
               PARTITION BY t.team_id ORDER BY d.match_date, f.match_id
           ) AS previous_match_date
    FROM fact_match_results f
    JOIN dim_date d ON d.date_id = f.date_id
    JOIN dim_team t ON t.team_id IN (f.team1_id, f.team2_id)
)
SELECT team_name, match_date, previous_match_date,
       match_date - previous_match_date AS days_since_previous_match
FROM team_dates
WHERE previous_match_date IS NOT NULL
ORDER BY team_name, match_date;

-- 11. Top 10 Player-of-the-Match award recipients.
SELECT player_of_match, COUNT(*) AS awards
FROM fact_match_results
WHERE player_of_match IS NOT NULL
GROUP BY player_of_match
ORDER BY awards DESC, player_of_match
LIMIT 10;

-- 12. Toss decision preference by season.
SELECT d.season,
       COUNT(*) FILTER (WHERE LOWER(f.toss_decision) = 'bat') AS chose_bat,
       COUNT(*) FILTER (WHERE LOWER(f.toss_decision) = 'field') AS chose_field
FROM fact_match_results f
JOIN dim_date d ON d.date_id = f.date_id
GROUP BY d.season
ORDER BY d.season;
