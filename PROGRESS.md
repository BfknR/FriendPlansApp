# Progress

## Current
Week 1, step 1: SQL basics (SQLBolt lesson 2 done, lesson 3 next)

## Done
- Project defined (see Obsidian: 06 - Projects/Friend Plans App)
- Repo set up, on GitHub (`main`)
- PostgreSQL 18 installed (Homebrew, running as a background service on port 5432)
- Bruno installed
- PostgreSQL VS Code extension (Microsoft) installed and connected to `sqlbolt`
- Practice database `sqlbolt` created
- `practice/sqlbolt/01_movies.sql`: rerunnable script (DROP + CREATE + seed) for the `movies` table,
  with an identity primary key, NOT NULL on every column and the 14 SQLBolt movies
- `practice/sqlbolt/02_select.sql`: SQLBolt lesson 1 exercises
- `practice/sqlbolt/03_where.sql`: SQLBolt lesson 2 exercises (`WHERE`, `BETWEEN`, `NOT BETWEEN`)

## Next
- SQLBolt lesson 3 (filtering text: `=` on strings, `LIKE`) in `practice/sqlbolt/04_text.sql`
- Continue SQLBolt lessons on local Postgres
- Check whether the ContosoPizza tutorial (week 2) is already finished

## Open problems / questions
- Delete the local branch `backup/before-trailer-rewrite` (left over from the commit rewrite)
- Write a README note on how AI is used in this project (in my own words)
- Exercise 4 of lesson 2 is hardcoded (`year BETWEEN 1995 AND 2003`); redo it with `ORDER BY` + `LIMIT` after lesson 4

## Session log
<!-- One line per session: date, what you did -->
- 2026-11-25: Environment setup (Postgres confirmed running, Bruno installed). Tutor session: server vs client, separate practice database, snake_case naming, Bruno basics, reading 4xx vs 5xx errors.
- 2026-11-26: Tutor session. Created the `movies` table and seed data, finished SQLBolt lesson 1. Topics: declarative SQL and the query planner, indexes and EXPLAIN, NOT NULL by default, primary keys and why ids exist, identity columns (BY DEFAULT vs ALWAYS), sequences and id gaps, rerunnable scripts vs migrations, reading psql prompts and errors, avoiding SELECT * in app code. Also: renamed master to main and pushed to GitHub, set the rule for co-author trailers.
- 2026-12-09: Tutor session, SQLBolt lesson 2 parts 1-2. Topics: WHERE filters rows vs SELECT trims columns, logical order (FROM → WHERE → SELECT), comparison operators, AND/OR precedence (always parenthesize mixes), BETWEEN (inclusive) and IN, NULL and three-valued logic, IS NULL / IS NOT NULL, IS DISTINCT FROM, NOT NULL by default (nullable only when NULL has a domain meaning). Started part 3: half-open time ranges.
- 2026-12-10: Finished lesson 2 tutor part 3 (half-open time ranges, why `BETWEEN` is wrong for timestamps, overlap check for two slots: `a_start < b_end AND b_start < a_end`, a known pattern to look up). Wrote SQLBolt lesson 2 exercises. Learned to run SQL from the terminal: `psql -c`, interactive `psql`, `\i` to run a file, `\d` to describe a table.
