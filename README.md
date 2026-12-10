# Coffee Supply Platform — G1 Fondasi

Aplikasi mobile pemesanan pasokan kopi untuk bisnis (kedai kopi, kafe, dan reseller) menggunakan **Flutter** dan **Provider** dengan desain **Material 3** bernuansa espresso, krem, dan hitam.

- **Nama**: Rahmad Izza Nur Latif
- **NIM**: A11.2024.15843
- **Domain**: Local Business Solutions
- **Gate**: G1 — Fondasi (P07)

## Cara Menjalankan

1. Pastikan Flutter SDK sudah terpasang (`flutter doctor`).
2. Jika folder platform (`android/`, `ios/`, `web/`) belum dibuat di direktori ini, jalankan sekali:
   ```bash
   flutter create . --project-name coffee_supply_platform
   ```
   *(Perintah ini hanya menambahkan folder platform tanpa menimpa `lib/` atau `pubspec.yaml`.)*
3. Unduh dependensi dan jalankan aplikasi:
   ```bash
   flutter pub get
   flutter run
   ```

## Struktur Proyek

- `lib/models/` — Model data `CoffeeProduct`, `CartItem`, dan `CoffeeOrder`.
- `lib/data/` — Sumber data awal terpisah (`coffee_seed_data.dart`).
- `lib/providers/` — State management in-memory (`CoffeeSupplyProvider`).
- `lib/theme/` — Tema Material 3 (espresso, krem, hitam).
- `lib/widgets/` — Komponen UI terpakai ulang & shell navigasi responsif.
- `lib/screens/` — 5 layar utama: Beranda, Katalog, Detail Produk, Keranjang & Checkout, Pesanan Saya.

## Daftar Periksa Gate 1 Sebelum Menyetor

- Buat tag Git setelah seluruh verifikasi selesai:
  ```bash
  git tag gate-1
  git push origin gate-1
  ```
- Unggah video demo 5 menit (unlisted) dan perbarui tautan di `CHANGELOG.md`.
