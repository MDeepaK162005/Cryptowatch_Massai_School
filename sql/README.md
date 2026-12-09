# SQL Sentiment vs Price Questions

Self-contained `sql/` module for the CryptoWatch project.

Note: All datasets are synthetic (simulated up to 30 June 2026) and do not reflect real crypto markets.

## Tools and Setup

- SQL dialect: Portable ANSI-style SQL (`schema.sql` and `queries.sql`), compatible with MySQL Workbench and SQLite.
- Runner: `run_sql_pipeline.ipynb` loads the 4 tidy CSVs from `data/` into SQLite, checks `PRAGMA foreign_key_check`, runs Q1-Q13, and cross-checks Pearson `r` against Pandas.

## Verification and Query Results

- Table counts: `coins` = 8, `prices_daily` = 4,300, `daily_sentiment` = 4,683, `posts_scored` = 28,081 (`PRAGMA foreign_key_check` = 0 violations).
- Q11 correlation ingredients and Pandas cross-check:
  - `lead_k1`: N = 3,286, Pearson `r = 0.045551` (matches Pandas within `< 1e-9`)
  - `same_day_k0`: N = 3,283, Pearson `r = 0.197235`
- Q10 sentiment quintiles (`NTILE(5)`) vs next-day return:
  - Q1 (-0.2848): 658 days, -4.29 bps, 49.39% up
  - Q2 (-0.1179): 657 days, -24.67 bps, 45.81% up
  - Q3 (-0.0158): 657 days, -2.09 bps, 48.25% up
  - Q4 (+0.0759): 657 days, +18.75 bps, 50.53% up
  - Q5 (+0.2386): 657 days, +42.88 bps, 56.77% up
- Q12 bot skew: Highest on DOGE (+0.0978, human -0.0247 vs all +0.0731), ADA (+0.0365), and SOL (+0.0331).
- Q13 mood buckets: `positive_mood` (1,442 days) = +29.02 bps vs `non_positive_mood` (1,844 days) = -11.80 bps.

## Management Summary

Our SQL checks confirm that all four CryptoWatch tables (`8` coins, `4,300` clean price days, `4,683` daily sentiment rows, and `28,081` scored coin-post rows) load cleanly with zero foreign-key errors. By joining human-only daily sentiment (`n_posts >= 3`) to consecutive price days (`day_no` and `day_no + 1`), we avoid look-ahead bias and find a small next-day correlation of `r = 0.0456` (`N = 3,286`), compared to a stronger same-day correlation of `r = 0.1972` (`N = 3,283`). Both numbers match our Pandas pipeline exactly. Quintile bucketing (`NTILE(5)`) shows that the highest-mood quintile averages `+42.88 bps` next-day return (`56.77%` up-days) versus `-4.29 bps` in the lowest quintile, while bot-like accounts push DOGE sentiment up by `+0.0978`.

Still, correlation does not prove causation, and coin-days on the same date move together during market shocks. Because this dataset is synthetic (frozen on 30 June 2026), we should test these queries on out-of-sample live paper-trading feeds before using them for any trading decisions.
