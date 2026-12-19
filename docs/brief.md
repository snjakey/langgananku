# Brief — Langgananku

**Nama aplikasi:** Langgananku
**Slug:** langgananku
**Platform target:** Android (Flutter) — lingkungan build saat ini Windows tanpa iOS simulator. Verifikasi UI dilakukan lewat golden/widget test dan build web.
**Bahasa antarmuka:** Indonesia
**Penyimpanan:** lokal di perangkat (`shared_preferences`), tanpa server/login.

## Masalah
Orang yang punya banyak langganan digital (streaming, musik, produktivitas, cloud) sulit tahu total pengeluaran bulanan, kapan tagihan berikutnya datang, dan berapa bagiannya saat patungan. Pencatatan manual di catatan HP cepat berantakan.

## Target pengguna
- Mahasiswa / pekerja muda 18–35 tahun yang punya 3–10 langganan digital.
- Pengguna yang berlangganan bareng teman/keluarga dan perlu tahu bagian per orang.

## Fitur inti
1. **Beranda** — total pengeluaran bulanan (hanya langganan aktif), kartu tagihan terdekat + pengingat 3 hari, grafik pengeluaran per kategori, daftar langganan aktif/nonaktif.
2. **Tambah/Ubah langganan** — nama, biaya, siklus bulanan/tahunan, tanggal mulai, jumlah orang patungan, status aktif.
3. **Detail langganan** — rincian biaya, ekuivalen biaya per bulan, biaya patungan per orang, tanggal tagihan berikutnya, ubah/hapus, aktifkan/nonaktifkan.
4. **Perhitungan otomatis** — tanggal tagihan bulanan mengikuti tanggal mulai (clamp ke hari terakhir bulan), biaya tahunan dibagi 12, patungan dibulatkan ke atas per Rp100.
5. **Pengingat lokal in-app** — badge "X hari lagi" pada 3 hari sebelum tagihan.
6. **Persistensi lokal** — data bertahan setelah app ditutup.

## Gaya visual
Modern-fresh: latar `#F5F7FB`, kartu putih radius 20, aksen mint `#10B981` dan navy `#0F172A`, tipografi Plus Jakarta Sans (fallback system), grafik batang berwarna lembut. Status bar & safe area ditampilkan di desain.

## Keputusan & asumsi
- Tidak perlu login; data perangkat.
- "Total pengeluaran bulanan" = jumlah biaya ekuivalen bulanan seluruh langganan **aktif** (bukan bagian patungan). Bagian per orang ditampilkan di detail.
- Biaya patungan per orang dihitung dari biaya siklus (bukan ekuivalen bulanan).
- Pengingat = indikator in-app, tanpa notifikasi push (tidak ada izin platform yang dibutuhkan).
- Kategori dipilih dari daftar tetap: Hiburan, Musik, Produktivitas, Cloud, Kesehatan, Lainnya.
- Mata uang Rupiah, tanpa desimal.
