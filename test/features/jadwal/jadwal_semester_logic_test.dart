import 'package:flutter_test/flutter_test.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_exceptions.dart';
import 'package:kuliahku/features/jadwal/domain/jadwal_semester_logic.dart';

void main() {
  group('Pure Logic — hitungRingkasanAbsensi (16 pertemuan, 75%)', () {
    test('status aman saat sisa jatah absen >= 2 (sisa 4, 3, 2)', () {
      final awal = hitungRingkasanAbsensi(
        totalPertemuan: 16,
        minKehadiranPersen: 75,
        hadir: 0,
        izin: 0,
        sakit: 0,
        alpa: 0,
      );
      expect(awal.minHadirWajib, 12);
      expect(awal.maksTidakHadir, 4);
      expect(awal.sisaJatahAbsen, 4);
      expect(awal.status, StatusKehadiran.aman);
      expect(awal.pesanStatus, contains('Aman ikut UAS'));

      // 1 Izin + 1 Sakit = 2 tidak hadir -> sisa jatah 2 (masih aman)
      final izinSakit = hitungRingkasanAbsensi(
        totalPertemuan: 16,
        minKehadiranPersen: 75,
        hadir: 6,
        izin: 1,
        sakit: 1,
        alpa: 0,
      );
      expect(izinSakit.totalTidakHadir, 2);
      expect(izinSakit.totalTercatat, 8);
      expect(izinSakit.sisaJatahAbsen, 2);
      expect(izinSakit.status, StatusKehadiran.aman);
    });

    test('status waspada saat sisa jatah absen == 1 atau == 0 (Izin & Sakit ikut mengurangi)',
        () {
      // 1 Izin + 1 Sakit + 1 Alpa = 3 tidak hadir -> sisa 1 (waspada)
      final sisa1 = hitungRingkasanAbsensi(
        totalPertemuan: 16,
        minKehadiranPersen: 75,
        hadir: 5,
        izin: 1,
        sakit: 1,
        alpa: 1,
      );
      expect(sisa1.sisaJatahAbsen, 1);
      expect(sisa1.status, StatusKehadiran.waspada);
      expect(sisa1.pesanStatus, contains('tinggal 1 kali'));

      // 2 Izin + 2 Sakit = 4 tidak hadir -> sisa 0 (waspada)
      final sisa0 = hitungRingkasanAbsensi(
        totalPertemuan: 16,
        minKehadiranPersen: 75,
        hadir: 8,
        izin: 2,
        sakit: 2,
        alpa: 0,
      );
      expect(sisa0.sisaJatahAbsen, 0);
      expect(sisa0.status, StatusKehadiran.waspada);
      expect(sisa0.pesanStatus, contains('Batas maksimal'));
    });

    test('status bahaya saat sisa jatah absen < 0', () {
      // 2 Izin + 2 Sakit + 1 Alpa = 5 tidak hadir -> sisa -1 (bahaya)
      final bahaya = hitungRingkasanAbsensi(
        totalPertemuan: 16,
        minKehadiranPersen: 75,
        hadir: 6,
        izin: 2,
        sakit: 2,
        alpa: 1,
      );
      expect(bahaya.sisaJatahAbsen, -1);
      expect(bahaya.status, StatusKehadiran.bahaya);
      expect(bahaya.pesanStatus, contains('Di bawah syarat UAS'));
    });
  });

  group('Pure Logic — hitungRingkasanSemester & Validasi', () {
    test('hitungRingkasanSemester menjumlahkan totalMatkul dan totalSks', () {
      const list = <MatkulData>[
        MatkulData(
          id: 1,
          nama: 'A',
          dosen: null,
          ruangan: null,
          hari: 1,
          jamMulai: '08:00',
          jamSelesai: '10:00',
          warna: 0xFF1D4ED8,
          pengingatMenit: null,
          semester: 5,
          sks: 3,
          totalPertemuan: 16,
          minKehadiranPersen: 75,
          hadir: 0,
          izin: 0,
          sakit: 0,
          alpa: 0,
        ),
        MatkulData(
          id: 2,
          nama: 'B',
          dosen: null,
          ruangan: null,
          hari: 2,
          jamMulai: '10:00',
          jamSelesai: '12:00',
          warna: 0xFF0F766E,
          pengingatMenit: null,
          semester: 5,
          sks: 4,
          totalPertemuan: 16,
          minKehadiranPersen: 75,
          hadir: 0,
          izin: 0,
          sakit: 0,
          alpa: 0,
        ),
      ];
      final summary = hitungRingkasanSemester(list);
      expect(summary.totalMatkul, 2);
      expect(summary.totalSks, 7);
    });

    test('validasiCounterAbsensi menolak nilai negatif dan total > totalPertemuan',
        () {
      expect(
        () => validasiCounterAbsensi(
          totalPertemuan: 16,
          hadir: -1,
          izin: 0,
          sakit: 0,
          alpa: 0,
        ),
        throwsA(isA<JadwalValidationException>()),
      );
      expect(
        () => validasiCounterAbsensi(
          totalPertemuan: 16,
          hadir: 14,
          izin: 1,
          sakit: 1,
          alpa: 1,
        ),
        throwsA(isA<JadwalValidationException>()),
      );
    });
  });
}
