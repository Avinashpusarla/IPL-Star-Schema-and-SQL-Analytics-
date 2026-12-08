# IPL Star Schema & SQL Analytics (PostgreSQL)

A portfolio-ready SQL analytics project that transforms IPL match-level data into a dimensional star schema and answers business questions using PostgreSQL.

## Project scope

**Only this project is included**: IPL star schema design, ETL using SQL, analytical SQL, and query-performance analysis.

### Architecture

```text
matches.csv
   |
   v
stg_matches  (raw/staging table)
   |
   +---- dim_team
   +---- dim_venue
   +---- dim_date
   |
   v
fact_match_results
   |
   v
12 SQL business-analysis queries + index/EXPLAIN analysis
```

### Star schema

- **Fact table:** `fact_match_results` — one row per match; stores match outcome, toss outcome, victory margin and player-of-match.
- **Dimensions:** `dim_team`, `dim_venue`, `dim_date`.
- Team dimension is role-playing: the same dimension is joined as team 1, team 2, toss winner and match winner.

## Repository structure

```text
ipl-star-schema-sql-analysis/
├── README.md
├── data/
│   └── sample_matches.csv
└── sql/
    ├── 01_create_staging.sql
    ├── 02_create_star_schema.sql
    ├── 03_load_dimensions_and_fact.sql
    ├── 04_analytics_queries.sql
    └── 05_indexes_and_explain.sql
```

## Requirements

- PostgreSQL 13+
- pgAdmin 4 or `psql`
- IPL match CSV with columns matching the staging table (see `data/sample_matches.csv`)

The included CSV is a **small illustrative sample** to test the pipeline. It is not the complete IPL dataset and should not be used to claim historical IPL statistics.

## Run locally

1. Create a database, for example `ipl_analytics`.
2. Open a terminal in the repository folder and connect:

   ```bash
   psql -U postgres -d ipl_analytics
   ```

3. Run the scripts in this order:

   ```sql
   \i 'sql/01_create_staging.sql'
   \i 'sql/02_create_star_schema.sql'
   \copy stg_matches(match_id, season, date, venue, city, team1, team2, toss_winner, toss_decision, winner, result, dl_applied, win_by_runs, win_by_wickets, player_of_match) FROM 'data/sample_matches.csv' WITH (FORMAT csv, HEADER true);
   \i 'sql/03_load_dimensions_and_fact.sql'
   \i 'sql/04_analytics_queries.sql'
   \i 'sql/05_indexes_and_explain.sql'
   ```

   Run `\copy` from the repository root. If using pgAdmin, import `data/sample_matches.csv` into `stg_matches` with the matching column order instead.

4. For a full analysis, replace the sample CSV with a legally obtained full IPL match dataset that has the same fields. Keep the source and coverage period documented in your own README before publishing results.

## Business questions covered

1. Which teams have the most match wins?
2. How many matches were played in each season?
3. Which venues hosted the most matches?
4. How often did the toss-winning team also win the match?
5. What are the victory-margin categories?
6. What was the largest win by runs in each season?
7. Which teams ranked in the top three by wins in each season?
8. What is each team's most recent match?
9. How do team wins accumulate over time?
10. How many days passed between each team's consecutive matches?
11. Which players received the most Player-of-the-Match awards?
12. How did toss decisions vary by season?

## SQL concepts demonstrated

`CREATE TABLE`, primary/foreign keys, `INSERT ... SELECT`, joins, `GROUP BY`, aggregate `FILTER`, `CASE`, CTEs, window functions (`RANK`, `ROW_NUMBER`, `LAG`, cumulative `SUM`), indexes and `EXPLAIN ANALYZE`.

## Data quality notes

- `match_id` is the fact-table primary key.
- Missing venue/city values are mapped to explicit unknown labels during loading.
- Toss winner and match winner are nullable because abandoned/no-result matches may not have a winner.
- `dl_applied`, `win_by_runs` and `win_by_wickets` default to zero when absent.
- The toss-win percentage denominator includes only matches with a recorded toss winner.
- The sample dataset is deliberately tiny; analytical results become meaningful only with a complete dataset.

## Suggested GitHub description

`PostgreSQL IPL analytics project featuring a match-level star schema, SQL ETL, 12 business queries, window functions, and query-plan/index analysis.`
