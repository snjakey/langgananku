# PRD — Langgananku

Versi 1.0 · 14 Desember 2026 · Flutter + Riverpod + go_router + shared_preferences

## 1. Ringkasan
Langgananku adalah aplikasi mobile untuk mencatat langganan digital, menghitung total pengeluaran bulanan, menampilkan tagihan terdekat, dan membagi biaya patungan secara adil. Semua data disimpan lokal di perangkat dan antarmuka sepenuhnya berbahasa Indonesia.

## 2. Target pengguna
- Mahasiswa dan pekerja muda dengan 3–10 langganan digital.
- Pengguna patungan dengan teman, pasangan, atau keluarga.
- Pengguna yang ingin kontrol pengeluaran tanpa membuat akun.

## 3. User stories
1. Sebagai pengguna, saya ingin melihat total pengeluaran bulanan dari semua langganan aktif agar tahu beban biaya saya.
2. Sebagai pengguna, saya ingin melihat tagihan terdekat dan peringatan 3 hari sebelum jatuh tempo agar tidak lupa.
3. Sebagai pengguna, saya ingin menambah langganan dengan nama, biaya, siklus, tanggal mulai, jumlah orang, dan status.
4. Sebagai pengguna, saya ingin melihat biaya per bulan serta bagian patungan per orang agar bisa menagih teman.
5. Sebagai pengguna, saya ingin mengubah, menghapus, dan menonaktifkan langganan tanpa kehilangan riwayat data lain.
6. Sebagai pengguna, saya ingin melihat grafik pengeluaran per kategori agar tahu pos pengeluaran terbesar.

## 4. Daftar layar

| id | Nama | Tujuan | Komponen | Navigasi |
|---|---|---|---|---|
| `home` | Beranda | Ringkasan pengeluaran & daftar langganan | Hero total bulanan, kartu tagihan terdekat + badge pengingat, grafik kategori, filter/chip status, kartu langganan, FAB tambah | Tap kartu → `detail`; FAB → `form` |
| `form` | Tambah/Ubah | Input data langganan | Field nama, biaya (numeric), segmented siklus, date picker mulai, stepper orang patungan, switch aktif, tombol simpan | Simpan → `home`; batal → kembali |
| `detail` | Detail | Rincian & aksi | Header nama/ikon/kategori, status, biaya siklus, biaya per bulan, patungan per orang, tagihan berikutnya, pengingat, tombol ubah/hapus, toggle aktif | Ubah → `form`; hapus → konfirmasi → `home` |
| `empty` | Beranda kosong | Onboarding saat belum ada data | Ilustrasi, teks ajakan, tombol tambah | Tambah → `form` |

## 5. Alur pengguna utama (basis tes)
**A. Tambah langganan**
Beranda → tap FAB → isi "Spotify Premium", biaya 54.900, siklus bulanan, mulai hari ini, 3 orang → simpan → beranda menampilkan langganan baru dan total bertambah.

**B. Patungan & biaya bulanan tahunan**
Tambah "Canva Pro" biaya 1.299.000, siklus tahunan, 2 orang → detail menampilkan biaya per bulan Rp108.250 dan patungan per orang Rp649.500.

**C. Aktif/nonaktif**
Detail "Netflix" → tap toggle nonaktif → beranda mengeluarkan Netflix dari total bulanan dan memindahkannya ke bagian nonaktif.

**D. Ubah**
Detail → Ubah → ganti biaya/nama → simpan → detail menampilkan nilai baru.

**E. Hapus**
Detail → Hapus → konfirmasi → kembali ke beranda tanpa item tersebut, data tersimpan permanen.

**F. Pengingat**
Langganan dengan tagihan ≤ 3 hari lagi menampilkan badge "X hari lagi" di kartu tagihan terdekat.

## 6. Aturan bisnis (kontrak)
- **Tanggal tagihan bulanan**: hari sama dengan tanggal mulai. Jika bulan tujuan tidak punya hari itu (mis. mulai 31), pakai hari terakhir bulan tersebut. Jika tanggal mulai di masa depan, tagihan pertama = tanggal mulai. Jika sudah lewat, maju ke bulan berikutnya.
- **Tanggal tagihan tahunan**: bulan dan tanggal mulai, clamp ke hari terakhir Februari untuk 29 Feb.
- **Biaya bulanan langganan tahunan** = `round(biaya / 12)` rupiah. Bulanan = biaya.
- **Total bulanan** = Σ biaya bulanan langganan berstatus aktif. Nonaktif tidak dihitung.
- **Patungan per orang** = `ceil((biaya / jumlah orang) / 100) * 100`; jumlah orang minimal 1.
- **Pengingat** muncul bila selisih hari tagihan berikutnya 0–3 hari.
- **Grafik kategori** = Σ biaya bulanan per kategori, hanya langganan aktif.
- Semua nilai uang disimpan sebagai integer rupiah.

## 7. Model data
Disimpan sebagai JSON array di `shared_preferences` key `subscriptions_v1`.

| Field | Tipe | Aturan |
|---|---|---|
| `id` | String | unik, timestamp + counter |
| `name` | String | wajib, 1–60 karakter |
| `cost` | int | wajib, > 0, rupiah |
| `cycle` | String | `monthly` \| `yearly` |
| `startDate` | String | ISO `yyyy-MM-dd`, wajib |
| `people` | int | 1–20 |
| `category` | String | `hiburan` \| `musik` \| `produktivitas` \| `cloud` \| `kesehatan` \| `lainnya` |
| `isActive` | bool | default true |

Tidak ada backend/Supabase pada versi ini karena requirement eksplisit: data tersimpan di perangkat.

## 8. Non-goals
- Login/akun, sinkronisasi cloud, multi-device.
- Notifikasi push sistem (pengingat hanya in-app).
- Riwayat pembayaran/transaksi.
- Mata uang selain Rupiah.
- Integrasi pembayaran.

## 9. Asumsi
- Pengguna mengisi tanggal mulai sebagai tanggal langganan pertama dimulai.
- Grafik kategori cukup 6 kategori tetap.
- Data contoh (demo) hanya untuk screenshot promosi, bukan data pengguna.
- Dark mode tidak termasuk v1; desain terang.

## 10. Definisi selesai
- Semua layar di atas berjalan dan sesuai desain.
- Unit test untuk seluruh aturan bisnis dan widget test untuk alur tambah/ubah/hapus/toggle lulus.
- `flutter analyze` bersih.
- Data bertahan setelah app dibuka ulang.
