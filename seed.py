"""Isi data contoh: python seed.py  (data lama dihapus dulu)."""
from datetime import datetime, timedelta, timezone

from database import get_conn


def iso(hari_lalu: int) -> str:
    return (datetime.now(timezone.utc) - timedelta(days=hari_lalu)).isoformat(timespec="seconds")


SPARING = [
    ("voli", "Sparing voli putra santai", "GOR Kertajaya, Surabaya", "2026-11-22 16:00", "pemula", "terbuka", 0),
    ("basket", "Cari lawan 3x3 sore hari", "Lapangan Taman Bungkul", "2026-11-23 17:00", "menengah", "terbuka", 1),
    ("voli", "Sparing voli putri antar kampus", "GOR UKDC", "2026-11-24 15:30", "menengah", "penuh", 2),
    ("basket", "Latihan tanding full court", "GOR Pogot", "2026-11-25 19:00", "mahir", "terbuka", 5),
    ("voli", "Voli pantai santai akhir pekan", "Pantai Kenjeran", "2026-11-15 08:00", "pemula", "selesai", 9),
    ("basket", "Sparing basket komunitas", "GOR Sudirman", "2026-11-10 18:00", "menengah", "selesai", 14),
]
PERMINTAAN = [
    (1, "Tim Voli Garuda", "0812-1111-2222", "Kami 6 orang, level pemula juga.", 0),
    (1, "Voli Hore", "0813-3333-4444", "Boleh ikut? Bawa bola sendiri.", 0),
    (2, "Basket Arek Suroboyo", "0857-5555-6666", "Siap 3x3, kami 4 orang.", 1),
    (3, "Putri Darma", "0878-7777-8888", "Konfirmasi hadir ya.", 2),
    (4, "Rajawali Hoops", "0821-9999-0000", "", 4),
]


def isi():
    conn = get_conn()
    conn.execute("DELETE FROM permintaan")
    conn.execute("DELETE FROM sparing")
    conn.execute("DELETE FROM sqlite_sequence")
    for o, j, l, jd, lv, st, h in SPARING:
        conn.execute(
            "INSERT INTO sparing (olahraga, judul, lokasi, jadwal, level, status, dibuat_pada, diubah_pada)"
            " VALUES (?,?,?,?,?,?,?,?)", (o, j, l, jd, lv, st, iso(h), iso(h)))
    for sid, tim, kontak, pesan, h in PERMINTAAN:
        conn.execute(
            "INSERT INTO permintaan (sparing_id, nama_tim, kontak, pesan, dibuat_pada) VALUES (?,?,?,?,?)",
            (sid, tim, kontak, pesan, iso(h)))
    conn.commit()
    conn.close()
    print(f"Selesai: {len(SPARING)} sparing, {len(PERMINTAAN)} permintaan.")


if __name__ == "__main__":
    isi()
