from fastapi import FastAPI
import sqlite3

app = FastAPI()

def query_db(q):
    conn = sqlite3.connect("network.db")
    cur = conn.cursor()
    cur.execute(q)
    rows = cur.fetchall()
    conn.close()
    return rows

@app.get("/traffic")
def get_traffic():
    data = query_db("""
        SELECT ip, hostname, mac, SUM(mb) as total_mb
        FROM traffic
        GROUP BY ip
        ORDER BY total_mb DESC
    """)
    return [
        {"ip": r[0], "hostname": r[1], "mac": r[2], "mb": r[3]}
        for r in data
    ]

@app.get("/history")
def history():
    data = query_db("SELECT * FROM traffic ORDER BY timestamp DESC LIMIT 100")
    return data
