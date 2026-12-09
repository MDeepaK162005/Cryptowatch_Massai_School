# Part 1 — Python Foundations & Data Structures

Self-contained module for **CryptoWatch – Real-Time Market Sentiment Tracker**.

> [!NOTE]
> **Synthetic Dataset Disclaimer**: All datasets (`prices_daily.csv`, `posts.csv`, `sentiment_lexicon.csv`, `modifiers.csv`, `coins.csv`) are **synthetic** (simulated up to **30 June 2026**) and do **not** reflect real cryptocurrency markets.

## Setup

```bash
pip install -r requirements.txt
jupyter notebook part1_python_foundations.ipynb
```

## Strict Constraints & Global Rules

1. **Pandas usage**: Only `pd.read_csv(..., dtype=str, keep_default_na=False)` and `df.to_dict("records")` are used to load CSVs into lists of dicts. All other logic uses pure core Python (`re`, `datetime`, `collections`, `statistics`, loops, functions, conditionals).
2. **No ML or NLP libraries** (`scikit-learn`, `nltk`, `textblob`, `vaderSentiment`, `transformers`).
3. **Offline only**: No external APIs, web scraping, or internet downloads.
4. **Reproducibility**: `SEED = 42` (`random.seed(42)`).

## Executed Results Summary

- **Raw Row Counts**: `coins.csv` = `8`, `sentiment_lexicon.csv` = `67`, `modifiers.csv` = `10`, `prices_daily.csv` = `4,341`, `posts.csv` = `33,904`.
- **Price Cleaning (`4,341` -> `4,300` rows)**:
  - Parse failures: `0`
  - `(symbol, date)` duplicates removed: `30`
  - Unit errors rescaled (100x/1000x): `7` (dropped: `0`)
  - Upside-down `high < low` swapped: `8`
  - Stale rows dropped (`close == prev_close` or `volume_usd == 0`): `11`
- **Calendar Coverage (1 Jan 2025 – 30 Jun 2026, `546` UTC days)**:
  - Days where all 8 coins have valid prices: **`480`**
  - Missing days (longest run): `ADA`: 11 (5d), `BNB`: 9 (1d), `BTC`: 8 (1d), `DOGE`: 8 (5d), `ETH`: 8 (1d), `LINK`: 9 (1d), `SOL`: 11 (1d), `XRP`: 4 (1d).
- **Post Cleaning (`33,904` -> `32,416` rows)**:
  - Timestamp parse drops: `12`
  - Exact `post_id` duplicates dropped: `501`
  - 15-minute near-duplicates dropped: `975`
- **Bot-like Accounts**: `3,749 / 32,416` (**11.57%**) flagged (`account_age_days < 60` & `followers < 150`), heavily targeting `DOGE` (1,865 mentions), `ADA` (827), and `SOL` (682).
- **Lexicon Extension (`27,558` English posts)**:
  - Hit coverage BEFORE: `14,866 / 27,558` (**53.94%**) — Labels: `{'neutral': 13747, 'positive': 7686, 'negative': 6125}`
  - Hit coverage AFTER (+12 slang terms): `17,755 / 27,558` (**64.43%**) — Labels: `{'neutral': 10858, 'negative': 7017, 'positive': 9683}`
