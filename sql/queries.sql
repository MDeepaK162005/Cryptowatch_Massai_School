-- CryptoWatch Part 4: Portable ANSI-Style Analytical Queries (Q1 - Q13)
-- Compatible with both MySQL Workbench and SQLite.

-- Q1: Basic SELECT, WHERE, ORDER BY, LIMIT — Top 10 highest-volume BTC price days
SELECT symbol, trade_date, close_price, volume_usd AS usd_volume
FROM prices_daily
WHERE symbol = 'BTC' AND volume_usd IS NOT NULL
ORDER BY volume_usd DESC
LIMIT 10;

-- Q2: DISTINCT & aliases — Distinct coin categories and symbols
SELECT DISTINCT category AS asset_category, symbol AS ticker, name AS coin_name
FROM coins
ORDER BY category, symbol;

-- Q3: GROUP BY + aggregates — Post volume, bot share, and avg mood by source
SELECT
    source,
    COUNT(*) AS total_posts,
    AVG(is_bot) AS bot_share,
    AVG(compound) AS avg_compound_mood
FROM posts_scored
GROUP BY source
ORDER BY total_posts DESC;

-- Q4: GROUP BY + HAVING — Coins with at least 100 trusted sentiment days (n_posts >= 3)
SELECT
    symbol,
    COUNT(*) AS trusted_days,
    AVG(avg_score) AS mean_trusted_mood
FROM daily_sentiment
WHERE symbol <> 'MARKET' AND n_posts >= 3
GROUP BY symbol
HAVING COUNT(*) >= 100
ORDER BY trusted_days DESC;

-- Q5: INNER JOIN — Price days that have trusted human sentiment (n_posts >= 3)
-- INNER JOIN is appropriate here because we only want coin-days where BOTH valid price and trusted sentiment exist.
SELECT
    p.symbol,
    COUNT(*) AS matched_trusted_days,
    AVG(s.avg_score) AS mean_mood,
    AVG(p.close_price) AS mean_close
FROM prices_daily AS p
INNER JOIN daily_sentiment AS s
    ON p.symbol = s.symbol AND p.day_no = s.day_no
WHERE s.n_posts >= 3
GROUP BY p.symbol
ORDER BY matched_trusted_days DESC;

-- Q6: LEFT JOIN — All valid price days with vs without trusted sentiment
-- LEFT JOIN preserves every valid price day on the left so we can measure sentiment coverage gaps.
SELECT
    p.symbol,
    COUNT(*) AS total_price_days,
    COUNT(s.day_no) AS days_with_any_sent,
    SUM(CASE WHEN s.n_posts >= 3 THEN 1 ELSE 0 END) AS days_with_trusted_sent
FROM prices_daily AS p
LEFT JOIN daily_sentiment AS s
    ON p.symbol = s.symbol AND p.day_no = s.day_no
GROUP BY p.symbol
ORDER BY p.symbol;

-- Q7: CTE + LAG() — Top 10 worst 1-day percentage drops (with consecutive-day guard)
WITH lagged_prices AS (
    SELECT
        symbol,
        trade_date,
        day_no,
        close_price,
        LAG(close_price) OVER (PARTITION BY symbol ORDER BY day_no) AS prev_close,
        LAG(day_no) OVER (PARTITION BY symbol ORDER BY day_no) AS prev_day_no
    FROM prices_daily
)
SELECT
    symbol,
    trade_date,
    ROUND(((close_price - prev_close) / prev_close) * 100.0, 2) AS pct_change
FROM lagged_prices
WHERE prev_close IS NOT NULL AND (day_no - prev_day_no) = 1
ORDER BY pct_change ASC
LIMIT 10;

-- Q8: CTE + Moving Average — 7-day rolling close & sentiment around late-Oct 2025 (day_no 290-310)
WITH joined_oct AS (
    SELECT
        p.symbol,
        p.trade_date,
        p.day_no,
        p.close_price,
        s.avg_score
    FROM prices_daily AS p
    LEFT JOIN daily_sentiment AS s
        ON p.symbol = s.symbol AND p.day_no = s.day_no
)
SELECT
    symbol,
    trade_date,
    ROUND(AVG(close_price) OVER (
        PARTITION BY symbol ORDER BY day_no ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ), 2) AS ma7_close,
    ROUND(AVG(avg_score) OVER (
        PARTITION BY symbol ORDER BY day_no ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ), 4) AS ma7_sent
FROM joined_oct
WHERE symbol = 'BTC' AND day_no BETWEEN 290 AND 310
ORDER BY day_no;

-- Q9: CTE + ROW_NUMBER() — Top 2 most positive trusted sentiment days per coin
WITH ranked_mood AS (
    SELECT
        symbol,
        trade_date,
        n_posts,
        avg_score,
        ROW_NUMBER() OVER (PARTITION BY symbol ORDER BY avg_score DESC, n_posts DESC) AS rn
    FROM daily_sentiment
    WHERE symbol <> 'MARKET' AND n_posts >= 3
)
SELECT symbol, trade_date, n_posts, ROUND(avg_score, 4) AS avg_score
FROM ranked_mood
WHERE rn <= 2
ORDER BY symbol, rn;

-- Q10 (Central Query): NTILE(5) — Sentiment quintiles vs next-day return (bps) & up-day share
WITH paired_days AS (
    SELECT
        s.symbol,
        s.day_no,
        s.avg_score,
        ((p_next.close_price - p_curr.close_price) / p_curr.close_price) AS simple_ret_next
    FROM daily_sentiment AS s
    INNER JOIN prices_daily AS p_curr
        ON s.symbol = p_curr.symbol AND s.day_no = p_curr.day_no
    INNER JOIN prices_daily AS p_next
        ON s.symbol = p_next.symbol AND (s.day_no + 1) = p_next.day_no
    WHERE s.symbol <> 'MARKET' AND s.n_posts >= 3
),
quintiled AS (
    SELECT
        symbol,
        avg_score,
        simple_ret_next,
        NTILE(5) OVER (ORDER BY avg_score) AS sent_quintile
    FROM paired_days
)
SELECT
    sent_quintile,
    COUNT(*) AS day_count,
    ROUND(AVG(avg_score), 4) AS mean_sentiment,
    ROUND(AVG(simple_ret_next) * 10000.0, 2) AS avg_next_ret_bps,
    ROUND(AVG(CASE WHEN simple_ret_next > 0 THEN 1.0 ELSE 0.0 END), 4) AS up_day_share
FROM quintiled
GROUP BY sent_quintile
ORDER BY sent_quintile;

-- Q11 (Correlation Ingredients Query): Raw sums for Pearson r in Python
WITH base_returns AS (
    SELECT
        p_curr.symbol,
        p_curr.day_no,
        s.avg_score AS sent_t,
        ((p_curr.close_price - p_prev.close_price) / p_prev.close_price) AS ret_t,
        ((p_next.close_price - p_curr.close_price) / p_curr.close_price) AS ret_next_t
    FROM daily_sentiment AS s
    INNER JOIN prices_daily AS p_curr
        ON s.symbol = p_curr.symbol AND s.day_no = p_curr.day_no
    LEFT JOIN prices_daily AS p_prev
        ON s.symbol = p_prev.symbol AND (s.day_no - 1) = p_prev.day_no
    LEFT JOIN prices_daily AS p_next
        ON s.symbol = p_next.symbol AND (s.day_no + 1) = p_next.day_no
    WHERE s.symbol <> 'MARKET' AND s.n_posts >= 3
)
SELECT
    'lead_k1' AS pair_name,
    COUNT(ret_next_t) AS n,
    SUM(CASE WHEN ret_next_t IS NOT NULL THEN sent_t ELSE 0 END) AS sum_x,
    SUM(CASE WHEN ret_next_t IS NOT NULL THEN ret_next_t ELSE 0 END) AS sum_y,
    SUM(CASE WHEN ret_next_t IS NOT NULL THEN sent_t * sent_t ELSE 0 END) AS sum_xx,
    SUM(CASE WHEN ret_next_t IS NOT NULL THEN ret_next_t * ret_next_t ELSE 0 END) AS sum_yy,
    SUM(CASE WHEN ret_next_t IS NOT NULL THEN sent_t * ret_next_t ELSE 0 END) AS sum_xy
FROM base_returns
UNION ALL
SELECT
    'same_day_k0' AS pair_name,
    COUNT(ret_t) AS n,
    SUM(CASE WHEN ret_t IS NOT NULL THEN sent_t ELSE 0 END) AS sum_x,
    SUM(CASE WHEN ret_t IS NOT NULL THEN ret_t ELSE 0 END) AS sum_y,
    SUM(CASE WHEN ret_t IS NOT NULL THEN sent_t * sent_t ELSE 0 END) AS sum_xx,
    SUM(CASE WHEN ret_t IS NOT NULL THEN ret_t * ret_t ELSE 0 END) AS sum_yy,
    SUM(CASE WHEN ret_t IS NOT NULL THEN sent_t * ret_t ELSE 0 END) AS sum_xy
FROM base_returns;

-- Q12: Bot impact per coin (human vs all-posts mean sentiment)
SELECT
    symbol,
    COUNT(*) AS days_count,
    ROUND(AVG(avg_score), 4) AS mean_human_mood,
    ROUND(AVG(avg_score_all), 4) AS mean_all_mood,
    ROUND(AVG(avg_score_all) - AVG(avg_score), 4) AS bot_skew
FROM daily_sentiment
WHERE symbol <> 'MARKET' AND n_posts >= 3
GROUP BY symbol
ORDER BY bot_skew DESC;

-- Q13: Next-day return after positive vs negative sentiment days
WITH paired AS (
    SELECT
        CASE WHEN s.avg_score > 0 THEN 'positive_mood' ELSE 'non_positive_mood' END AS mood_bucket,
        ((p_next.close_price - p_curr.close_price) / p_curr.close_price) AS ret_next
    FROM daily_sentiment AS s
    INNER JOIN prices_daily AS p_curr
        ON s.symbol = p_curr.symbol AND s.day_no = p_curr.day_no
    INNER JOIN prices_daily AS p_next
        ON s.symbol = p_next.symbol AND (s.day_no + 1) = p_next.day_no
    WHERE s.symbol <> 'MARKET' AND s.n_posts >= 3
)
SELECT
    mood_bucket,
    COUNT(*) AS n_days,
    ROUND(AVG(ret_next) * 10000.0, 2) AS avg_next_ret_bps
FROM paired
GROUP BY mood_bucket;
