/// Aturan bisnis murni untuk perhitungan langganan.
///
/// Semua fungsi menerima tanggal "hari ini" secara eksplisit agar mudah diuji
/// dan deterministik.
library;

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// Tanggal pada [year]-[month] dengan hari yang di-clamp ke akhir bulan.
DateTime _clampedDate(int year, int month, int day) {
  final lastDay = daysInMonth(year, month);
  return DateTime(year, month, day > lastDay ? lastDay : day);
}

/// Biaya ekuivalen per bulan. Langganan tahunan dibagi 12 dan dibulatkan ke
/// rupiah terdekat.
int monthlyCost(int cost, {required bool isYearly}) {
  if (!isYearly) return cost;
  return (cost / 12).round();
}

/// Biaya patungan per orang, dibulatkan ke atas ke kelipatan Rp100.
int perPersonCost(int cost, int people) {
  final count = people < 1 ? 1 : people;
  return (cost / count / 100).ceil() * 100;
}

/// Tanggal tagihan berikutnya berdasarkan tanggal mulai.
///
/// - Bulanan: hari yang sama, di-clamp ke hari terakhir bulan tersebut.
/// - Tahunan: bulan & hari yang sama, di-clamp untuk 29 Februari.
/// - Jika tanggal mulai di masa depan, tagihan pertama adalah tanggal mulai.
/// - Jika tanggal jatuh tempo sudah lewat (sebelum hari ini), maju satu siklus.
DateTime nextBillingDate({
  required DateTime startDate,
  required bool isYearly,
  required DateTime today,
}) {
  final start = dateOnly(startDate);
  final now = dateOnly(today);

  if (start.isAfter(now)) return start;

  if (isYearly) {
    var candidate = _clampedDate(now.year, start.month, start.day);
    if (candidate.isBefore(now)) {
      candidate = _clampedDate(now.year + 1, start.month, start.day);
    }
    return candidate;
  }

  var candidate = _clampedDate(now.year, now.month, start.day);
  if (candidate.isBefore(now)) {
    final nextMonth = DateTime(now.year, now.month + 1, 1);
    candidate = _clampedDate(nextMonth.year, nextMonth.month, start.day);
  }
  return candidate;
}

/// Jumlah hari menuju tagihan berikutnya (0 = hari ini).
int daysUntilBilling({
  required DateTime startDate,
  required bool isYearly,
  required DateTime today,
}) {
  final next = nextBillingDate(
    startDate: startDate,
    isYearly: isYearly,
    today: today,
  );
  return next.difference(dateOnly(today)).inDays;
}

/// Pengingat muncul 3 hari sebelum tanggal tagihan (termasuk hari tagihan).
bool isReminderDue({
  required DateTime startDate,
  required bool isYearly,
  required DateTime today,
  int threshold = 3,
}) {
  final days = daysUntilBilling(
    startDate: startDate,
    isYearly: isYearly,
    today: today,
  );
  return days >= 0 && days <= threshold;
}
