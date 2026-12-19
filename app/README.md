# Langgananku

Pelacak langganan digital berbahasa Indonesia. Catat streaming, musik, cloud, dan langganan lain beserta tagihannya. Semua data disimpan lokal di perangkat — tanpa akun, backend, atau koneksi internet.

## Fitur

- **Beranda** — total pengeluaran bulanan, tagihan terdekat, pengingat 3 hari sebelum jatuh tempo, grafik pengeluaran per kategori, filter status, dan daftar langganan.
- **Tambah / Ubah** — nama, biaya, kategori, siklus bulanan/tahunan, tanggal mulai, jumlah orang patungan, dan status aktif.
- **Detail** — biaya siklus, ekuivalen bulanan, patungan per orang, tanggal tagihan berikutnya, ubah, hapus, dan aktif/nonaktif.
- **Data lokal** — `shared_preferences`, tetap ada setelah aplikasi ditutup.
- **Bahasa Indonesia** — seluruh antarmuka dan format tanggal/rupiah.

## Aturan bisnis

| Aturan | Implementasi |
|---|---|
| Tagihan bulanan mengikuti tanggal mulai | Jika tanggal tidak ada di bulan berjalan, dipakai hari terakhir bulan itu |
| Ekuivalen bulanan tahunan | `round(biaya / 12)` |
| Patungan per orang | `ceil((biaya / jumlah orang) / 100) * 100` |
| Pengingat | Muncul saat tagihan tinggal 0–3 hari |
| Langganan nonaktif | Tidak dihitung ke total maupun grafik |

Contoh: mulai 31 Januari 2027 → tagihan 28 Februari 2027 → 31 Maret 2027. Tahunan Rp600.000 → Rp50.000/bulan. Rp186.000 dibagi 4 → Rp46.500/orang.

## Struktur

```
lib/
├── app.dart / main.dart
├── core/            # format rupiah & tanggal
├── data/            # Riverpod store, persistensi, data demo
├── domain/          # model langganan + aturan tagihan
├── features/
│   ├── home/
│   ├── form/
│   └── detail/
├── theme/
└── widgets/
```

- `lib/domain/billing.dart` — semua perhitungan tanggal dan uang.
- `lib/domain/subscription.dart` — model, enum, kategori, JSON.
- `lib/data/subscriptions_provider.dart` — state Riverpod + `shared_preferences`.
- `lib/features/` — Beranda, Tambah/Ubah, Detail.

## Menjalankan

```powershell
cd app
C:\flutter\bin\flutter.bat pub get
C:\flutter\bin\flutter.bat run -d chrome --dart-define=DEMO=true
```

Tanpa `--dart-define=DEMO=true`, aplikasi mulai dengan daftar kosong. Data demo tidak menimpa data pengguna yang sudah ada.

## Tes & analisis

```powershell
cd app
C:\flutter\bin\flutter.bat analyze
C:\flutter\bin\flutter.bat test
```

Hasil terakhir: **41/41 tes lulus**, `flutter analyze` bersih, dan build web release berhasil.

## Build

```powershell
cd app
C:\flutter\bin\flutter.bat build apk --release
C:\flutter\bin\flutter.bat build web --release
```

APK siap pasang disalin ke `dist/Langgananku.apk`.

## PWA — pasang di Home Screen iPhone

Build web adalah PWA: punya ikon sendiri, judul **Langgananku**, tampilan standalone (tanpa address bar Safari), dan splash screen iPhone.

1. Jalankan server LAN dari root project: `node tools/serve-lan.mjs app/build/web` (port 8090), pastikan iPhone dan laptop satu WiFi.
2. Di **Safari** iPhone buka `http://<IP-laptop>:8090/?demo=1#/`.
3. **Share → Add to Home Screen → Add**.
4. Buka dari ikon hijau “Rp” di Home Screen.

Ikon dan splash di-generate dari `tools/pwa/icon.svg` dengan `powershell -ExecutionPolicy Bypass -File tools/build-pwa-icons.ps1` (dari root project). Verifikasi PWA: `node tools/verify-pwa.mjs` setelah build web dan server LAN aktif.

## Screenshot

Screenshot UI ada di `../docs/screenshots/` (beranda, tambah, detail, beranda kosong).

## Promo

Bahan promosi (post Instagram, flyer A5, brosur trifold) ada di `../promo/`.
