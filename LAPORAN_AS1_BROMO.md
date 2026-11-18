# AS-1: Backend Buatan Sendiri
**Mata Kuliah:** IF24502 Pemrograman Berbasis Platform (2026.1)  
**Kelompok:** Bromo  
**Anggota:**
1. Rafael Valentino Patrick Tantokusumo (Pemegang: `/sparing` CRUD)
2. Jeremy Christopher (Pemegang: `/sparing/{id}/permintaan`, `/ringkasan`)

---

## 1. Alamat Publik Backend & Dokumentasi

- **Alamat Publik Backend:** `https://<url-render-anda>.onrender.com`
- **Alamat Dokumentasi Interaktif (Swagger UI):** `https://<url-render-anda>.onrender.com/docs`
- *(Catatan: Layanan hosting gratis memiliki jeda cold-start sekitar 30-50 detik saat pertama kali diakses jika dalam kondisi idle).*

---

## 2. Link Repository & Folder Backend

- **Repository GitHub:** `https://github.com/<username>/<repo-name>`
- **Folder Backend:** `backend/` (atau link langsung ke direktori: `https://github.com/<username>/<repo-name>/tree/main/backend`)

---

## 3. Tabel Endpoint

| Metode | Alamat Endpoint | Pemegang | Contoh Permintaan (Request Body / Param) | Contoh Jawaban (Response Body) |
|---|---|---|---|---|
| **GET** | `/sparing` | Rafael | Query params (opsional):<br>`?status=terbuka&olahraga=voli&cari=santai&urut=terbaru` | `HTTP 200 OK`<br>`[{"id": 1, "olahraga": "voli", "judul": "Sparing voli putra santai", "lokasi": "GOR Kertajaya, Surabaya", "jadwal": "2026-11-22 16:00", "level": "pemula", "status": "terbuka", "dibuat_pada": "2026-11-19T05:00:00+00:00", "diubah_pada": "2026-11-19T05:00:00+00:00"}]` |
| **GET** | `/sparing/{id}` | Rafael | Path param: `id = 1` | `HTTP 200 OK`<br>`{"id": 1, "olahraga": "voli", "judul": "Sparing voli putra santai", "lokasi": "GOR Kertajaya, Surabaya", "jadwal": "2026-11-22 16:00", "level": "pemula", "status": "terbuka", "dibuat_pada": "...", "diubah_pada": "...", "permintaan": [{"id": 1, "sparing_id": 1, "nama_tim": "Tim Voli Garuda", "kontak": "0812-1111-2222", "pesan": "Kami 6 orang", "dibuat_pada": "..."}]}` |
| **POST** | `/sparing` | Rafael | `{"olahraga": "voli", "judul": "Sparing sore", "lokasi": "GOR UKDC", "jadwal": "2026-11-25 16:00", "level": "pemula", "status": "terbuka"}` | `HTTP 201 Created`<br>`{"id": 7, "olahraga": "voli", "judul": "Sparing sore", "lokasi": "GOR UKDC", "jadwal": "2026-11-25 16:00", "level": "pemula", "status": "terbuka", "dibuat_pada": "2026-11-19T05:10:00+00:00", "diubah_pada": "2026-11-19T05:10:00+00:00"}` |
| **PUT** | `/sparing/{id}` | Rafael | Path param: `id = 1`<br>Body: `{"olahraga": "voli", "judul": "Sparing voli putra santai (Update)", "lokasi": "GOR Dharma", "jadwal": "2026-11-22 17:00", "level": "menengah", "status": "penuh"}` | `HTTP 200 OK`<br>`{"id": 1, "olahraga": "voli", "judul": "Sparing voli putra santai (Update)", "lokasi": "GOR Dharma", "jadwal": "2026-11-22 17:00", "level": "menengah", "status": "penuh", "dibuat_pada": "...", "diubah_pada": "2026-11-19T05:12:00+00:00"}` |
| **DELETE** | `/sparing/{id}` | Rafael | Path param: `id = 1` | `HTTP 200 OK`<br>`{"pesan": "Sparing dihapus", "data": {"id": 1, "judul": "Sparing voli putra santai", ...}}` |
| **GET** | `/sparing/{id}/permintaan` | Jeremy | Path param: `id = 2` | `HTTP 200 OK`<br>`[{"id": 3, "sparing_id": 2, "nama_tim": "Basket Arek Suroboyo", "kontak": "0857-5555-6666", "pesan": "Siap 3x3, kami 4 orang.", "dibuat_pada": "2026-11-18T..."}]` |
| **POST** | `/sparing/{id}/permintaan` | Jeremy | Path param: `id = 2`<br>Body: `{"nama_tim": "Thunder", "kontak": "08123456789", "pesan": "Siap main"}` | `HTTP 201 Created`<br>`{"id": 6, "sparing_id": 2, "nama_tim": "Thunder", "kontak": "08123456789", "pesan": "Siap main", "dibuat_pada": "2026-11-19T05:15:00+00:00"}` |
| **GET** | `/ringkasan` | Jeremy | *(Tanpa parameter)* | `HTTP 200 OK`<br>`{"total": 6, "per_status": {"terbuka": 3, "penuh": 1, "selesai": 2}, "dibuat_pekan_ini": 4}` |

---

## 4. Screenshot Pengujian Setiap Endpoint

*(Tempelkan tangkapan layar dari Swagger UI `/docs` pada setiap sub-bagian di bawah ini)*

### A. Endpoint Pemegang: Rafael
1. **GET `/sparing` (Daftar Sparing - 200 OK)**
   *(Tempatkan Screenshot di sini)*

2. **GET `/sparing/{id}` (Detail Sparing & Relasi Permintaan - 200 OK)**
   *(Tempatkan Screenshot di sini)*

3. **POST `/sparing` (Tambah Sparing Baru - 201 Created)**
   *(Tempatkan Screenshot di sini)*

4. **PUT `/sparing/{id}` (Ubah Data Sparing - 200 OK)**
   *(Tempatkan Screenshot di sini)*

5. **DELETE `/sparing/{id}` (Hapus Sparing & Cascade Delete - 200 OK)**
   *(Tempatkan Screenshot di sini)*

### B. Endpoint Pemegang: Jeremy
6. **GET `/sparing/{id}/permintaan` (Daftar Permintaan Terurut Terbaru - 200 OK)**
   *(Tempatkan Screenshot di sini)*

7. **POST `/sparing/{id}/permintaan` (Tambah Permintaan - 201 Created)**
   *(Tempatkan Screenshot di sini)*

8. **GET `/ringkasan` (Statistik Status & Dibuat Pekan Ini - 200 OK)**
   *(Tempatkan Screenshot di sini)*

### C. Pengujian Respon Gagal (Error Handling)
9. **Respon 404 Not Found (Data ID Tidak Ada)**
   - Contoh: `GET /sparing/999`
   - Response: `{"detail": "Sparing tidak ditemukan"}`
   *(Tempatkan Screenshot di sini)*

10. **Respon 422 Unprocessable Entity (Isian Wajib Kosong / Tipe Salah)**
    - Contoh: `POST /sparing` dengan body `{"olahraga": "renang", "judul": ""}`
    - Response: Kode validasi Pydantic (Field min_length / Enum gagal).
    *(Tempatkan Screenshot di sini)*

---

## 5. Perintah Menjalankan Backend, Seed Data, dan Tes

Masing-masing satu baris perintah:

- **Menjalankan Backend:**
  ```bash
  uvicorn main:app --reload
  ```
- **Mengisi Data Contoh (Seed Data):**
  ```bash
  python seed.py
  ```
- **Menjalankan Tes Otomatis:**
  ```bash
  pytest
  ```

---

## 6. Screenshot Hasil Tes Otomatis

Seluruh 19 kasus uji lulus (100% passed) meliputi uji respon 201, 200, 404, 422, relasi cascade delete, filter pencarian, sorting, dan ringkasan.

*(Tempatkan Screenshot terminal hasil perintah `pytest` di sini: `19 passed in 1.30s`)*

---

## 7. Paragraf Pemakaian AI

Dalam penyelesaian tugas AS-1 ini, kami memanfaatkan asisten AI (Google Antigravity / Gemini) untuk membantu perancangan arsitektur backend Python menggunakan framework FastAPI. Bagian yang dibantu mencakup: penyusunan struktur folder proyek, implementasi skema validasi data menggunakan Pydantic Enum dan Field constraints, pembuatan database SQLite dengan foreign keys cascade delete, pembuatan dataset contoh (`seed.py`), serta penyusunan rangkaian 19 unit test otomatis (`pytest`) untuk memverifikasi seluruh kemungkinan respons (sukses 200/201, serta penanganan error 404 dan 422). Seluruh kode hasil bantuan telah diuji, dipahami, dan dapat dijelaskan secara langsung oleh masing-masing pemegang endpoint.

