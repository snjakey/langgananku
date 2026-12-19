# Langgananku — Pelacak Langganan Digital

Aplikasi Flutter berbahasa Indonesia untuk mencatat langganan digital (streaming, musik, cloud, produktivitas, kesehatan) beserta tanggal tagihannya. Semua data disimpan lokal di perangkat dengan `shared_preferences` — tanpa akun, backend, atau koneksi internet.

**Flutter 3.47 · Android + Web (PWA) · 41/41 tes lulus · `flutter analyze` bersih**

## Coba langsung

- **Web / PWA online:** <https://snjakey.github.io/langgananku/?demo=1> — bisa dibuka dari iPhone, Android, atau laptop mana pun. Di iPhone bisa **Share → Add to Home Screen**.
- **Unduh APK Android (52,6 MB):** <https://github.com/snjakey/langgananku/releases/download/v1.0.0/Langgananku.apk> · halaman [Releases v1.0.0](https://github.com/snjakey/langgananku/releases/tag/v1.0.0)

## Screenshot

| Beranda | Tambah / Ubah | Detail | Beranda kosong | Ikon PWA iPhone |
|---|---|---|---|---|
| <img src="docs/screenshots/beranda.png" width="200" alt="Beranda"> | <img src="docs/screenshots/tambah.png" width="200" alt="Tambah langganan"> | <img src="docs/screenshots/detail.png" width="200" alt="Detail langganan"> | <img src="docs/screenshots/beranda-kosong.png" width="200" alt="Beranda kosong"> | <img src="docs/screenshots/ikon-pwa.png" width="140" alt="Ikon PWA"> |

## Fitur

- **Beranda** — total pengeluaran bulanan, kartu tagihan terdekat dengan pengingat, grafik pengeluaran per kategori, filter status, daftar langganan, dan tombol tambah.
- **Tambah / Ubah** — nama, biaya, kategori, siklus bulanan/tahunan, tanggal mulai, jumlah orang patungan, dan status aktif. Validasi berbahasa Indonesia.
- **Detail** — biaya siklus, ekuivalen bulanan, patungan per orang, tanggal tagihan berikutnya, pengingat, ubah, hapus dengan konfirmasi, serta aktifkan/nonaktifkan.
- **Pengingat** — muncul saat tagihan tinggal 0–3 hari lagi.
- **Grafik kategori (bonus)** — total ekuivalen bulanan per kategori untuk langganan aktif.
- **Data lokal** — seluruh perubahan tersimpan otomatis di perangkat.
- **Android + PWA** — APK release dan build web yang bisa di-*Add to Home Screen* di iPhone.

## Aturan bisnis

| Aturan | Implementasi |
|---|---|
| Tagihan bulanan mengikuti tanggal mulai | Jika tanggal tidak ada di bulan berjalan, dipakai hari terakhir bulan itu |
| Tagihan tahunan | Bulan dan tanggal mulai, aman untuk 29 Februari |
| Ekuivalen bulanan langganan tahunan | `round(biaya / 12)` |
| Patungan per orang | `ceil((biaya / jumlah orang) / 100) * 100` |
| Pengingat | Muncul saat tagihan tinggal 0–3 hari |
| Langganan nonaktif | Tidak dihitung ke total maupun grafik |

Contoh: mulai 31 Januari 2027, bulanan → tagihan 28 Februari 2027 → 31 Maret 2027 · Tahunan Rp600.000 → Rp50.000/bulan · Rp186.000 dibagi 4 orang → Rp46.500/orang · Tagihan 10 Des, hari ini 7 Des → pengingat muncul.

Semua contoh di atas diuji dengan angka persis di [`app/test/domain/billing_test.dart`](app/test/domain/billing_test.dart).

## Struktur repo

```
langgananku/
├── app/                  # project Flutter (lib/, test/, android/, web/, pubspec.yaml)
├── docs/                 # laporan, PRD, brief, screenshot
├── design/               # desain UI (HTML + PNG)
├── promo/                # bahan promosi (post, flyer, brosur)
├── tools/                # server web/LAN, generator ikon PWA, verifikasi
└── dashboard/            # dashboard builder lokal
```

Struktur `app/lib/`:

```
lib/
├── main.dart / app.dart / router.dart
├── core/                 # format rupiah & tanggal, tema
├── domain/               # subscription.dart (model) + billing.dart (aturan bisnis)
├── data/                 # Riverpod store, persistensi shared_preferences, data demo
├── features/
│   ├── home/             # beranda
│   ├── form/             # tambah / ubah
│   └── detail/           # detail
└── widgets/              # komponen bersama
```

## Menjalankan

```powershell
cd app
C:\flutter\bin\flutter.bat pub get
C:\flutter\bin\flutter.bat run -d chrome --dart-define=DEMO=true
```

Tanpa `--dart-define=DEMO=true`, aplikasi dimulai dengan daftar kosong. Data demo juga bisa diaktifkan lewat `?demo=1` pada build web.

## Tes

```powershell
cd app
C:\flutter\bin\flutter.bat analyze
C:\flutter\bin\flutter.bat test
```

Hasil: **41/41 tes lulus** (unit test aturan tagihan & penyimpanan, widget test alur tambah/ubah/hapus/toggle/validasi, golden screenshot) dan analyze tanpa isu.

## Build

```powershell
cd app
C:\flutter\bin\flutter.bat build apk --release   # app/dist/Langgananku.apk (tidak di-commit)
C:\flutter\bin\flutter.bat build web --release   # app/build/web (PWA)
```

APK release ditandatangani dengan debug key bawaan Flutter — cukup untuk demo/pengumpulan tugas, belum untuk publikasi Play Store.

## PWA di iPhone (Add to Home Screen)

Build web sudah berupa PWA: ikon sendiri, judul **Langgananku**, tampilan standalone tanpa address bar Safari, dan splash screen iPhone.

**Online (tanpa laptop):** buka <https://snjakey.github.io/langgananku/?demo=1> di **Safari** iPhone → **Share → Add to Home Screen → Add**. Halaman ini di-host di GitHub Pages (branch `gh-pages`).

**Lokal (satu WiFi):**

```powershell
node tools/serve-lan.mjs app/build/web     # port 8090, bisa diakses dari WiFi yang sama
```

Lalu di **Safari** iPhone buka `http://<IP-laptop>:8090/?demo=1#/` → **Share → Add to Home Screen → Add**.

## Dokumentasi

- [Laporan akhir & status](docs/STATUS.md)
- [PRD](docs/PRD.md)
- [Brief](docs/brief.md)
- [Screenshot](docs/screenshots/)
- [Desain UI](design/)
- [Bahan promosi](promo/)
