import os
import sqlite3
from datetime import datetime, timezone

from dotenv import load_dotenv

load_dotenv()

SKEMA = """
CREATE TABLE IF NOT EXISTS sparing (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    olahraga TEXT NOT NULL,
    judul TEXT NOT NULL,
    lokasi TEXT NOT NULL,
    jadwal TEXT NOT NULL,
    level TEXT NOT NULL,
    status TEXT NOT NULL,
    dibuat_pada TEXT NOT NULL,
    diubah_pada TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS permintaan (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    sparing_id INTEGER NOT NULL REFERENCES sparing(id) ON DELETE CASCADE,
    nama_tim TEXT NOT NULL,
    kontak TEXT NOT NULL,
    pesan TEXT NOT NULL DEFAULT '',
    dibuat_pada TEXT NOT NULL
);
"""


def sekarang() -> str:
    """Waktu sekarang (UTC) dalam format teks, diisi otomatis oleh server."""
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


def get_conn() -> sqlite3.Connection:
    path = os.environ.get("DB_PATH", "sparing.db")
    conn = sqlite3.connect(path, check_same_thread=False)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON")  # supaya hapus berantai jalan
    conn.executescript(SKEMA)
    return conn


def db():
    """Dependency FastAPI: buka koneksi, tutup setelah selesai."""
    conn = get_conn()
    try:
        yield conn
    finally:
        conn.close()
