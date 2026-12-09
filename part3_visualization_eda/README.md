# Part 3 — Visualisation, EDA & Business Thinking

Self-contained module for **CryptoWatch – Real-Time Market Sentiment Tracker**.

> [!NOTE]
> **Synthetic Dataset Disclaimer**: All datasets (`prices_daily.csv`, `posts.csv`, `sentiment_lexicon.csv`, `modifiers.csv`, `coins.csv`) are **synthetic** (simulated up to **30 June 2026**) and do **not** reflect real cryptocurrency markets.

## Setup

```bash
pip install -r requirements.txt
jupyter notebook part3_visualization_eda.ipynb
```

All 9 high-res `.png` charts are saved in `charts/`.

## Executed Results Summary

- **Analytical Panel**: `4,368` rows (`8 × 546`), with `3,237` modelling rows (`n_posts >= 3` human English posts, valid `ret_t` and `ret_next_t`).
- **Distributions & Outliers**: `112 / 4,233` (**2.65%**) IQR return outliers (kept to preserve fat-tailed shocks); skewness: `ret_t = -0.2542`, `avg_score = -0.0750`.
- **Lead vs Lag**: Peak `|corr|` occurs at **`k = -1`** (`r = 0.2449`, price leads sentiment); same-day `k = 0` is `0.1985`, while lead `k = +1` is `0.0464` (full-panel) / `0.0432` (modelling rows).
- **Time-of-Day**: Early (`00–11 UTC`) correlation with `ret_t` = `0.0288`, `ret_next_t` = `0.0072`; Late (`12–23 UTC`) correlation with `ret_t` = `0.2341`, `ret_next_t` = `0.0495`.
- **Statistical Uncertainty (`SEED = 42`, 2,000 iterations)**:
  - Observed pooled `corr(sentiment_t, ret_next_t)`: **`0.0432`**
  - 95% Date-Cluster Bootstrap CI: **`[0.0027, 0.0828]`**
  - Within-coin Permutation Test p-value (two-sided): **`0.0140`**
- **Sensitivity Analysis**:
  - Baseline (Ext Lex, Human, `>= 3`): Lead `0.0432`, Same-Day `0.1973` (`N = 3,237`)
  - Starter Lexicon (Human, `>= 3`): Lead `0.0418`, Same-Day `0.1857` (`N = 3,237`)
  - Bots Kept (Ext Lex, All, `>= 3`): Lead `0.0312`, Same-Day `0.1539` (`N = 3,303`)
  - Min Posts `>= 1`: Lead `0.0418`, Same-Day `0.1617` (`N = 4,055`)
  - Min Posts `>= 5`: Lead `0.0677`, Same-Day `0.2418` (`N = 2,153`)
- **Regime Splits**: `calm` = `0.0807` (`n=989`), `normal` = `0.0354` (`n=1058`), `turbulent` = `0.0183` (`n=1100`); Late-Oct 2025 sell-off (`2025-10-20` to `2025-11-05`) = `-0.0666` (`n=101`) vs outside = `0.0479` (`n=3136`).

## Generated Charts (`charts/`)

- `chart_a_rebased_prices.png`, `chart_b_post_volume.png`, `chart_c_distributions.png`, `chart_d_sentiment_vs_next_return.png`, `chart_e_lag_correlation_profile.png`, `chart_f_coin_lag_heatmap.png`, `chart_g_per_coin_ci.png`, `chart_h_sensitivity.png`, `chart_i_rolling_corr.png`.
