-- 05: Compare query plans before and after an index.
-- Run the EXPLAIN ANALYZE statements and compare actual execution time
-- and scan strategy in your PostgreSQL environment.

DROP INDEX IF EXISTS idx_fact_winner_id;

EXPLAIN ANALYZE
SELECT t.team_name, COUNT(*) AS wins
FROM fact_match_results f
JOIN dim_team t ON t.team_id = f.winner_id
GROUP BY t.team_name
ORDER BY wins DESC;

CREATE INDEX idx_fact_winner_id ON fact_match_results(winner_id);
ANALYZE fact_match_results;

EXPLAIN ANALYZE
SELECT t.team_name, COUNT(*) AS wins
FROM fact_match_results f
JOIN dim_team t ON t.team_id = f.winner_id
GROUP BY t.team_name
ORDER BY wins DESC;
