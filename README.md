- Nama : Wilson Fabian
- NIM : 20240801098

# TabungKu Mobile
 
Aplikasi Flutter untuk pencatatan tabungan pribadi yang terhubung ke REST API TabungKu (FastAPI) berautentikasi JWT. Aplikasi memakai GetX, Dio, dan `flutter_secure_storage`. Seluruh transaksi tersimpan di backend dan dipisahkan berdasarkan akun.
 
## Prasyarat
 
- Flutter SDK yang mendukung Dart `^3.5.3`.
- Android SDK untuk emulator atau perangkat Android (`compileSdk 36`, `minSdk 23`).
- Python 3.10+. Di Debian/Ubuntu, pasang juga `python3-venv`.
 
## Menjalankan backend
 
Jalankan dari root repositori:
 
```bash
python3 -m venv backend/.venv
backend/.venv/bin/python -m pip install -r backend/requirements.txt
cp backend/.env.example backend/.env
```
 
Isi `backend/.env`:
 
| Variabel | Isi |
|---|---|
| `JWT_SECRET` | Teks acak minimal 32 karakter (misalnya hasil `openssl rand -hex 32`) |
| `ACCESS_TOKEN_EXPIRE_MINUTES` | Masa berlaku token dalam menit |
| `SEED_ANDI_PASSWORD` | Password akun `andi`, minimal 8 karakter |
| `SEED_BUDI_PASSWORD` | Password akun `budi`, minimal 8 karakter |
 
Lalu jalankan seed dan server:
 
```bash
bash run_backend.sh
```
 
Login ke aplikasi dengan username `andi` atau `budi` dan password yang diisi di `.env`. Swagger tersedia di `http://localhost:8000/docs`. File `.env` dan database tidak disimpan di repositori.
 
## Menjalankan aplikasi
 
Biarkan backend berjalan, lalu buka terminal kedua di root repositori.
 
**Emulator Android**
 
```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```
 
**Web**
 
```bash
bash run_web.sh
```
 
## Konfigurasi base URL API
 
Base URL diberikan lewat `--dart-define=API_BASE_URL=...`.
 
| Target | Nilai |
|---|---|
| Emulator Android | `http://10.0.2.2:8000` |
| Perangkat fisik | `http://<IP-LAN-komputer>:8000` |
| Web (port 8080) | `http://localhost:8000` |
 
Untuk perangkat fisik, backend harus berjalan dengan `--host 0.0.0.0` dan berada di jaringan yang sama. CORS backend mengizinkan origin `http://localhost:8080`. HTTP lokal hanya untuk pengembangan.
 
## Alur autentikasi
 
1. Saat aplikasi dibuka, token yang tersimpan diperiksa. Jika tidak ada, tampil halaman Login.
2. Jika ada, token divalidasi lewat `GET /auth/me`. Jika valid, tampil daftar transaksi.
3. Login memakai `POST /auth/login`. Jika berhasil, JWT disimpan di secure storage.
4. Jika server mengembalikan `401` pada permintaan terproteksi, token dihapus dan pengguna kembali ke Login.
5. Jika jaringan bermasalah saat validasi, token tetap disimpan dan tersedia tombol Coba lagi.
6. Logout menghapus token dan data pengguna di aplikasi.
 
Diagram alur:
 
```mermaid
flowchart TD
  A[Aplikasi dibuka] --> B{Token tersimpan?}
  B -- Tidak --> C[Login]
  B -- Ya --> D[GET /auth/me]
  D -- 200 --> E[Daftar transaksi]
  D -- 401 --> F[Hapus token dan state]
  F --> C
  D -- Gangguan jaringan --> G[Pesan galat dan Coba lagi]
  G --> D
  C --> H[POST /auth/login]
  H -- Gagal --> C
  H -- Berhasil --> I[Simpan JWT di secure storage]
  I --> E
  E -- 401 --> F
  E -- Logout --> F
```
 
- Login dikirim sebagai `application/x-www-form-urlencoded` berisi `username` dan `password`.
- Token disimpan dengan `flutter_secure_storage` dan dikirim sebagai `Authorization: Bearer <token>` pada setiap permintaan terproteksi.
- Jika token kedaluwarsa (`401`), sesi dihapus dan pengguna diarahkan ke Login. Draf form tambah disimpan sementara di memori untuk akun yang sama.
- Permintaan `POST` yang timeout tidak dikirim ulang otomatis.
 
## Struktur utama
 
- `lib/app/core`: tema, format, dan pemetaan galat.
- `lib/app/data`: model, Dio dan interceptor, repository, penyimpanan token.
- `lib/app/modules`: splash, login, daftar transaksi, detail, tambah.
- `lib/app/routes`: named routes dan bindings GetX.
- `backend/app`: FastAPI, SQLite, JWT, CORS.
 
## Pengujian
 
Test backend:
 
```bash
cd backend
.venv/bin/python -m pytest -v
```
 
Analisis dan test Flutter, dari root repositori:
 
```bash
flutter analyze
flutter test
```
 
Hasil yang tercatat: 8 test backend lulus, 6 test galat dengan adapter Dio tiruan lulus, dan `flutter analyze` tanpa masalah.
 
## Dokumentasi
 
- [Kontrak API](ENDPOINTS.md)
- [Laporan](LAPORAN.md)
 