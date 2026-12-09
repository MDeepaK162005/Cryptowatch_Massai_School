# Visualisation, EDA and Business Thinking

Self-contained `visualization_eda/` module for the CryptoWatch project.

Note: All datasets (`prices_daily.csv`, `posts.csv`, `sentiment_lexicon.csv`, `modifiers.csv`, `coins.csv`) are synthetic (simulated up to 30 June 2026) and do not reflect real crypto markets.

## Setup

```bash
pip install -r requirements.txt
jupyter notebook visualization_eda.ipynb
```

All 9 `.png` charts are saved in `charts/`.

## Summary of Outputs

- Analytical panel: 4,368 rows (8 x 546), with 3,237 modelling rows (`n_posts >= 3` human English posts, valid `ret_t` and `ret_next_t`).
- Outliers and skewness: 112 / 4,233 (2.65%) IQR return outliers (kept because crypto markets have fat tails); skewness is -0.2542 for `ret_t` and -0.0750 for `avg_score`.
- Lead vs lag: Largest absolute correlation is at `k = -1` (r = 0.2449, price leads sentiment). Same-day `k = 0` is 0.1985, and lead `k = +1` is 0.0464 on the full panel (0.0432 on modelling rows).
- Time of day: Early posts (00-11 UTC) correlate 0.0288 with `ret_t` and 0.0072 with `ret_next_t`. Late posts (12-23 UTC) correlate 0.2341 with `ret_t` and 0.0495 with `ret_next_t`.
- Uncertainty (`SEED = 42`, 2,000 iterations):
  - Observed pooled `corr(sentiment_t, ret_next_t)`: 0.0432
  - 95% date-cluster bootstrap CI: `[0.0027, 0.0828]`
  - Within-coin permutation p-value (two-sided): 0.0140
- Sensitivity checks:
  - Baseline (extended lexicon, human, >= 3): lead 0.0432, same-day 0.1973 (N = 3,237)
  - Starter lexicon (human, >= 3): lead 0.0418, same-day 0.1857 (N = 3,237)
  - Bots kept (extended lexicon, all, >= 3): lead 0.0312, same-day 0.1539 (N = 3,303)
  - Min posts >= 1: lead 0.0418, same-day 0.1617 (N = 4,055)
  - Min posts >= 5: lead 0.0677, same-day 0.2418 (N = 2,153)
- Regime splits: calm = 0.0807 (n = 989), normal = 0.0354 (n = 1,058), turbulent = 0.0183 (n = 1,100). Late-Oct 2025 sell-off (2025-10-20 to 2025-11-05) = -0.0666 (n = 101) vs outside = 0.0479 (n = 3,136).

## Charts (`charts/`)

`chart_a_rebased_prices.png`, `chart_b_post_volume.png`, `chart_c_distributions.png`, `chart_d_sentiment_vs_next_return.png`, `chart_e_lag_correlation_profile.png`, `chart_f_coin_lag_heatmap.png`, `chart_g_per_coin_ci.png`, `chart_h_sensitivity.png`, `chart_i_rolling_corr.png`.
