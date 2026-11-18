# Backend Sparing Bromo (AS-1 IF24502 PBP)

Backend buatan sendiri untuk aplikasi pencari teman sparing voli & basket.
Python + FastAPI + SQLite. Kelompok Bromo: Rafael Valentino Patrick Tantokusumo, Jeremy Christopher.

## Data
- **Sparing** (induk): olahraga (voli/basket), judul, lokasi, jadwal, level, status (terbuka/penuh/selesai), `dibuat_pada`, `diubah_pada`
- **Permintaan** (anak): tim yang minta ikut satu sparing (nama_tim, kontak, pesan, `dibuat_pada`)
- Satu sparing punya banyak permintaan. Hapus sparing = permintaannya ikut terhapus.

## Perintah (satu baris masing-masing)
| Keperluan | Perintah |
|---|---|
| Install | `pip install -r requirements.txt` |
| Isi data contoh | `python seed.py` |
| Jalankan server | `uvicorn main:app --reload` |
| Jalankan tes | `python -m pytest` |

Dokumentasi otomatis: `http://127.0.0.1:8000/docs`

## Rahasia
Salin `.env.example` jadi `.env`. File `.env` sudah ada di `.gitignore`.

## Tabel endpoint
| Metode | Alamat | Fungsi | Gagal | Pemegang |
|---|---|---|---|---|
| GET | `/sparing?status=&olahraga=&cari=&urut=terbaru` | Daftar sparing (filter, cari, urut) | 422 nilai tidak dikenal | Rafael |
| GET | `/sparing/{id}` | Detail + daftar permintaan | 404 | Rafael |
| POST | `/sparing` | Tambah sparing (201) | 422 | Rafael |
| PUT | `/sparing/{id}` | Ubah sparing (200) | 404; 422 | Rafael |
| DELETE | `/sparing/{id}` | Hapus beserta permintaan (200) | 404 | Rafael |
| GET | `/sparing/{id}/permintaan` | Permintaan milik satu sparing, terbaru dulu | 404 | Jeremy |
| POST | `/sparing/{id}/permintaan` | Tambah permintaan (201) | 404; 422 | Jeremy |
| GET | `/ringkasan` | Jumlah per status + dibuat pekan ini | - | Jeremy |

Contoh POST `/sparing`:
```json
{"olahraga": "voli", "judul": "Sparing santai", "lokasi": "GOR UKDC",
 "jadwal": "2026-11-22 16:00", "level": "pemula"}
```
Contoh jawaban (201):
```json
{"id": 1, "olahraga": "voli", "judul": "Sparing santai", "lokasi": "GOR UKDC",
 "jadwal": "2026-11-22 16:00", "level": "pemula", "status": "terbuka",
 "dibuat_pada": "2026-11-18T03:00:00+00:00", "diubah_pada": "2026-11-18T03:00:00+00:00"}
```

## Deploy
(isi alamat https setelah deploy, dan ingat buka sekali sebelum verifikasi karena server gratis bisa tidur)
