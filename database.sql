-- Campus Ledger: 大學生記帳系統資料庫
-- SQLite 3 相容。若使用 MySQL，請依部署環境調整資料型別與索引語法。

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    display_name TEXT NOT NULL,
    email TEXT UNIQUE,
    currency_code TEXT NOT NULL DEFAULT 'TWD',
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS categories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER,
    name TEXT NOT NULL,
    category_type TEXT NOT NULL CHECK (category_type IN ('income', 'expense')),
    color TEXT DEFAULT '#7895f4',
    is_default INTEGER NOT NULL DEFAULT 1,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE(user_id, name, category_type)
);

CREATE TABLE IF NOT EXISTS transactions (
    id TEXT PRIMARY KEY,
    user_id INTEGER NOT NULL,
    category_id INTEGER,
    transaction_type TEXT NOT NULL CHECK (transaction_type IN ('income', 'expense')),
    title TEXT NOT NULL,
    amount INTEGER NOT NULL CHECK (amount > 0),
    transaction_date TEXT NOT NULL, -- YYYY-MM-DD
    note TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS monthly_budgets (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    category_id INTEGER NOT NULL,
    year_month TEXT NOT NULL, -- YYYY-MM
    limit_amount INTEGER NOT NULL CHECK (limit_amount > 0),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE,
    UNIQUE(user_id, category_id, year_month)
);

CREATE INDEX IF NOT EXISTS idx_transactions_user_date
ON transactions(user_id, transaction_date DESC);

CREATE INDEX IF NOT EXISTS idx_transactions_user_type
ON transactions(user_id, transaction_type);

CREATE INDEX IF NOT EXISTS idx_budgets_user_month
ON monthly_budgets(user_id, year_month);

-- 常用查詢：指定使用者某月收支加總
-- SELECT transaction_type, SUM(amount)
-- FROM transactions
-- WHERE user_id = 1 AND transaction_date >= '2026-12-01'
--   AND transaction_date < '2027-01-01'
-- GROUP BY transaction_type;
