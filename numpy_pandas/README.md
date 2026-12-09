# NumPy and Pandas Data Wrangling

Self-contained `numpy_pandas/` module for the CryptoWatch project.

Note: All datasets (`prices_daily.csv`, `posts.csv`, `sentiment_lexicon.csv`, `modifiers.csv`, `coins.csv`) are synthetic (simulated up to 30 June 2026) and do not reflect real crypto markets.

## Setup

```bash
pip install -r requirements.txt
jupyter notebook numpy_pandas.ipynb
```

## Files

- `sentiment_utils.py`: Local copy of `tokenize`, `score_text`, `label_from_total`, `compound_score`, `parse_coin_mentions`, and the extended lexicon loader (79 terms, 10 modifiers).
- `numpy_pandas.ipynb`: Vectorized NumPy and Pandas pipeline for all 10 tasks (`SEED = 42`).
- `requirements.txt`: Dependencies (`numpy`, `pandas`, `jupyter`, `ipykernel`).

## Summary of Outputs

- Price cleaning (4,341 -> 4,300 rows): 30 duplicates dropped, 0 unit errors dropped (7 rescaled), 8 `high < low` swapped, 11 stale rows dropped. Matches Part 1.
- Calendar grid: 8 coins x 546 days = 4,368 rows (`day_no` from 0 to 545).
- Returns and volatility (`ret_t` shape `(4233,)`, `float64`):
  - Percentiles (1, 5, 50, 95, 99): `[-0.08896, -0.05621, 0.00023, 0.05231, 0.08307]`
  - Outliers (`|z| > 4`): 11
  - Average pairwise return correlation: 0.4305
  - Max drawdown: XRP -78.35%, ADA -68.06%, BTC -55.58%, DOGE -54.16%, SOL -52.81%, LINK -44.88%, ETH -42.84%, BNB -25.42%.
- Post cleaning and scoring (32,414 clean posts, 27,556 English posts):
  - Mean compound by bot status: human = -0.0220, bot-like = +0.5458.
  - Mean compound by source: telegram (+0.1621), twitter (+0.0650), news (-0.0195), reddit (-0.0237).
- Trusted sentiment coverage (`n_posts >= 3`): BTC 99.82% (median 12), ETH 98.17% (median 7), SOL 86.63% (median 5), DOGE 85.16% (median 5), XRP 83.88% (median 5), BNB 62.64% (median 3), ADA 57.14% (median 3), LINK 47.07% (median 2).
- Exported CSVs: `coins.csv`, `prices_daily_clean.csv`, `daily_sentiment.csv`, `posts_scored.csv` (look-ahead assertions passed).
