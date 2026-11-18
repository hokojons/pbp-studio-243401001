"""Backend aplikasi pencari teman sparing voli & basket (Kelompok Bromo).

Pemegang endpoint:
  - Rafael  : /sparing (GET daftar, GET detail, POST, PUT, DELETE)
  - Jeremy  : /sparing/{id}/permintaan (GET, POST) dan /ringkasan
"""
import sqlite3
from datetime import datetime, timedelta, timezone
from typing import Optional

from fastapi import Depends, FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware

from database import db, sekarang
from schemas import Olahraga, PermintaanIn, SparingIn, Status, Urut

app = FastAPI(title="Backend Sparing Bromo")

# Boleh dari semua asal (Flutter web di Chrome port-nya berubah-ubah).
# Aman karena proyek ini tanpa login.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


def cari_sparing(conn: sqlite3.Connection, sparing_id: int) -> sqlite3.Row:
    row = conn.execute("SELECT * FROM sparing WHERE id = ?", (sparing_id,)).fetchone()
    if row is None:
        raise HTTPException(status_code=404, detail="Sparing tidak ditemukan")
    return row


def daftar_permintaan(conn: sqlite3.Connection, sparing_id: int) -> list:
    rows = conn.execute(
        "SELECT * FROM permintaan WHERE sparing_id = ? ORDER BY dibuat_pada DESC, id DESC",
        (sparing_id,),
    ).fetchall()
    return [dict(r) for r in rows]


# ---------------------------------------------------------------- Rafael ---
@app.get("/sparing")
def list_sparing(
    status: Optional[Status] = None,
    olahraga: Optional[Olahraga] = None,
    urut: Urut = Urut.terbaru,
    cari: Optional[str] = Query(None, description="cari di judul atau lokasi"),
    conn: sqlite3.Connection = Depends(db),
):
    sql = "SELECT * FROM sparing WHERE 1=1"
    args = []
    if status:
        sql += " AND status = ?"
        args.append(status.value)
    if olahraga:
        sql += " AND olahraga = ?"
        args.append(olahraga.value)
    if cari:
        sql += " AND (judul LIKE ? OR lokasi LIKE ?)"
        args += [f"%{cari}%", f"%{cari}%"]
    arah = "DESC" if urut == Urut.terbaru else "ASC"
    sql += f" ORDER BY dibuat_pada {arah}, id {arah}"
    return [dict(r) for r in conn.execute(sql, args).fetchall()]


@app.get("/sparing/{sparing_id}")
def detail_sparing(sparing_id: int, conn: sqlite3.Connection = Depends(db)):
    data = dict(cari_sparing(conn, sparing_id))
    data["permintaan"] = daftar_permintaan(conn, sparing_id)
    return data


@app.post("/sparing", status_code=201)
def tambah_sparing(body: SparingIn, conn: sqlite3.Connection = Depends(db)):
    t = sekarang()
    cur = conn.execute(
        "INSERT INTO sparing (olahraga, judul, lokasi, jadwal, level, status, dibuat_pada, diubah_pada)"
        " VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
        (body.olahraga.value, body.judul, body.lokasi, body.jadwal, body.level, body.status.value, t, t),
    )
    conn.commit()
    return dict(cari_sparing(conn, cur.lastrowid))


@app.put("/sparing/{sparing_id}")
def ubah_sparing(sparing_id: int, body: SparingIn, conn: sqlite3.Connection = Depends(db)):
    cari_sparing(conn, sparing_id)
    conn.execute(
        "UPDATE sparing SET olahraga=?, judul=?, lokasi=?, jadwal=?, level=?, status=?, diubah_pada=?"
        " WHERE id=?",
        (body.olahraga.value, body.judul, body.lokasi, body.jadwal, body.level,
         body.status.value, sekarang(), sparing_id),
    )
    conn.commit()
    return dict(cari_sparing(conn, sparing_id))


@app.delete("/sparing/{sparing_id}")
def hapus_sparing(sparing_id: int, conn: sqlite3.Connection = Depends(db)):
    data = dict(cari_sparing(conn, sparing_id))
    conn.execute("DELETE FROM sparing WHERE id = ?", (sparing_id,))  # permintaan ikut terhapus
    conn.commit()
    return {"pesan": "Sparing dihapus", "data": data}


# ---------------------------------------------------------------- Jeremy ---
@app.get("/sparing/{sparing_id}/permintaan")
def list_permintaan(sparing_id: int, conn: sqlite3.Connection = Depends(db)):
    cari_sparing(conn, sparing_id)
    return daftar_permintaan(conn, sparing_id)


@app.post("/sparing/{sparing_id}/permintaan", status_code=201)
def tambah_permintaan(sparing_id: int, body: PermintaanIn, conn: sqlite3.Connection = Depends(db)):
    cari_sparing(conn, sparing_id)
    cur = conn.execute(
        "INSERT INTO permintaan (sparing_id, nama_tim, kontak, pesan, dibuat_pada) VALUES (?, ?, ?, ?, ?)",
        (sparing_id, body.nama_tim, body.kontak, body.pesan, sekarang()),
    )
    conn.commit()
    return dict(conn.execute("SELECT * FROM permintaan WHERE id = ?", (cur.lastrowid,)).fetchone())


@app.get("/ringkasan")
def ringkasan(conn: sqlite3.Connection = Depends(db)):
    per_status = {s.value: 0 for s in Status}
    for r in conn.execute("SELECT status, COUNT(*) AS n FROM sparing GROUP BY status"):
        per_status[r["status"]] = r["n"]
    # awal pekan = Senin 00:00 (UTC)
    now = datetime.now(timezone.utc)
    awal = (now - timedelta(days=now.weekday())).replace(hour=0, minute=0, second=0, microsecond=0)
    pekan_ini = conn.execute(
        "SELECT COUNT(*) AS n FROM sparing WHERE dibuat_pada >= ?", (awal.isoformat(timespec="seconds"),)
    ).fetchone()["n"]
    return {
        "total": sum(per_status.values()),
        "per_status": per_status,
        "dibuat_pekan_ini": pekan_ini,
    }
