# Changelog

Semua perubahan penting pada proyek **Coffee Supply Platform** dicatat di berkas ini.

## [gate-1] - 2026-12-09

- **Alur utama pemesanan pasokan kopi utuh**: Pengguna dapat menelusuri Beranda dan Katalog, membuka Detail Produk (memilih level roast, ukuran kemasan, dan jumlah kg), menambahkan ke Keranjang, mengisi form pengiriman tervalidasi, dan melakukan Checkout hingga pesanan baru muncul di layar Pesanan Saya.
- **Navigasi konsisten lintas 5 layar**: Implementasi `ResponsiveShell` dengan `NavigationBar` (ponsel) dan `NavigationRail` (tablet/layar lebar) untuk Beranda, Katalog, Keranjang, dan Pesanan, serta navigasi terarah ke Detail Produk.
- **Pemisahan data dan tampilan**: Data katalog dan pesanan awal disimpan terpisah di `lib/data/coffee_seed_data.dart` dan dikelola melalui `CoffeeSupplyProvider` (`ChangeNotifier` + `Provider`) sehingga widget UI tidak menyusun data secara langsung.
- **Tata letak responsif & aman skala teks 150%**: Mendukung ponsel potret, ponsel landscape (kontainer dapat digulir tanpa overflow), jendela lebar/tablet (`ConstrainedBox` lebar maksimum dan grid adaptif), serta toleran terhadap skala teks 150% dan validasi masukan kosong/aneh.
- **Video Demo G1 (Unlisted, 5 Menit)**: [Tambahkan tautan video YouTube unlisted Anda di sini]
