# Changelog

Semua perubahan penting pada proyek **Coffee Supply Platform** dicatat di berkas ini.

## [gate-3] - 2026-12-29

### Ringkasan Fitur
- **State terpusat & refaktor domain**: Validasi form dipisahkan ke `lib/core/validators.dart` (`AppValidators`), operasi perangkat diisolasi di `lib/services/device_feature_service.dart`, dan state aplikasi dipusatkan di `AuthProvider` serta `CoffeeSupplyProvider` (`MultiProvider`). `setState` hanya tersisa untuk state lokal satu widget (toggle tampilkan password, tab Masuk/Daftar, dan pilihan varian produk sebelum ditambah ke keranjang).
- **Fitur Perangkat 1 — Lokasi GPS (`geolocator`)**: Digunakan langsung di form Pengiriman (`CartScreen`) melalui tombol **Gunakan Lokasi Saat Ini** untuk mengisi koordinat/alamat pengiriman kedai kopi. Menangani layanan lokasi mati, izin ditolak (`denied`), izin ditolak permanen (`deniedForever`), dan platform tidak mendukung tanpa crash.
- **Fitur Perangkat 2 — Kamera / Galeri (`image_picker`)**: Digunakan langsung di form Checkout (`CartScreen`) untuk melampirkan **foto bukti pembayaran / tampak depan kedai** ke pesanan (`attachmentName`). Menangani izin ditolak, pengguna membatalkan pemilihan, dan perangkat tanpa kamera tanpa crash.
- **Pengujian Otomatis (Unit & Widget Test)**: Menambahkan rangkaian test bermakna di folder `test/` (validator, formatter, model JSON, REST API + klasifikasi error 401/400/500/network, state provider + antrean offline + sync, serta widget test untuk `ProductDetailScreen`, `CartScreen`, `FailureBanner`, dan `OrderCard`).

### Keputusan Arsitektur (Pengelolaan State)
- **Apa yang dipilih**: `Provider` (`ChangeNotifier` + `MultiProvider`) dipadukan dengan pemisahan service (`RestApiService`, `LocalStorageService`, `SecureTokenStorage`, `DeviceFeatureService`) dan validator murni (`AppValidators`). Pilihan ini menjaga kode tetap mudah dibaca, minim boilerplate, dan seluruh dependensi dapat di-mock saat pengujian.
- **Apa yang ditolak**:
  - `setState` lintas layar (rawan data tidak sinkron antara Katalog, Keranjang, dan Pesanan).
  - `BLoC` penuh dengan banyak kelas event/state (menambah kompleksitas dan kode berulang untuk cakupan 5 layar saat ini).
- **Apa yang berubah jika aplikasi tumbuh 10× lipat**: Migrasi bertahap ke `Riverpod` (untuk dependency injection yang compile-safe, scoping rebuild lebih halus, dan caching asinkron otomatis), pemisahan lapisan `domain/usecases` + `data/repositories`, serta penggunaan basis data terstruktur (`drift`/SQLite native) dengan sinkronisasi dua arah berbasis *delta sync* dan *background worker*.

### Pengujian & Bukti Test Pernah Gagal
- Perintah dijalankan: `flutter test --coverage`
- Cakupan target: `>= 70%`
- Bukti verifikasi negatif (kode dirusak sengaja): [Catat singkat setelah Anda uji, contoh: mengubah batas panjang alamat di `lib/core/validators.dart` dari `< 10` menjadi `< 2`, menjalankan `flutter test` hingga test validasi gagal, lalu mengembalikan ke `< 10` hingga seluruh test lulus.]

### Deklarasi AI
- **Alat yang digunakan**: Gemini (asisten AI).
- **Peran AI**: Membantu merancang pemisahan validator, integrasi `geolocator` dan `image_picker` dengan penanganan izin/error, penyusunan unit test dan widget test dengan mock, serta perapian dokumentasi `CHANGELOG.md`.
- **Satu saran AI yang ditolak beserta alasan**: AI sempat menyarankan migrasi dari `Provider` + `SharedPreferences` ke `Riverpod` + `freezed` + `sqflite`. Saran ini ditolak karena: (1) migrasi ke `Riverpod` + `freezed` menimbulkan kode generator (*build_runner*) dan risiko regresi besar menjelang pengumpulan G3 tanpa menambah nilai fungsi langsung untuk 5 layar, dan (2) `sqflite` membutuhkan driver tambahan agar bisa dijalankan di Chrome/Windows saat demo, sedangkan `SharedPreferences` + `flutter_secure_storage` sudah terbukti lintas platform sejak G2.
- **Verifikasi mandiri**: Seluruh test (`flutter test --coverage`), skenario izin perangkat ditolak/dicabut, serta rekaman video demo dijalankan dan diperiksa langsung oleh mahasiswa.

### Video Demo
- Video Demo 5 Menit (YouTube Unlisted): [Tempel URL YouTube Unlisted G3 di sini]

## [gate-2] - 2026-12-21

### Ringkasan Fitur
- Integrasi REST API (`package:http`) untuk produk dan pesanan (`GET`, `POST`, `DELETE`).
- Autentikasi daftar & masuk dengan persistensi token aman (`flutter_secure_storage`).
- Cache lokal dan antrean perubahan offline (*outbox*) via `SharedPreferences`.
- Klasifikasi kegagalan terpisah: jaringan, sesi berakhir (401), dan data ditolak server (4xx).

### Strategi Konflik
- **Outbox-First lalu Server-Wins saat Refresh**, idempotensi `POST /orders` berbasis ID klien, penghapusan bersih untuk draft offline dan respons `404`, serta penonaktifan operasi `4xx` agar antrean tidak macet.

## [gate-1] - 2026-12-09

### Ringkasan Fitur
- Alur utama pemesanan kopi utuh lintas 5 layar responsif dengan tema Material 3.
