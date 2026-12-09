-- CryptoWatch Part 4: Portable ANSI-Style Schema (MySQL Workbench & SQLite compatible)
-- Synthetic dataset simulated up to 30 June 2026.

DROP TABLE IF EXISTS posts_scored;
DROP TABLE IF EXISTS daily_sentiment;
DROP TABLE IF EXISTS prices_daily;
DROP TABLE IF EXISTS coins;

CREATE TABLE coins (
    symbol VARCHAR(16) NOT NULL,
    name VARCHAR(64) NOT NULL,
    category VARCHAR(64) NOT NULL,
    PRIMARY KEY (symbol)
);

CREATE TABLE prices_daily (
    symbol VARCHAR(16) NOT NULL,
    trade_date VARCHAR(10) NOT NULL,
    day_no INTEGER NOT NULL,
    open_price REAL NOT NULL,
    high_price REAL NOT NULL,
    low_price REAL NOT NULL,
    close_price REAL NOT NULL,
    volume_usd REAL,
    PRIMARY KEY (symbol, day_no),
    FOREIGN KEY (symbol) REFERENCES coins(symbol)
);

CREATE TABLE daily_sentiment (
    symbol VARCHAR(16) NOT NULL,
    trade_date VARCHAR(10) NOT NULL,
    day_no INTEGER NOT NULL,
    n_posts INTEGER NOT NULL,
    avg_score REAL NOT NULL,
    pos_share REAL NOT NULL,
    neg_share REAL NOT NULL,
    n_posts_all INTEGER NOT NULL,
    avg_score_all REAL NOT NULL,
    PRIMARY KEY (symbol, day_no)
);

CREATE TABLE posts_scored (
    post_id VARCHAR(64) NOT NULL,
    trade_date VARCHAR(10) NOT NULL,
    symbol VARCHAR(16) NOT NULL,
    source VARCHAR(32) NOT NULL,
    is_bot INTEGER NOT NULL,
    total_score REAL NOT NULL,
    hits INTEGER NOT NULL,
    label VARCHAR(16) NOT NULL,
    compound REAL NOT NULL,
    PRIMARY KEY (post_id, symbol),
    FOREIGN KEY (symbol) REFERENCES coins(symbol)
);
