# Coffee Supply Platform — G2 Data

Aplikasi mobile/web pemesanan pasokan kopi untuk bisnis (**Flutter + Provider + REST HTTP + Penyimpanan Lokal Offline-First**).

- **Nama**: Rahmad Izza Nur Latif
- **NIM**: A11.2024.15843
- **Gate**: G2 — Data (P10)

## 1. Jalankan Backend REST API Lokal

Folder `backend/` berisi server REST API ringan tanpa dependensi tambahan (cukup Node.js):

```bash
node backend/server.js
```

Server berjalan di `http://127.0.0.1:8080` (data tersimpan di `backend/data.json` yang diabaikan oleh `.gitignore`).

## 2. Jalankan Aplikasi Flutter

1. Jika folder platform (`android/`, `ios/`, `web/`) belum dibuat di folder ini, jalankan sekali:
   ```bash
   flutter create . --project-name coffee_supply_platform
   ```
2. Unduh dependensi dan jalankan:
   ```bash
   flutter pub get
   flutter run
   ```
   - Untuk **Chrome / Windows**: default `API_BASE_URL` sudah mengarah ke `http://127.0.0.1:8080`.
   - Untuk **Android Emulator**: arahkan ke `10.0.2.2`:
     ```bash
     flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
     ```
   - Untuk **HP fisik (Wi-Fi yang sama)** atau server eksternal:
     ```bash
     flutter run --dart-define=API_BASE_URL=http://IP_LAPTOP_ANDA:8080
     ```

## 3. Skenario Verifikasi Mandiri G2

- **Tidak ada rahasia di repo**: Tidak ada API key di kode; URL server dikonfigurasi lewat `--dart-define`.
- **Persistensi Login**: Daftar/Masuk → tutup aplikasi → buka ulang → pengguna tetap dalam keadaan masuk (token disimpan di `FlutterSecureStorage`).
- **Offline Baca & Tulis**: Matikan jaringan / nyalakan mode pesawat → data lama masih terbaca → buat pesanan atau hapus pesanan saat offline → nyalakan jaringan lagi → tekan **Sinkronkan Sekarang** (atau buka Pesanan) → perubahan tersinkron ke server.
- **Token Rusak (401)**: Di tab **Akun**, tekan **Simulasi Token Rusak (Uji 401)** lalu muat ulang Pesanan → aplikasi menampilkan pesan sesi berakhir (bukan "terjadi kesalahan").
- **Server Mati**: Hentikan `node backend/server.js` (`Ctrl+C`) → muat ulang Pesanan → aplikasi tidak crash dan menampilkan pesan kegagalan jaringan.
