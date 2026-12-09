# Part 4 — SQL: Sentiment vs Price Questions

Self-contained SQL module for **CryptoWatch – Real-Time Market Sentiment Tracker**.

> [!NOTE]
> **Synthetic Dataset Disclaimer**: All datasets are **synthetic** (simulated up to **30 June 2026**) and do **not** reflect real cryptocurrency markets.

## Tools & Compatibility

- **SQL Dialect**: Strictly portable ANSI-style SQL (`schema.sql` & `queries.sql`), compatible with **MySQL Workbench** and **SQLite**.
- **Execution Engine**: `run_sql_pipeline.ipynb` uses Python's built-in `sqlite3` to build `cryptowatch.db`, load the 4 tidy CSVs from `data/`, verify `PRAGMA foreign_key_check`, run Q1–Q13, and cross-check Pearson `r` against Pandas.

## Executed Verification & Cross-Check

- **Table Row Counts**: `coins` = `8`, `prices_daily` = `4,300`, `daily_sentiment` = `4,683`, `posts_scored` = `28,081` (`PRAGMA foreign_key_check` = `0` violations).
- **Q11 Correlation Ingredients & Pandas Cross-Check**:
  - `lead_k1`: `N = 3,286`, Pearson `r = 0.045551` (matches Pandas within `< 1e-9`)
  - `same_day_k0`: `N = 3,283`, Pearson `r = 0.197235`
- **Q10 Sentiment Quintiles (`NTILE(5)`) vs Next-Day Return**:
  - Q1 (`-0.2848`): `658` days, `-4.29 bps`, `49.39%` up
  - Q2 (`-0.1179`): `657` days, `-24.67 bps`, `45.81%` up
  - Q3 (`-0.0158`): `657` days, `-2.09 bps`, `48.25%` up
  - Q4 (`+0.0759`): `657` days, `+18.75 bps`, `50.53%` up
  - Q5 (`+0.2386`): `657` days, `+42.88 bps`, `56.77%` up
- **Q12 Bot Skew**: Highest on `DOGE` (`+0.0978`, human `-0.0247` vs all `+0.0731`), `ADA` (`+0.0365`), `SOL` (`+0.0331`).
- **Q13 Mood Buckets**: `positive_mood` (`1,442` days) = `+29.02 bps` vs `non_positive_mood` (`1,844` days) = `-11.80 bps`.

## Management Summary (Head of Research)

Our SQL pipeline validates the CryptoWatch data model across four relational tables (`8` coins, `4,300` clean price days, `4,683` daily sentiment rows, and `28,081` scored coin-post rows) with zero foreign-key violations. Joining daily human-only sentiment (`n_posts >= 3`) to consecutive-day price pairs (`day_no` and `day_no + 1`) eliminates look-ahead bias and yields a pooled next-day correlation of `r = 0.0456` (`N = 3,286`) versus a same-day correlation of `r = 0.1972` (`N = 3,283`), matching Pandas exactly. Quintile bucketing (`NTILE(5)`) shows top-quintile mood days average `+42.88 bps` next-day return (`56.77%` up-days) versus `-4.29 bps` in the bottom quintile, while bot-like accounts skew `DOGE` sentiment upward by `+0.0978`.

However, correlation does not establish causation, and pooled coin-days are not independent across shared market shocks. Because this dataset is **synthetic** (generated with a fixed seed and frozen on **30 June 2026**), these patterns are educational rather than tradable; we recommend out-of-sample validation and paper-trading before allocating capital.
