# Changelog

Semua perubahan penting pada proyek **Coffee Supply Platform** dicatat di berkas ini.

## [gate-1] - 2026-12-05

### Ringkasan Fitur

- **Alur utama pemesanan pasokan kopi utuh**: Pengguna dapat menelusuri Beranda dan Katalog, membuka Detail Produk (memilih level roast, ukuran kemasan, dan jumlah kg), menambahkan ke Keranjang, mengisi form pengiriman tervalidasi, dan melakukan Checkout hingga pesanan baru muncul di Pesanan Saya.
- **Navigasi konsisten lintas 5 layar**: Beranda, Katalog, Keranjang, Pesanan (melalui `ResponsiveShell`), serta Detail Produk.
- **Validasi form & penanganan masukan**: Kolom pencarian toleran terhadap kata kunci kosong maupun karakter khusus; form pengiriman di Keranjang memvalidasi nama bisnis/penerima dan alamat sebelum checkout.

### Keputusan Teknis

- **Pemisahan data dari tampilan**: Data katalog dan pesanan awal disimpan terpisah di `lib/data/coffee_seed_data.dart` dan dikelola in-memory melalui `CoffeeSupplyProvider` (`ChangeNotifier` + `Provider`), sehingga widget UI tidak menyusun data langsung di dalam dirinya.
- **Tata letak responsif 3 konfigurasi & skala teks 150%**: Menggunakan `ResponsiveShell` (`NavigationBar` pada ponsel, `NavigationRail` pada layar lebar >= 600dp), `ConstrainedBox(maxWidth: 1080)` agar teks tidak membentang terlalu lebar, serta `Wrap` dan kontainer tanpa tinggi tetap agar tetap terbaca pada landscape dan skala teks 150%.
- **Tema Material 3**: Menggunakan palet warna espresso, krem, dan hitam di `lib/theme/app_theme.dart` sesuai sketsa wireframe.

### Deklarasi AI

- **Alat yang digunakan**: Gemini, claude, chat gpt (asisten AI).
- **Peran AI**: Membantu menerjemahkan spesifikasi `capstone-deklarasi.docx`, sketsa wireframe 5 layar, dan panduan `G1_Fondasi.md` ke dalam struktur proyek Flutter (`models`, `data`, `providers`, `widgets`, `screens`, `theme`), serta membantu penyelesaian kendala Git saat unggah ke GitHub.
- **Verifikasi mandiri**: Seluruh kode dijalankan, diuji alur utamanya, serta diperiksa tampilannya pada orientasi potret, landscape, jendela lebar, dan skala teks 150% oleh mahasiswa sebelum pengumpulan.

### Video Demo

- Video Demo 5 Menit (YouTube Unlisted): [https://youtu.be/YHAXWiMaxIE]
