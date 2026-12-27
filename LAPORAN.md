# Laporan TabungKu Mobile

## 1. Rancangan Layout

Aplikasi menggunakan satu tema hijau yang konsisten, latar terang, kartu bersudut membulat, serta spasi `8 / 12 / 16 / 24 dp` (dikonfigurasi di `lib/app/core/theme/app_theme.dart`). Seluruh halaman berada di dalam `SafeArea`; halaman Login dan Form Tambah menggunakan `SingleChildScrollView`, sedangkan halaman Daftar Transaksi menggunakan `ListView` dengan fitur *pull-to-refresh*. Pada layar lebar, lebar maksimum konten dibatasi agar tetap nyaman dibaca.

### Tangkapan Layar Emulator

![Form login TabungKu](docs/screenshots/login.png)

*Gambar 1. Halaman Login TabungKu (`docs/screenshots/login.png`).*

![Dashboard dan daftar transaksi TabungKu](docs/screenshots/dashboard.png)

*Gambar 2. Dashboard menampilkan total saldo, ringkasan pemasukan/pengeluaran, daftar transaksi terbaru, dan tombol Tambah (`docs/screenshots/dashboard.png`).*

![Form tambah transaksi TabungKu](docs/screenshots/transaksi.png)

*Gambar 3. Form tambah transaksi dengan pilihan jenis, judul, nominal, tanggal, catatan, dan keyboard terbuka (`docs/screenshots/transaksi.png`).*

---

## 2. Diagram Alur State dan Navigasi

Seluruh state (loading, data, error, dan sesi) dikelola secara terpusat oleh `GetxController` dan `GetxService`, sedangkan perpindahan halaman memakai *named routes* GetX dengan perantara `Repository` ke API (data tidak disimpan lokal sebagai sumber utama).

```mermaid
flowchart TD
  S[SplashController: cek token] -->|token kosong| L[Login]
  S -->|token ada| M[GET /auth/me]
  M -->|200| T[Daftar transaksi]
  M -->|jaringan / timeout| SR[Pesan error + Coba lagi]
  L -->|login sukses: simpan token, GET /auth/me| T
  L -->|401 login| LE[Pesan username / kata sandi salah]
  T -->|ketuk item; kirim model/ID| D[Detail]
  D -->|kembali| T
  T -->|Tambah| A[Form tambah]
  A -->|POST sukses; result true| TR[Muat ulang daftar]
  TR --> T
  A -->|401| DR[Simpan draf di memori dengan pemilik akun]
  DR --> L
  L -->|login ulang akun yang sama| A
  L -->|akun berbeda| T
  T -->|401 dari request terproteksi| X[Hapus token dan state; ke Login; snackbar sekali]
  D -->|401 dari request terproteksi| X
  A -->|401 dari request terproteksi| X
  T -->|Logout| X
```

401 pada semua request terproteksi dipetakan ke `requiresLogin`; pemulihan spesifik dijalankan controller (termasuk penghapusan token/state dan navigasi Login). Draft tambah hanya disimpan sementara di memori dan dipulihkan bila username yang login cocok.

---

## 3. Daftar Endpoint yang Dipakai

| Method | Path | Auth | Request Ringkas | Response Ringkas |
| :--- | :--- | :--- | :--- | :--- |
| `POST` | `/auth/login` | Tidak | `application/x-www-form-urlencoded`: `username`, `password` | `access_token`, `token_type` |
| `GET` | `/auth/me` | Bearer JWT | — | `id`, `username` |
| `GET` | `/transactions` | Bearer JWT | — | Array transaksi milik akun aktif |
| `GET` | `/transactions/{id}` | Bearer JWT | ID pada path | Satu objek transaksi (`404` bila bukan milik akun / tidak ada) |
| `POST` | `/transactions` | Bearer JWT | JSON: `judul`, `jenis`, `nominal`, `tanggal`, `catatan` (nullable) | Objek transaksi baru (`201`) |

*Skema lengkap dan kode galat terdokumentasi di [`ENDPOINTS.md`](ENDPOINTS.md).*

---

## 4. Autentikasi dan Penanganan Galat

JWT disimpan/dihapus oleh `TokenStorage` menggunakan `flutter_secure_storage` pada key `tabungku_access_token` (password tidak disimpan). `AuthInterceptor` membaca token dan mengirim `Authorization: Bearer <token>` pada request secara default; login publik memberi `requiresAuth: false`. Pemetaan terpusat dilakukan oleh `ErrorMapper`; 401 menghasilkan `requiresLogin`, lalu controller yang menangani request menghapus sesi dan mengarahkan ke Login. Pengecualian: 401 saat proses login hanya menampilkan pesan kredensial salah dan mempertahankan username.

| Kondisi | Pesan aplikasi | Alur pemulihan aktual |
| :--- | :--- | :--- |
| Koneksi terputus | Tidak dapat terhubung ke server. Periksa koneksi Anda. | Tampilkan error; muat ulang lewat Coba lagi bila tersedia. |
| Timeout | Server terlalu lama merespons. | Tampilkan error; untuk POST, anjurkan periksa daftar sebelum kirim ulang. |
| 401 login | Email/username atau kata sandi salah. | Tetap di Login; username dipertahankan, password dibersihkan. |
| 401 request terproteksi | Sesi berakhir, silakan login kembali. | Hapus token/state pengguna, arahkan ke Login, tampilkan snackbar. Form tambah menyimpan draft sementara untuk akun yang sama. |
| 403 | Anda tidak memiliki akses. | Tampilkan error; tidak ada navigasi otomatis khusus di mapper. |
| 404 | Data tidak ditemukan. | Tampilkan error; tidak ada navigasi otomatis khusus di mapper. |
| 400/422 | Detail validasi server atau “Periksa kembali data yang Anda masukkan.” | Tampilkan error agar pengguna dapat memperbaiki input. |
| 5xx | Server sedang bermasalah. Coba beberapa saat lagi. | Tampilkan error dan coba lagi secara manual. |
| Format JSON / bentuk data tidak sesuai | Data dari server tidak dapat dibaca. | Tampilkan error; request ulang manual. |

Komposisi antarmuka: `Column` menyusun konten vertikal, `Row` menyusun pilihan/aksi berdampingan, `Container`/kartu memberi latar dan padding, `ListView` menampilkan transaksi serta mendukung refresh, dan `Form` mengelola validasi Login/Tambah. `SafeArea` dan scroll menghindari area sistem/keyboard; `LayoutBuilder` membatasi lebar konten pada layar lebar; `Expanded` membagi ruang pada `Row` agar responsif.

---

## 5. Hasil Pengujian Backend

Suite backend dijalankan dari folder `backend` menggunakan `.venv/bin/python -m pytest -v`. Semua test backend yang tercantum berikut lulus. Pemeriksaan ini hanya mencakup API/backend; hasilnya bukan bukti pengujian tampilan atau pemulihan UI.

| Test | Perilaku yang diperiksa | Hasil pytest | Status |
| :--- | :--- | :--- | :--- |
| `test_register_login_me_and_wrong_password` | Register berhasil, register username duplikat `409`, login/`/auth/me` berhasil, login salah `401` | PASSED | LULUS |
| `test_registration_rejects_short_password` | Password kurang dari 8 karakter ditolak `422` | PASSED | LULUS |
| `test_protected_endpoint_rejects_missing_and_malformed_tokens` | Request tanpa token dan token JWT rusak ke endpoint terproteksi mendapat `401` | PASSED | LULUS |
| `test_cors_preflight_allows_localhost_8080` | Preflight `OPTIONS` dari `http://localhost:8080` mengizinkan origin, POST, dan header Authorization | PASSED | LULUS |
| `test_transaction_create_list_detail_and_validation` | Buat/list/detail transaksi, nilai nominal dan jenis tidak valid `422`, request tanpa token `401` | PASSED | LULUS |
| `test_user_cannot_list_or_read_another_users_transactions` | Daftar transaksi dipisahkan antar akun; transaksi milik akun lain menghasilkan `404` | PASSED | LULUS |
| `test_expired_token_is_rejected` | JWT kedaluwarsa ditolak `401` | PASSED | LULUS |
| `test_detail_of_missing_transaction_returns_404` | ID transaksi yang tidak ada menghasilkan `404` | PASSED | LULUS |

### Ringkasan Pemeriksaan Backend

- Perintah: `cd /root/perkuliahan/tabungku_mobile/backend && .venv/bin/python -m pytest -v`
- Hasil: **8 passed**.
- Kedua warning adalah deprecation dari dependency Starlette (`python_multipart` dan `anyio.abc.BlockingPortal`); tidak ada test gagal.
- Backend tidak perlu diperbaiki untuk kasus yang diminta karena seluruh pemeriksaan lulus.
- Hasil di atas merupakan hasil pengujian backend.
- Screenshot dokumentasi: Login (`docs/screenshots/login.png`), Dashboard (`docs/screenshots/dashboard.png`), dan Form Tambah (`docs/screenshots/transaksi.png`).

## 6. Pengujian Galat Aplikasi

Test `test/api_error_test.dart` menggunakan `HttpClientAdapter` tiruan. Perintah: `flutter test test/api_error_test.dart --reporter expanded`.

| Skenario | Hasil aktual | Status |
| :--- | :--- | :--- |
| Koneksi terputus → pesan koneksi | Pesan sesuai | LULUS |
| Timeout → pesan server lambat | Pesan sesuai | LULUS |
| HTTP 401 → `requiresLogin` dan header Bearer | `statusCode=401`; header terkirim | LULUS |
| HTTP 403 → pesan akses ditolak | `statusCode=403` | LULUS |
| HTTP 5xx → pesan server bermasalah | `statusCode=500` | LULUS |
| JSON rusak → pesan data tak terbaca | Pesan sesuai setelah perbaikan `ErrorMapper` | LULUS |

`flutter analyze`: **No issues found**. 

## 7. Kesimpulan

8 test backend dan 6 test adapter Dio lulus setelah perbaikan parsing JSON. Test widget juga memverifikasi tampilan responsif pada ukuran yang diuji, validasi form, named routes, dan pengisian draft dari route arguments.

---

## 8. Dokumentasi Demonstrasi

Rekaman demonstrasi aplikasi: [Tonton di Google Drive](https://drive.google.com/file/d/1hQnArZBttsQwgqpiOcnGTOzqdxW0Y437/view)