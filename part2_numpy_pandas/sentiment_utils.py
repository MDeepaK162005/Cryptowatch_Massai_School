"""Self-contained sentiment & mention utilities for Part 2."""
import re
from pathlib import Path
import pandas as pd

NEGATORS = {
    "not", "no", "never", "neither", "nor", "barely", "hardly", "scarcely",
    "dont", "don't", "isnt", "isn't", "wasnt", "wasn't", "wont", "won't",
}

SLANG_ADDITIONS = {
    "wagmi": 2.0,
    "ngmi": -2.0,
    "lfg": 1.8,
    "rekt": -2.5,
    "hodl": 1.2,
    "fomo": 0.8,
    "fud": -1.5,
    "moon": 2.0,
    "rug": -3.0,
    "rugpull": -3.0,
    "diamond": 1.5,
    "paperhands": -1.5,
}


def load_lexicon_and_modifiers(data_dir: Path):
    """Load lexicon (with Part 1 slang extensions) and modifiers from data_dir."""
    lex_df = pd.read_csv(data_dir / "sentiment_lexicon.csv", dtype=str, keep_default_na=False)
    lexicon = {
        row["word"].strip().lower(): float(row["score"])
        for row in lex_df.to_dict("records")
        if row.get("word", "").strip()
    }
    lexicon.update(SLANG_ADDITIONS)

    mod_df = pd.read_csv(data_dir / "modifiers.csv", dtype=str, keep_default_na=False)
    modifiers = {
        row["word"].strip().lower(): (row["type"].strip().lower(), float(row["factor"]))
        for row in mod_df.to_dict("records")
        if row.get("word", "").strip()
    }
    return lexicon, modifiers


def tokenize(text: str) -> list[str]:
    return re.findall(r"[a-z0-9']+|[^\w\s]", str(text).lower())


def score_text(text: str, lexicon: dict[str, float], modifiers: dict[str, tuple[str, float]]) -> tuple[float, int]:
    tokens = tokenize(text)
    total = 0.0
    hits = 0
    for i, tok in enumerate(tokens):
        if tok in lexicon:
            val = lexicon[tok]
            if i > 0 and tokens[i - 1] in modifiers:
                _, factor = modifiers[tokens[i - 1]]
                val *= factor
            window_start = max(0, i - 2)
            if any(t in NEGATORS for t in tokens[window_start:i]):
                val = -val
            total += val
            hits += 1
    return total, hits


def label_from_total(total: float) -> str:
    if total >= 1.0:
        return "positive"
    if total <= -1.0:
        return "negative"
    return "neutral"


def compound_score(total: float) -> float:
    return total / (abs(total) + 3.0)


def parse_coin_mentions(val: str, valid_tickers: set[str]) -> list[str]:
    s = str(val).strip()
    if not s:
        return []
    tokens = re.split(r"[,;]+", s)
    coins = []
    for tok in tokens:
        cleaned = tok.strip().lstrip("$").upper()
        if cleaned in valid_tickers and cleaned not in coins:
            coins.append(cleaned)
    return sorted(coins)
