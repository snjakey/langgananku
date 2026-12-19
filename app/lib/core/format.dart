import 'package:intl/intl.dart';

const List<String> _namaBulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

const List<String> _namaBulanSingkat = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

const List<String> _namaHari = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

final NumberFormat _angka = NumberFormat.decimalPattern('id_ID');

/// Format rupiah tanpa desimal dan tanpa spasi, contoh: Rp54.000.
String formatRupiah(num value) => 'Rp${_angka.format(value.round())}';

String formatTanggalPendek(DateTime date) =>
    '${date.day} ${_namaBulanSingkat[date.month - 1]} ${date.year}';

String formatTanggalPanjang(DateTime date) =>
    '${_namaHari[date.weekday - 1]}, ${date.day} '
    '${_namaBulan[date.month - 1]} ${date.year}';

String formatBulanTahun(DateTime date) =>
    '${_namaBulanSingkat[date.month - 1]} ${date.year}';

String formatHariLagi(int days) {
  if (days <= 0) return 'Hari ini';
  if (days == 1) return 'Besok';
  return '$days hari lagi';
}

String formatPersen(double ratio) => '${(ratio * 100).round()}%';
