# STATUS — Langgananku

Terakhir diperbarui: 19 Desember 2026 · 16:20 WIB

## Ringkasan
**Langgananku** adalah aplikasi pelacak langganan digital berbahasa Indonesia. Semua data disimpan lokal di perangkat dengan `shared_preferences`; tidak ada akun, backend, atau jaringan yang dibutuhkan. Dibangun dengan Flutter, Riverpod 3, go_router, dan Material 3.

- Platform: **Android + web (PWA)**
- **Demo publik (GitHub Pages):** **https://snjakey.github.io/langgananku/?demo=1**
- **Unduh APK (GitHub Releases v1.0.0):** **https://github.com/snjakey/langgananku/releases/download/v1.0.0/Langgananku.apk**
- Repo GitHub: **https://github.com/snjakey/langgananku**
- APK siap pasang (lokal): **`app/dist/Langgananku.apk`** (52,6 MB)
- Build web release (PWA): `app/build/web` — bisa di-*Add to Home Screen* di iPhone
- Dashboard builder: **http://localhost:4000**
- Aplikasi web (server statis): **http://localhost:8080/?demo=1#/**
- Aplikasi web dari iPhone (WiFi sama): **http://192.168.1.3:8090/?demo=1#/**

## PWA — pasang di Home Screen iPhone
Build web Langgananku sudah berupa **Progressive Web App**: ikon sendiri, judul **Langgananku**, tampilan *standalone* tanpa address bar Safari, dan splash screen untuk iPhone. Versi publik di-host di **GitHub Pages** (branch `gh-pages`, build `--base-href /langgananku/`): **https://snjakey.github.io/langgananku/?demo=1** — verifikasi PWA di URL publik 35/35 lulus.

| Komponen | Isi |
|---|---|
| `app/web/manifest.json` | `name`, `short_name`, `display: standalone`, `start_url: ./?demo=1`, ikon 192/512/1024 + maskable |
| `app/web/index.html` | Meta iOS (`apple-mobile-web-app-capable`, `apple-mobile-web-app-title`, `apple-mobile-web-app-status-bar-style`), `apple-touch-icon`, `apple-touch-startup-image`, `theme-color` |
| `app/web/icons/` | Ikon muncul di layar utama: `apple-touch-icon-180/167/152/120.png`, `Icon-192.png`, `Icon-512.png`, `Icon-1024.png`, maskable 192/512, favicon |
| `app/web/splash/` | 11 splash screen iPhone (ukuran layar 5,4"–6,9", portrait) |
| `tools/pwa/icon.svg` | Sumber ikon (kartu “Rp” + badge sinkronisasi, warna mint–navy aplikasi) |
| `tools/build-pwa-icons.ps1` | Generator ulang seluruh ikon & splash dari base 1024px |
| `tools/verify-pwa.mjs` | Verifikasi manifest, meta iOS, ikon, splash, service worker, dan installability di Chrome |

### Cara memasang di iPhone
1. Sambungkan laptop dan iPhone ke WiFi yang sama, lalu jalankan server LAN: `node tools/serve-lan.mjs app/build/web` (port 8090).
2. Buka **http://192.168.1.3:8090/?demo=1#/** di **Safari** iPhone.
3. Tekan tombol **Share** (kotak dengan panah ke atas) → **Add to Home Screen**.
4. Nama yang muncul **Langgananku** dengan ikon hijau “Rp” → tekan **Add**.
5. Buka dari ikon di Home Screen: aplikasi terbuka layar penuh dengan splash screen dan data demo.

Catatan: jika alamat IP laptop berubah, cek dengan `ipconfig` (IPv4 adapter Wi‑Fi) lalu pakai alamat itu. Server LAN bisa diakses setelah Node.js diizinkan lewat Windows Firewall (centang Private dan Public). Karena LAN memakai HTTP biasa (bukan HTTPS), service worker/offline hanya aktif saat dibuka lewat `localhost` atau hosting HTTPS; fitur install ke Home Screen tetap bekerja.

## APK Android
| Properti | Nilai |
|---|---|
| Nama file | `Langgananku.apk` |
| Ukuran | 52,6 MB (55.130.401 byte) |
| Package | `id.langgananku.langgananku` |
| Versi | 1.0.0 (versionCode 1) |
| minSdk / targetSdk | 24 / 36 (Android 7.0+) |
| Arsitektur | arm64-v8a, armeabi-v7a, x86_64 |
| Launcher | `id.langgananku.langgananku.MainActivity` |
| Tanda tangan | Android Debug (bawaan template Flutter) |
| SHA-256 | `896CBD7BBE2B92CB62B678921EC5326F784C337742E1A7D4217CAB7D47BE9097` |

Salinan unduhan lewat dashboard: `http://localhost:4000/files/.builder/artifacts/langgananku/Langgananku.apk`.

APK ini sudah bisa dipasang di HP untuk demo dan pengumpulan tugas. Karena memakai **debug key**, APK belum memenuhi syarat publikasi Play Store; untuk itu perlu keystore sendiri.

## Yang sudah dibangun
### Layar
| Layar | Isi |
|---|---|
| Beranda | Total pengeluaran bulanan, kartu tagihan terdekat + badge pengingat 3 hari, grafik per kategori, filter status, daftar langganan, FAB tambah |
| Tambah / Ubah | Nama, biaya dengan format ribuan, kategori, siklus bulanan/tahunan, date picker, stepper jumlah orang, switch aktif, validasi bahasa Indonesia |
| Detail | Header merek, status, biaya siklus, biaya per bulan, patungan per orang, tanggal tagihan berikutnya, pengingat, ubah, toggle aktif, hapus dengan konfirmasi |
| Beranda kosong | Onboarding dengan ilustrasi, CTA tambah langganan pertama, ringkasan privasi |

### Aturan bisnis (teruji)
- Tanggal tagihan bulanan mengikuti tanggal mulai dan di-clamp ke hari terakhir bulan (mis. mulai 31 → 28/29/30, lalu kembali ke 31 bulan berikutnya).
- Tagihan tahunan memakai bulan/tanggal mulai, aman untuk 29 Februari.
- Ekuivalen bulanan langganan tahunan = `round(biaya / 12)`.
- Total bulanan hanya menjumlahkan langganan **aktif**.
- Patungan per orang = `ceil((biaya / jumlah orang) / 100) * 100`, minimal 1 orang.
- Pengingat muncul saat tagihan 0–3 hari lagi.
- Grafik kategori memakai ekuivalen bulanan, hanya langganan aktif.

### Data & arsitektur
- `app/lib/domain/billing.dart` — seluruh perhitungan tanggal dan uang.
- `app/lib/domain/subscription.dart` — model, enum, kategori, merek, JSON.
- `app/lib/data/subscriptions_provider.dart` — Riverpod store + persistensi.
- `app/lib/data/demo_data.dart` — 7 langganan contoh; total **Rp415.900**, Netflix jatuh tempo **3 hari lagi**.
- Data demo hanya aktif dengan `?demo=1` (web) atau `--dart-define=DEMO=true`, dan tidak menimpa data pengguna yang sudah ada.

## Screenshot
Screenshot UI asli dari build web release (tampilan sama dengan APK) ada di `docs/screenshots/`:

| File | Layar |
|---|---|
| `docs/screenshots/beranda.png` | Beranda dengan data |
| `docs/screenshots/tambah.png` | Form tambah langganan |
| `docs/screenshots/detail.png` | Detail langganan |
| `docs/screenshots/beranda-kosong.png` | Beranda kosong |

## Hasil tes
**41 / 41 lulus** (`flutter test`), **`flutter analyze` bersih** (No issues found). Empat tes terakhir memakai angka persis dari contoh uji spesifikasi (31 Jan 2027, Rp600.000, Rp186.000/4 orang, 7→10 Des).

Verifikasi PWA ada di `.builder/artifacts/pwa/pwa-report.json` (dihasilkan `node tools/verify-pwa.mjs`): **35/35 cek lulus** — manifest terbaca tanpa error, Chrome melaporkan **0 installability error**, semua ikon (180/167/152/120, 192/512/1024, maskable, favicon) dan 11 splash screen valid. Catatan: Flutter 3.47+ tidak lagi mendaftarkan service worker caching; `flutter_service_worker.js` yang dihasilkan hanya worker pembersih SW lama, dan installability tetap lolos.

| Flow | Platform | Status | Bukti |
|---|---|---|---|
| beranda | widget | pass | `app/test/goldens/home.png` |
| tambah | widget | pass | `app/test/goldens/form.png` |
| detail | widget | pass | `app/test/goldens/detail.png` |
| validasi | widget | pass | `app/test/goldens/form.png` |
| ubah | widget | pass | `app/test/goldens/form.png` |
| hapus | widget | pass | `app/test/goldens/detail.png` |
| toggle | widget | pass | `app/test/goldens/detail.png` |
| beranda | web | pass | `.builder/artifacts/build/web/home.png` |
| tambah | web | pass | `.builder/artifacts/build/web/form.png` |
| detail | web | pass | `.builder/artifacts/build/web/detail.png` |
| beranda kosong | web | pass | `.builder/artifacts/build/web/empty.png` |
| contoh uji spesifikasi | unit | pass | `app/test/domain/billing_test.dart` |

Unit test mencakup seluruh aturan bisnis dan penyimpanan; widget test mencakup alur tambah, ubah, hapus, toggle, validasi, dan keadaan kosong. Tes web adalah verifikasi render build release di Chrome, bukan simulasi klik E2E.

## Keterbatasan lingkungan
Mesin ini Windows dan tidak memiliki emulator Android, perangkat fisik, Maestro, Xcode, atau `pm2`:
- APK sudah dibangun memakai Android SDK 36 + JDK 17 + NDK 28 yang dipasang sementara di folder temp.
- E2E di emulator/perangkat belum dijalankan; verifikasi UI dilakukan lewat 41 tes Flutter, golden screenshot, dan screenshot build web asli.
- Dashboard dan server web dijalankan sebagai proses Node biasa (bukan `pm2`).
- Target iOS tidak tersedia karena bukan macOS.

## Cara menjalankan
### Memasang APK di HP
1. Salin `app/dist/Langgananku.apk` ke HP (kabel USB, Google Drive, atau WhatsApp).
2. Buka file APK di HP.
3. Izinkan **Install unknown apps** untuk aplikasi yang membuka file tersebut.
4. Tekan **Install**, lalu buka **Langgananku**.

### Aplikasi di Windows
```powershell
cd app
C:\flutter\bin\flutter.bat pub get
C:\flutter\bin\flutter.bat run -d chrome --dart-define=DEMO=true
```
Atau buka build web yang sudah ada:
```powershell
cd <root-project>
node tools/serve-web.mjs app/build/web
# buka http://localhost:8080/?demo=1#/
```
Build ulang:
```powershell
cd app
C:\flutter\bin\flutter.bat build web --release
C:\flutter\bin\flutter.bat build apk --release
```
### Tes & analisis
```powershell
cd app
C:\flutter\bin\flutter.bat analyze
C:\flutter\bin\flutter.bat test
```
### Dashboard
```powershell
cd <root-project>
node dashboard/server.mjs --project "<root-project>"
# buka http://localhost:4000
```
Dashboard menampilkan pipeline, desain, perbandingan desain vs hasil, PRD, tes, log, riwayat git, dan semua output.

## Output
| Jenis | Judul | Lokasi |
|---|---|---|
| PRD | PRD | `docs/PRD.md` |
| Desain | Desain UI | `design/` |
| App | Build Web (PWA) | `app/build/web` |
| PWA | Ikon Home Screen iPhone | `app/web/icons/apple-touch-icon-180.png` |
| APK | Langgananku APK | `app/dist/Langgananku.apk` |
| Screenshot | Screenshot UI | `docs/screenshots/` |
| Promo | Post Instagram 1080 | `promo/out/post-1080.png` |
| Promo | Flyer A5 (PDF) | `promo/out/flyer-a5.pdf` |
| Promo | Brosur Trifold A4 (PDF) | `promo/out/brosur-trifold.pdf` |
| Promo | Copy Promosi | `promo/copy.md` |
| Report | Laporan akhir | `docs/STATUS.md` |

## Issue tersisa
Tidak ada issue fungsional yang terbuka. Risiko yang perlu diketahui:
1. E2E Maestro belum dijalankan karena tidak ada emulator/perangkat di lingkungan ini.
2. APK memakai debug key; buat keystore dan `signingConfig` sendiri sebelum publikasi Play Store.
3. Data demo memakai tanggal tetap relatif terhadap 14 Desember 2026; setelah tanggal itu perhitungan tetap benar, tetapi teks demo “3 hari lagi” hanya contoh.

## Langkah berikutnya
1. Pasang APK di HP dan uji alur tambah → detail → toggle → hapus.
2. Jalankan flow Maestro di emulator untuk validasi interaksi native.
3. Buat keystore release bila ingin mengunggah ke Play Store.
4. Publikasikan build web ke hosting statis bila ingin tautan promo langsung.
