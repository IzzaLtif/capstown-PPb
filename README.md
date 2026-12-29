# Coffee Supply Platform — G3 Arsitektur & Kualitas

Aplikasi mobile/web pemesanan pasokan kopi B2B (**Flutter + Provider + REST HTTP + Offline-First + Fitur Perangkat Lokasi & Kamera/Galeri + Automated Tests**).

- **Nama**: Rahmad Izza Nur Latif
- **NIM**: A11.2024.15843
- **Gate**: G3 — Arsitektur & Kualitas (P13)

## 1. Jalankan Backend REST API Lokal

```bash
node backend/server.js
```

## 2. Jalankan Aplikasi Flutter

```bash
flutter create . --project-name coffee_supply_platform
flutter pub get
flutter run -d chrome
```
*(Untuk Android Emulator gunakan `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080`. Untuk izin perangkat Android, pastikan izin lokasi dan kamera ditambahkan di `android/app/src/main/AndroidManifest.xml` — lihat bagian 4 di bawah.)*

## 3. Jalankan Test & Cek Coverage (>= 70%)

```bash
flutter test --coverage
```

Untuk melihat persentase coverage di Windows PowerShell (tanpa perlu `lcov`):
```powershell
$hit = (Select-String -Path coverage/lcov.info -Pattern '^LH:' | ForEach-Object { [int]($_ -replace 'LH:', '') } | Measure-Object -Sum).Sum
$found = (Select-String -Path coverage/lcov.info -Pattern '^LF:' | ForEach-Object { [int]($_ -replace 'LF:', '') } | Measure-Object -Sum).Sum
"{0:N2}% ({1}/{2} baris)" -f (($hit / $found) * 100), $hit, $found
```

## 4. Izin Android (`android/app/src/main/AndroidManifest.xml`)

Jika menjalankan di Android Emulator / HP fisik, tambahkan baris berikut di dalam tag `<manifest>` sebelum `<application>`:
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.CAMERA" />
```

## 5. Push ke GitHub & Tag

```powershell
git add .
git commit -m "feat: implementasi G3 Arsitektur, Kualitas, Device Features, dan Tests"
git tag -f gate-3
git tag -f g3
git push origin main
git push -f origin gate-3 g3
```
