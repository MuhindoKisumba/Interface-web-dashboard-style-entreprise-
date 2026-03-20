sqlite3 network.db <<EOF
CREATE TABLE traffic (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    timestamp TEXT,
    ip TEXT,
    hostname TEXT,
    mac TEXT,
    bytes INTEGER,
    mb REAL,
    gb REAL
);
EOF
