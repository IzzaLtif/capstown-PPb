# Changelog

Semua perubahan penting pada proyek **Coffee Supply Platform** dicatat di berkas ini.

## [gate-2] - 2026-12-10

### Ringkasan Fitur

- **Integrasi REST API (HTTP langsung)**: Produk (`GET /products`) dan Pesanan (`GET /orders`, `POST /orders`, `DELETE /orders/:id`) terhubung ke server REST menggunakan `package:http` tanpa SDK yang menyembunyikan request.
- **Autentikasi & Persistensi Sesi**: Halaman Daftar dan Masuk (`POST /auth/register`, `POST /auth/login`) dengan penyimpanan token aman melalui `flutter_secure_storage`, sehingga pengguna tetap masuk saat aplikasi dibuka ulang.
- **Penyimpanan Lokal & Dukungan Offline**: Katalog produk, daftar pesanan, dan antrean perubahan offline (_outbox_) disimpan di `SharedPreferences` agar data lama tetap terbaca saat offline dan pesanan/penghapusan yang dibuat saat offline disinkronkan otomatis ketika jaringan kembali.
- **Klasifikasi Kegagalan Terpisah**: Membedakan kegagalan jaringan/server mati (`network`), sesi berakhir/token tidak valid HTTP 401 (`sessionExpired`), dan penolakan data server HTTP 400/409/422 (`validationOrRejected`) dengan pesan serta tindakan berbeda di UI.

### Keputusan Teknis

- **HTTP Client Langsung (`RestApiService`)**: Menggunakan `package:http` dengan header `Authorization: Bearer <token>` dan batas waktu (_timeout_) eksplisit agar alur request/response dan kode status HTTP dapat dikontrol dan diuji langsung.
- **Penyimpanan Lokal Lintas Platform**: Memilih `SharedPreferences` + `flutter_secure_storage` agar penyimpanan lokal dan token aman berjalan konsisten di Android, Windows, maupun Chrome/Web tanpa bergantung pada driver SQLite spesifik platform.
- **Konfigurasi Tanpa Rahasia di Repo**: URL server dikonfigurasi melalui `--dart-define=API_BASE_URL=...` dan tidak ada kunci API atau kredensial yang disimpan di dalam kode maupun riwayat Git.

### Deklarasi AI

- **Alat yang digunakan**: Gemini (asisten AI).
- **Peran AI**: Membantu merancang arsitektur G2 (REST client HTTP, klasifikasi `AppFailure`, `AuthProvider`, antrean sinkronisasi offline, dan backend REST lokal `backend/server.js` untuk pengujian).
- **Verifikasi mandiri**: Seluruh skenario verifikasi G2 (persistensi login, mode offline/pesawat, sinkronisasi ulang, token rusak 401, dan server dimatikan) dijalankan dan diuji langsung oleh mahasiswa.

### Video Demo

- Video Demo 5 Menit (YouTube Unlisted): [https://youtu.be/Ch_vCn4JNpI]

## [gate-1] - 2026-12-09

### Ringkasan Fitur

- **Alur utama pemesanan pasokan kopi utuh**: Menelusuri Beranda dan Katalog, membuka Detail Produk, menambahkan ke Keranjang, mengisi form pengiriman tervalidasi, dan Checkout hingga pesanan muncul di Pesanan Saya.
- **Navigasi konsisten lintas layar**: `ResponsiveShell` dengan `NavigationBar` (ponsel) dan `NavigationRail` (layar lebar).
- **Tata letak responsif & aman skala teks 150%**: Mendukung potret, landscape, dan layar lebar tanpa overflow.
