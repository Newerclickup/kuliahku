import 'package:flutter_test/flutter_test.dart';
import 'package:kuliahku/features/jadwal/domain/jadwal_polish_logic.dart';

void main() {
  group('Pure Logic — hitungStatusKelasLive', () {
    final nowRabu = DateTime(2026, 12, 9, 8, 30);

    test('bukan hari ini (walau weekday sama) mengembalikan null', () {
      final rabuMingguDepan = DateTime(2026, 12, 16);
      final isToday = isSameCalendarDate(rabuMingguDepan, nowRabu);
      expect(isToday, isFalse);

      final status = hitungStatusKelasLive(
        jamMulai: '08:00',
        jamSelesai: '09:40',
        isSelectedDateToday: isToday,
        now: nowRabu,
      );
      expect(status, isNull);
    });

    test('tepat di jamMulai inklusif -> sedangBerlangsung', () {
      final tepatMulai = DateTime(2026, 12, 9, 8, 0, 0);
      final status = hitungStatusKelasLive(
        jamMulai: '08:00',
        jamSelesai: '09:40',
        isSelectedDateToday: true,
        now: tepatMulai,
      );

      expect(status, isNotNull);
      expect(status!.type, StatusKelasLiveType.sedangBerlangsung);
      expect(status.label, 'Sedang berlangsung');
    });

    test('tepat di jamSelesai eksklusif -> null', () {
      final tepatSelesai = DateTime(2026, 12, 9, 9, 40, 0);
      final status = hitungStatusKelasLive(
        jamMulai: '08:00',
        jamSelesai: '09:40',
        isSelectedDateToday: true,
        now: tepatSelesai,
      );
      expect(status, isNull);
    });

    test('pembulatan ceil untuk sisa detik (11 menit 10 detik -> 12 menit)',
        () {
      final now = DateTime(2026, 12, 9, 7, 48, 50);
      final status = hitungStatusKelasLive(
        jamMulai: '08:00',
        jamSelesai: '09:40',
        isSelectedDateToday: true,
        now: now,
      );

      expect(status, isNotNull);
      expect(status!.type, StatusKelasLiveType.segeraDimulai);
      expect(status.menitMenujuMulai, 12);
      expect(status.label, 'Mulai 12 menit lagi');
    });

    test('tepat 60 menit sebelum mulai -> segeraDimulai; 61 menit -> null', () {
      final tepat60Menit = DateTime(2026, 12, 9, 7, 0, 0);
      final status60 = hitungStatusKelasLive(
        jamMulai: '08:00',
        jamSelesai: '09:40',
        isSelectedDateToday: true,
        now: tepat60Menit,
      );
      expect(status60, isNotNull);
      expect(status60!.type, StatusKelasLiveType.segeraDimulai);
      expect(status60.label, 'Mulai 60 menit lagi');

      final enamPuluhSatuMenit = DateTime(2026, 12, 9, 6, 59, 0);
      final status61 = hitungStatusKelasLive(
        jamMulai: '08:00',
        jamSelesai: '09:40',
        isSelectedDateToday: true,
        now: enamPuluhSatuMenit,
      );
      expect(status61, isNull);

      final enamPuluhMenitSatuDetik = DateTime(2026, 12, 9, 6, 59, 59);
      final status60Plus1Sec = hitungStatusKelasLive(
        jamMulai: '08:00',
        jamSelesai: '09:40',
        isSelectedDateToday: true,
        now: enamPuluhMenitSatuDetik,
      );
      expect(status60Plus1Sec, isNull);
    });
  });

  group('Pure Logic — hitungJedaAntarKelas', () {
    test('0 menit -> "Langsung lanjut"', () {
      expect(
        hitungJedaAntarKelas(
          jamSelesaiSebelumnya: '09:40',
          jamMulaiBerikutnya: '09:40',
        ),
        'Langsung lanjut',
      );
    });

    test('30 menit -> "Jeda 30 menit"', () {
      expect(
        hitungJedaAntarKelas(
          jamSelesaiSebelumnya: '09:40',
          jamMulaiBerikutnya: '10:10',
        ),
        'Jeda 30 menit',
      );
    });

    test('120 menit -> "Jeda 2 jam"', () {
      expect(
        hitungJedaAntarKelas(
          jamSelesaiSebelumnya: '09:00',
          jamMulaiBerikutnya: '11:00',
        ),
        'Jeda 2 jam',
      );
    });

    test('166 menit -> "Jeda 2 jam 46 menit"', () {
      expect(
        hitungJedaAntarKelas(
          jamSelesaiSebelumnya: '09:14',
          jamMulaiBerikutnya: '12:00',
        ),
        'Jeda 2 jam 46 menit',
      );
    });

    test('tumpang tindih (< 0) -> null', () {
      expect(
        hitungJedaAntarKelas(
          jamSelesaiSebelumnya: '10:00',
          jamMulaiBerikutnya: '09:30',
        ),
        isNull,
      );
    });
  });
}
