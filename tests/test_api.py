import os
import sys

import pytest
from fastapi.testclient import TestClient

sys.path.insert(0, os.path.dirname(os.path.dirname(__file__)))

DATA = {"olahraga": "voli", "judul": "Sparing A", "lokasi": "GOR X",
        "jadwal": "2026-12-01 16:00", "level": "pemula"}


@pytest.fixture()
def client(tmp_path, monkeypatch):
    monkeypatch.setenv("DB_PATH", str(tmp_path / "tes.db"))
    from main import app
    return TestClient(app)


def buat(client, **ubah):
    return client.post("/sparing", json={**DATA, **ubah}).json()


def test_tambah_201(client):
    r = client.post("/sparing", json=DATA)
    assert r.status_code == 201
    d = r.json()
    assert d["id"] and d["dibuat_pada"] and d["status"] == "terbuka"


def test_tambah_isian_kosong_422(client):
    assert client.post("/sparing", json={**DATA, "judul": ""}).status_code == 422


def test_tambah_jenis_salah_422(client):
    assert client.post("/sparing", json={**DATA, "olahraga": "renang"}).status_code == 422


def test_daftar_dan_detail(client):
    s = buat(client)
    assert len(client.get("/sparing").json()) == 1
    r = client.get(f"/sparing/{s['id']}")
    assert r.status_code == 200 and r.json()["permintaan"] == []


def test_detail_tidak_ada_404(client):
    assert client.get("/sparing/999").status_code == 404


def test_id_bukan_angka_422(client):
    assert client.get("/sparing/abc").status_code == 422


def test_ubah(client):
    s = buat(client)
    r = client.put(f"/sparing/{s['id']}", json={**DATA, "judul": "Baru", "status": "penuh"})
    assert r.status_code == 200
    assert r.json()["judul"] == "Baru" and r.json()["status"] == "penuh"
    assert r.json()["diubah_pada"] >= s["diubah_pada"]


def test_ubah_404_dan_422(client):
    assert client.put("/sparing/999", json=DATA).status_code == 404
    s = buat(client)
    assert client.put(f"/sparing/{s['id']}", json={**DATA, "lokasi": ""}).status_code == 422


def test_hapus_beserta_permintaan(client):
    s = buat(client)
    client.post(f"/sparing/{s['id']}/permintaan", json={"nama_tim": "T", "kontak": "08"})
    assert client.delete(f"/sparing/{s['id']}").status_code == 200
    assert client.get(f"/sparing/{s['id']}").status_code == 404
    assert client.get(f"/sparing/{s['id']}/permintaan").status_code == 404
    from database import get_conn
    c = get_conn()
    assert c.execute("SELECT COUNT(*) FROM permintaan").fetchone()[0] == 0


def test_hapus_404(client):
    assert client.delete("/sparing/999").status_code == 404


def test_relasi_permintaan(client):
    s = buat(client)
    r = client.post(f"/sparing/{s['id']}/permintaan", json={"nama_tim": "Tim 1", "kontak": "08"})
    assert r.status_code == 201
    client.post(f"/sparing/{s['id']}/permintaan", json={"nama_tim": "Tim 2", "kontak": "09"})
    daftar = client.get(f"/sparing/{s['id']}/permintaan").json()
    assert [p["nama_tim"] for p in daftar] == ["Tim 2", "Tim 1"]  # terbaru dulu
    assert len(client.get(f"/sparing/{s['id']}").json()["permintaan"]) == 2


def test_permintaan_induk_tidak_ada_404(client):
    assert client.get("/sparing/999/permintaan").status_code == 404
    r = client.post("/sparing/999/permintaan", json={"nama_tim": "T", "kontak": "08"})
    assert r.status_code == 404


def test_permintaan_isian_salah_422(client):
    s = buat(client)
    r = client.post(f"/sparing/{s['id']}/permintaan", json={"nama_tim": "", "kontak": "08"})
    assert r.status_code == 422


def test_filter_status_olahraga_cari(client):
    buat(client, judul="Voli Jumat", status="terbuka")
    buat(client, judul="Basket Sabtu", olahraga="basket", status="penuh", lokasi="Taman Bungkul")
    assert len(client.get("/sparing?status=penuh").json()) == 1
    assert len(client.get("/sparing?olahraga=voli").json()) == 1
    assert len(client.get("/sparing?cari=bungkul").json()) == 1
    assert client.get("/sparing?cari=zzz").json() == []


def test_urutan(client):
    a = buat(client, judul="Pertama")
    b = buat(client, judul="Kedua")
    ids = [x["id"] for x in client.get("/sparing?urut=terbaru").json()]
    assert ids == [b["id"], a["id"]]
    ids = [x["id"] for x in client.get("/sparing?urut=terlama").json()]
    assert ids == [a["id"], b["id"]]


def test_nilai_tidak_dikenal_422(client):
    assert client.get("/sparing?status=aneh").status_code == 422
    assert client.get("/sparing?urut=aneh").status_code == 422


def test_ringkasan(client):
    buat(client, status="terbuka")
    buat(client, status="terbuka")
    buat(client, status="selesai")
    r = client.get("/ringkasan").json()
    assert r["total"] == 3
    assert r["per_status"] == {"terbuka": 2, "penuh": 0, "selesai": 1}
    assert r["dibuat_pekan_ini"] == 3


def test_data_tetap_ada(client, tmp_path):
    buat(client, judul="Awet")
    from main import app
    client2 = TestClient(app)  # "server dinyalakan lagi", DB sama
    assert client2.get("/sparing").json()[0]["judul"] == "Awet"


def test_cors(client):
    r = client.get("/sparing", headers={"Origin": "http://localhost:5555"})
    assert r.headers["access-control-allow-origin"] == "*"
