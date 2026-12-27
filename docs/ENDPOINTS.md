# Kontrak API TabungKu

Base URL development: `http://127.0.0.1:8000` (emulator Android: `http://10.0.2.2:8000`). Semua body/response memakai JSON kecuali login, yang memakai `application/x-www-form-urlencoded`.

Endpoint selain register dan login memerlukan header `Authorization: Bearer <JWT>`. Token berlaku selama `ACCESS_TOKEN_EXPIRE_MINUTES` yang dikonfigurasi di `backend/.env`.

## `POST /auth/register` — publik

Request JSON:

```json
{"username":"andi","password":"kata-sandi"}
```

Username unik; password minimal 8 karakter. Response `201`:

```json
{"id":1,"username":"andi"}
```

Error: `409` username sudah digunakan; `422` validasi.

## `POST /auth/login` — publik

Request form-urlencoded (`username`, `password`), bukan JSON. Response `200`:

```json
{"access_token":"<JWT>","token_type":"bearer","expires_in":3600}
```

Kredensial salah: `401`.

## `GET /auth/me` — perlu token

Response `200`: `{"id":1,"username":"andi"}`. Token tidak ada, invalid, atau kedaluwarsa: `401`.

## `GET /transactions` — perlu token

Response `200` berupa array transaksi milik pengguna aktif, urut tanggal terbaru lalu ID terbaru. Tanpa transaksi: `[]`.

```json
[{"id":10,"judul":"Gaji","jenis":"pemasukan","nominal":5000000,"tanggal":"2026-12-24","catatan":null,"user_id":1}]
```

## `GET /transactions/{id}` — perlu token

Response `200` berupa objek transaksi dengan field seperti di atas. ID yang tidak ditemukan atau milik pengguna lain: `404`.

## `POST /transactions` — perlu token

Request JSON:

```json
{"judul":"Belanja","jenis":"pengeluaran","nominal":125000,"tanggal":"2026-12-24","catatan":"Belanja dapur"}
```

`catatan` boleh tidak dikirim atau `null`. Judul harus tidak kosong, `jenis` hanya `pemasukan`/`pengeluaran`, nominal integer positif dalam Rupiah, dan tanggal harus valid `YYYY-MM-DD`. Response `201` berupa transaksi tersimpan beserta `id` dan `user_id`.

Error umum: `401` token tidak valid/kedaluwarsa; `404` transaksi tidak ditemukan/ bukan milik pengguna; `422` validasi request; `500` kesalahan server. Setiap query transaksi dibatasi pada ID pengguna dari JWT.
