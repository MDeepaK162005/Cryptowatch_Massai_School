# Python Foundations and Data Structures

Self-contained `python_foundations/` module for the CryptoWatch project.

Note: All datasets (`prices_daily.csv`, `posts.csv`, `sentiment_lexicon.csv`, `modifiers.csv`, `coins.csv`) are synthetic (simulated up to 30 June 2026) and do not reflect real crypto markets.

## Setup

```bash
pip install -r requirements.txt
jupyter notebook python_foundations.ipynb
```

## Rules Used

1. Only `pd.read_csv(..., dtype=str, keep_default_na=False)` and `df.to_dict("records")` are used from Pandas to load CSVs into lists of dicts. Everything else uses core Python (`re`, `datetime`, `collections`, `statistics`).
2. No ML or NLP libraries, no external APIs, and `SEED = 42`.

## Summary of Outputs

- Loaded counts: `coins.csv` = 8, `sentiment_lexicon.csv` = 67, `modifiers.csv` = 10, `prices_daily.csv` = 4,341, `posts.csv` = 33,904.
- Price cleaning (4,341 -> 4,300 rows): 0 parse failures, 30 `(symbol, date)` duplicates removed (kept last), 7 unit errors rescaled (0 dropped), 8 `high < low` rows swapped, and 11 stale rows dropped.
- Calendar coverage (1 Jan 2025 to 30 Jun 2026, 546 UTC days): 480 days have valid prices for all 8 coins. Missing days (longest run): ADA 11 (5d), BNB 9 (1d), BTC 8 (1d), DOGE 8 (5d), ETH 8 (1d), LINK 9 (1d), SOL 11 (1d), XRP 4 (1d).
- Post cleaning (33,904 -> 32,416 rows): 12 timestamp parse drops, 501 exact `post_id` duplicates removed, and 975 15-minute near-duplicates removed.
- Bot-like accounts: 3,749 / 32,416 (11.57%) flagged (`account_age_days < 60` and `followers < 150`), mostly mentioning DOGE (1,865), ADA (827), and SOL (682).
- Lexicon extension (27,558 English posts): Hit coverage rose from 14,866 / 27,558 (53.94%) to 17,755 / 27,558 (64.43%) after adding 12 crypto slang terms.
