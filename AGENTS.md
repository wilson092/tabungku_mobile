# AGENTS.md: TabungKu Mobile

Instruksi untuk AI agent yang membangun aplikasi Flutter TabungKu Mobile, terintegrasi dengan REST API TabungKu Cloud (FastAPI, autentikasi JWT).

## 0. Diisi mahasiswa sebelum mulai

| Item | Isi |
|---|---|
| URL Swagger / `openapi.json` backend | `...` (contoh: http://localhost:8000/openapi.json) |
| Folder kode backend (jika ada) | `...` |
| Folder kode TabungKu Pertemuan 1–7 (jika ada) | `...` |
| Akun uji | Berikan lewat chat, jangan ditulis di repositori |
| Target uji | Emulator Android / HP fisik / lainnya |

## 1. Aturan kerja agent

1. Proyek sudah dibuat dengan `flutter create tabungku_mobile`. Bekerja di folder itu, jangan membuat proyek baru.
2. **Jangan mengarang endpoint, nama field, atau format respons.** Baca dari `openapi.json` atau kode backend. Jika keduanya tidak tersedia, berhenti dan minta kepada mahasiswa.
3. Jika kode Pertemuan 1–7 tersedia, pertahankan desain dan fiturnya, lalu ganti sumber data lokal dengan API.
4. Jangan menyimpan data transaksi secara lokal sebagai sumber utama. Sumber data adalah API, per pengguna yang login.
5. Kerjakan per tahap (bagian 9). Setelah tiap tahap, jalankan `dart format .`, `flutter analyze`, dan `flutter test`, perbaiki semua masalah, lalu commit.
6. **Jangan mengklaim sesuatu sudah diuji jika belum dijalankan.** Tandai "BELUM DIUJI".
7. Di akhir tiap tahap, jelaskan singkat apa yang dibuat dan alasannya agar mahasiswa paham dan bisa menjawab pertanyaan dosen.
8. Di luar ruang lingkup: fitur admin Laravel Filament dan deploy produksi. Jangan mengubah backend tanpa izin.

## 2. Fitur wajib

- Login, penyimpanan token, pemulihan sesi saat aplikasi dibuka, dan logout.
- Daftar transaksi dari API (atau "tugas", jika itu yang disediakan backend).
- Detail transaksi.
- Tambah transaksi dengan `Form` dan validasi.
- Penanganan galat: tanpa koneksi, token kedaluwarsa, respons server gagal.
- Fitur lain (edit, hapus, register, dashboard) hanya dikerjakan jika diminta mahasiswa dan endpointnya ada.

## 3. Teknologi

Tambahkan dengan `flutter pub add get dio flutter_secure_storage intl`.

- `get`: state, navigasi, dan dependency injection. Jangan dicampur dengan Provider, Bloc, atau Riverpod.
- `dio`: HTTP, timeout, dan interceptor.
- `flutter_secure_storage`: menyimpan JWT. Jangan pakai SharedPreferences untuk token.
- `intl`: format Rupiah dan tanggal.

Periksa syarat platform tiap paket (misalnya `minSdk`) dan sesuaikan konfigurasi.

## 4. Struktur folder

```
lib/
  main.dart
  app/
    core/        config, theme, errors, utils, widgets (loading, empty, error)
    data/
      models/
      providers/     api_client.dart, auth_interceptor.dart
      repositories/  auth_repository.dart, transaction_repository.dart
      services/      token_storage.dart, session_service.dart
    modules/
      splash/  auth/  transactions/   (tiap modul: binding, controller, view)
    routes/      app_routes.dart, app_pages.dart
```

Alur ketergantungan: **View → Controller → Repository → ApiClient**. View tidak boleh memanggil Dio.

## 5. Antarmuka (Sub-CPMK-1.1, bobot 15)

- Halaman: Splash, Login, Daftar Transaksi, Detail, Tambah.
- Gunakan secara nyata `Column`, `Row`, `Container`, `ListView`, dan `Form`.
- Satu `ThemeData` untuk warna, tipografi, dan gaya input serta tombol. Spasi konsisten di semua halaman.
- Responsif: `SafeArea`, `SingleChildScrollView` pada form, `Expanded`/`Flexible` pada `Row`, `LayoutBuilder` dengan lebar konten maksimum di layar lebar.
- Tidak boleh overflow pada 360×640, 412×915, 800×1280, orientasi landscape, skala teks 1,3, dan saat keyboard terbuka.
- Uji teks panjang dan nominal besar.

## 6. State dan navigasi (Sub-CPMK-1.2, bobot 20)

- Semua state berada di `GetxController` atau `GetxService`: data, loading, error, dan status sesi.
- Gunakan `Rx`/`Obx`, `Bindings`, dan named routes (`GetPage`).
- Daftar → Detail: kirim ID (atau model) lewat `arguments`. Detail memuat data dari endpoint detail jika tersedia.
- Tambah → Daftar: kembalikan hasil dengan `Get.back(result: true)`, lalu daftar dimuat ulang.
- Posisi scroll dan data daftar tidak hilang saat kembali dari halaman lain.
- Login berhasil dan logout memakai `Get.offAllNamed` agar tombol back tidak kembali ke halaman lama.
- Saat logout atau ganti akun, bersihkan semua state pengguna sebelumnya.
- `TextEditingController` di-`dispose` pada `onClose`.

## 7. Data API (Sub-CPMK-2.1, bobot 30)

Sebelum menulis kode, buat `docs/ENDPOINTS.md` berisi method, path, perlu token atau tidak, bentuk request, bentuk respons, dan kode galat dari backend.

- Periksa `Content-Type` login. FastAPI dengan `OAuth2PasswordRequestForm` meminta `application/x-www-form-urlencoded` berfield `username` dan `password`, bukan JSON.
- Model memiliki `fromJson`/`toJson` sesuai skema asli, termasuk field nullable, tipe angka, dan tanggal.
- Semua pemanggilan memakai `async`/`await`.
- Setiap halaman data punya kondisi loading, sukses, kosong, dan gagal (dengan tombol **Coba lagi**).
- Daftar mendukung pull-to-refresh. Tangani paginasi jika backend memakainya.
- Tombol Simpan dinonaktifkan saat proses kirim agar tidak terjadi data ganda.
- Setelah berhasil menambah, tampilkan pesan dan data terbaru dari server.

## 8. Autentikasi dan galat (Sub-CPMK-2.2, bobot 35)

**Token**
- Simpan di `flutter_secure_storage`.
- Interceptor menambahkan `Authorization: Bearer <token>` pada semua permintaan terproteksi.
- Jangan mencetak token atau password ke log, dan jangan menyimpan password.
- Splash memeriksa token. Jika ada, validasi ke endpoint terproteksi (misalnya `/me`, jika tersedia). Jika jaringan putus, jangan hapus token; tampilkan **Coba lagi**.
- Pakai refresh token hanya jika backend menyediakannya.

**Matriks galat.** Petakan `DioException` ke satu tipe `AppException` di satu tempat.

| Kondisi | Pesan untuk pengguna | Pemulihan |
|---|---|---|
| Tanpa koneksi / server tidak terjangkau | Tidak dapat terhubung ke server. Periksa koneksi Anda. | Tombol Coba lagi |
| Timeout | Server terlalu lama merespons. | Coba lagi |
| 401 saat login | Email/username atau kata sandi salah. | Tetap di Login, isian username dipertahankan |
| 401 pada permintaan terproteksi | Sesi berakhir, silakan login kembali. | Hapus token, ke Login, pesan muncul satu kali |
| 403 | Anda tidak memiliki akses. | Kembali |
| 404 | Data tidak ditemukan. | Kembali dan muat ulang daftar |
| 400 / 422 | Pesan validasi dari server dalam bahasa yang mudah dipahami | Perbaiki isian, form tidak dikosongkan |
| 5xx | Server sedang bermasalah. Coba beberapa saat lagi. | Coba lagi |
| Format respons tidak sesuai | Data dari server tidak dapat dibaca. | Coba lagi |

- Aplikasi tidak boleh crash, loading tanpa henti, atau menampilkan stack trace.
- Jika sesi habis saat mengisi form, simpan draf di memori dan pulihkan setelah login ulang **hanya untuk akun yang sama**.
- Jangan mengulang `POST` secara otomatis. Jika `POST` timeout, minta pengguna memeriksa daftar sebelum mengirim ulang.

## 9. Tahapan dan kriteria selesai

1. **Antarmuka dan navigasi GetX.** Semua halaman dan rute berjalan, tanpa overflow.
2. **Login dan token.** Login ke API asli berhasil, sesi bertahan setelah aplikasi ditutup, logout berfungsi.
3. **Data API.** Daftar, detail, dan tambah berjalan dengan backend asli.
4. **Galat dan dokumentasi.** Semua baris matriks ditangani dan diuji, dokumen lengkap.

## 10. Konfigurasi

- Base URL dibaca dari `String.fromEnvironment('API_BASE_URL')`, tidak ditulis langsung di banyak file.
  `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000`
- Emulator Android memakai `10.0.2.2` untuk mengakses komputer host. HP fisik memakai IP LAN komputer, dan backend dijalankan dengan `--host 0.0.0.0`.
- Tambahkan izin `INTERNET` di `android/app/src/main/AndroidManifest.xml`.
- Jika backend lokal memakai HTTP, izinkan cleartext hanya untuk build debug.
- Flutter Web memerlukan CORS di backend. iOS memerlukan pengaturan ATS untuk HTTP lokal.

## 11. Pengujian

- Unit test: parsing model, pemetaan galat, interceptor (dengan adapter/repository tiruan).
- Controller test: sukses, kosong, gagal, dan sesi berakhir.
- Widget test: validasi form, serta Login dan Daftar pada beberapa ukuran layar tanpa overflow.
- Uji manual dengan backend asli:
  - Matikan jaringan atau server, lalu nyalakan lagi dan tekan Coba lagi.
  - Perpendek masa berlaku token di backend lokal (dengan izin mahasiswa) atau tunggu kedaluwarsa.
  - Kirim data tidak valid.
  - Login dengan dua akun untuk memastikan data terpisah.
  - Galat 5xx boleh diuji dengan server tiruan jika tidak bisa dipicu dari backend. Catat bahwa itu tiruan.

## 12. Deliverable

1. **Repositori** dengan `.gitignore` yang benar, tanpa token, password, atau rahasia.
2. **`README.md`**: prasyarat, cara menjalankan backend dan aplikasi, konfigurasi base URL, alur autentikasi (diagram Mermaid), struktur folder, cara menguji.
3. **`docs/LAPORAN.md`** (maksimal 4 halaman saat diekspor ke PDF):
   - rancangan layout (wireframe dan tangkapan layar asli),
   - diagram alur state dan navigasi,
   - daftar endpoint yang dipakai,
   - tabel pengujian galat: skenario, langkah, hasil diharapkan, hasil aktual, status.
4. **`docs/SKENARIO_DEMO.md`**: urutan rekaman 3–5 menit: login salah → login benar → daftar → detail → tambah → tanpa koneksi dan pemulihan → token kedaluwarsa dan login ulang → logout.

Mahasiswa sendiri yang merekam demo, mengambil tautan laporan dan rekaman, serta memberi dosen akses ke repositori.

## 13. Pemeriksaan akhir (target Level 4)

Untuk tiap butir, tulis **LULUS / GAGAL / BELUM DIUJI** beserta buktinya (file, test, atau tangkapan layar).

- [ ] Layout rapi, konsisten, dan responsif di semua ukuran uji (1.1)
- [ ] State terpusat di GetX, data antarhalaman tidak hilang (1.2)
- [ ] Semua endpoint yang dibutuhkan berjalan, tambah data berhasil (2.1)
- [ ] Token aman dan terkirim di setiap permintaan terproteksi (2.2)
- [ ] Semua skenario galat punya pesan dan alur pemulihan (2.2)
- [ ] `flutter analyze` bersih dan `flutter test` lulus
- [ ] README, laporan, dan skenario demo sesuai dengan kode yang ada
