import 'package:flutter_test/flutter_test.dart';
import 'package:langgananku/domain/billing.dart';

void main() {
  group('monthlyCost', () {
    test('langganan bulanan memakai biaya apa adanya', () {
      expect(monthlyCost(54000, isYearly: false), 54000);
      expect(monthlyCost(1, isYearly: false), 1);
    });

    test('langganan tahunan dibagi 12 dan dibulatkan ke rupiah terdekat', () {
      expect(monthlyCost(1299000, isYearly: true), 108250);
      expect(monthlyCost(861000, isYearly: true), 71750);
      expect(monthlyCost(100, isYearly: true), 8);
      expect(monthlyCost(14, isYearly: true), 1);
      expect(monthlyCost(18, isYearly: true), 2);
    });
  });

  group('perPersonCost', () {
    test('dibulatkan ke atas ke kelipatan Rp100', () {
      expect(perPersonCost(54000, 3), 18000);
      expect(perPersonCost(54900, 3), 18300);
      expect(perPersonCost(100, 3), 100);
      expect(perPersonCost(101, 2), 100);
      expect(perPersonCost(100000, 3), 33400);
      expect(perPersonCost(1299000, 2), 649500);
    });

    test('jumlah orang minimal 1', () {
      expect(perPersonCost(50000, 0), 50000);
      expect(perPersonCost(50000, -3), 50000);
    });
  });

  group('nextBillingDate bulanan', () {
    test('memakai tanggal mulai jika belum lewat', () {
      expect(
        nextBillingDate(
          startDate: DateTime(2024, 3, 17),
          isYearly: false,
          today: DateTime(2026, 12, 14),
        ),
        DateTime(2026, 12, 17),
      );
    });

    test('hari ini adalah tanggal tagihan', () {
      expect(
        nextBillingDate(
          startDate: DateTime(2024, 3, 17),
          isYearly: false,
          today: DateTime(2026, 12, 17),
        ),
        DateTime(2026, 12, 17),
      );
    });

    test('maju ke bulan berikutnya jika sudah lewat', () {
      expect(
        nextBillingDate(
          startDate: DateTime(2024, 3, 17),
          isYearly: false,
          today: DateTime(2026, 12, 18),
        ),
        DateTime(2027, 1, 17),
      );
    });

    test('tanggal 31 di-clamp ke hari terakhir bulan Februari', () {
      expect(
        nextBillingDate(
          startDate: DateTime(2026, 1, 31),
          isYearly: false,
          today: DateTime(2026, 2, 1),
        ),
        DateTime(2026, 2, 28),
      );
    });

    test('tanggal 31 di-clamp ke 29 Februari pada tahun kabisat', () {
      expect(
        nextBillingDate(
          startDate: DateTime(2024, 1, 31),
          isYearly: false,
          today: DateTime(2024, 2, 1),
        ),
        DateTime(2024, 2, 29),
      );
    });

    test('tanggal 31 di-clamp ke 30 untuk bulan 30 hari', () {
      expect(
        nextBillingDate(
          startDate: DateTime(2026, 1, 31),
          isYearly: false,
          today: DateTime(2026, 4, 1),
        ),
        DateTime(2026, 4, 30),
      );
    });

    test('tanggal mulai di masa depan menjadi tagihan pertama', () {
      expect(
        nextBillingDate(
          startDate: DateTime(2027, 1, 5),
          isYearly: false,
          today: DateTime(2026, 12, 14),
        ),
        DateTime(2027, 1, 5),
      );
    });
  });

  group('nextBillingDate tahunan', () {
    test('memakai bulan dan tanggal mulai tahun berikutnya', () {
      expect(
        nextBillingDate(
          startDate: DateTime(2024, 1, 5),
          isYearly: true,
          today: DateTime(2026, 12, 14),
        ),
        DateTime(2027, 1, 5),
      );
    });

    test('tahun berjalan dipakai jika belum lewat', () {
      expect(
        nextBillingDate(
          startDate: DateTime(2024, 12, 20),
          isYearly: true,
          today: DateTime(2026, 12, 14),
        ),
        DateTime(2026, 12, 20),
      );
    });

    test('29 Februari di-clamp ke 28 pada tahun non-kabisat', () {
      expect(
        nextBillingDate(
          startDate: DateTime(2024, 2, 29),
          isYearly: true,
          today: DateTime(2026, 1, 1),
        ),
        DateTime(2026, 2, 28),
      );
    });

    test('29 Februari tetap 29 pada tahun kabisat', () {
      expect(
        nextBillingDate(
          startDate: DateTime(2024, 2, 29),
          isYearly: true,
          today: DateTime(2028, 1, 1),
        ),
        DateTime(2028, 2, 29),
      );
    });
  });

  group('pengingat', () {
    test('muncul pada 0 sampai 3 hari sebelum tagihan', () {
      for (var day = 14; day <= 17; day++) {
        expect(
          isReminderDue(
            startDate: DateTime(2024, 3, 17),
            isYearly: false,
            today: DateTime(2026, 12, day),
          ),
          isTrue,
          reason: 'tanggal 17 Des, hari ini $day Des',
        );
      }
    });

    test('tidak muncul jika lebih dari 3 hari', () {
      expect(
        isReminderDue(
          startDate: DateTime(2024, 3, 17),
          isYearly: false,
          today: DateTime(2026, 12, 13),
        ),
        isFalse,
      );
      expect(
        isReminderDue(
          startDate: DateTime(2024, 3, 17),
          isYearly: false,
          today: DateTime(2026, 12, 10),
        ),
        isFalse,
      );
    });

    test('daysUntilBilling menghitung selisih hari', () {
      expect(
        daysUntilBilling(
          startDate: DateTime(2024, 3, 17),
          isYearly: false,
          today: DateTime(2026, 12, 14),
        ),
        3,
      );
    });
  });

  group('contoh uji dari spesifikasi tugas', () {
    test('mulai 31 Jan 2027, bulanan: 28 Feb 2027 lalu 31 Mar 2027', () {
      expect(
        nextBillingDate(
          startDate: DateTime(2027, 1, 31),
          isYearly: false,
          today: DateTime(2027, 1, 15),
        ),
        DateTime(2027, 1, 31),
      );
      expect(
        nextBillingDate(
          startDate: DateTime(2027, 1, 31),
          isYearly: false,
          today: DateTime(2027, 2, 1),
        ),
        DateTime(2027, 2, 28),
      );
      expect(
        nextBillingDate(
          startDate: DateTime(2027, 1, 31),
          isYearly: false,
          today: DateTime(2027, 3, 1),
        ),
        DateTime(2027, 3, 31),
      );
    });

    test('tahunan Rp600.000 menjadi Rp50.000 per bulan', () {
      expect(monthlyCost(600000, isYearly: true), 50000);
    });

    test('bulanan Rp186.000 dibagi 4 menjadi Rp46.500 per orang', () {
      expect(perPersonCost(186000, 4), 46500);
    });

    test('tagihan 10 Des, hari ini 7 Des: pengingat muncul', () {
      expect(
        daysUntilBilling(
          startDate: DateTime(2026, 11, 10),
          isYearly: false,
          today: DateTime(2026, 12, 7),
        ),
        3,
      );
      expect(
        isReminderDue(
          startDate: DateTime(2026, 11, 10),
          isYearly: false,
          today: DateTime(2026, 12, 7),
        ),
        isTrue,
      );
    });
  });
}
