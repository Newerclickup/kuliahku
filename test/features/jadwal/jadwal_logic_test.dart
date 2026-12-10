import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_exceptions.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_logic.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  group('Pure Logic — Validasi Input & Waktu', () {
    test('parseJamKeMenit mengonversi HH:mm menjadi total menit dengan akurat',
        () {
      expect(parseJamKeMenit('00:00'), 0);
      expect(parseJamKeMenit('08:30'), 510);
      expect(parseJamKeMenit('23:59'), 1439);
    });

    test('validasiInputMatkul menolak nama kosong/spasi dan hari di luar 1–7',
        () {
      expect(
        () => validasiInputMatkul(
          nama: '   ',
          hari: 1,
          jamMulai: '08:00',
          jamSelesai: '09:40',
        ),
        throwsA(isA<JadwalValidationException>()),
      );

      expect(
        () => validasiInputMatkul(
          nama: 'Algoritma',
          hari: 8,
          jamMulai: '08:00',
          jamSelesai: '09:40',
        ),
        throwsA(isA<JadwalValidationException>()),
      );
    });

    test('validasiInputMatkul menerima hari Minggu (7) dan menolak jamSelesai <= jamMulai',
        () {
      expect(
        validasiInputMatkul(
          nama: '  Praktikum Minggu  ',
          hari: 7,
          jamMulai: '08:00',
          jamSelesai: '10:00',
        ),
        'Praktikum Minggu',
      );

      expect(
        () => validasiInputMatkul(
          nama: 'Algoritma',
          hari: 1,
          jamMulai: '10:00',
          jamSelesai: '10:00',
        ),
        throwsA(isA<JadwalValidationException>()),
      );

      expect(
        () => validasiInputMatkul(
          nama: 'Algoritma',
          hari: 1,
          jamMulai: '11:00',
          jamSelesai: '09:30',
        ),
        throwsA(isA<JadwalValidationException>()),
      );
    });
  });

  group('Pure Logic — Deteksi Bentrok Jadwal', () {
    final jadwalExisting = <MatkulData>[
      const MatkulData(
        id: 1,
        nama: 'Basis Data',
        dosen: null,
        ruangan: null,
        hari: 1,
        jamMulai: '08:00',
        jamSelesai: '09:40',
        warna: 0xFF1D4ED8,
        pengingatMenit: 30,
        semester: 1,
        sks: 3,
        totalPertemuan: 16,
        minKehadiranPersen: 75,
        hadir: 0,
        izin: 0,
        sakit: 0,
        alpa: 0,
      ),
      const MatkulData(
        id: 2,
        nama: 'Jaringan Komputer',
        dosen: null,
        ruangan: null,
        hari: 1,
        jamMulai: '13:00',
        jamSelesai: '14:40',
        warna: 0xFF0F766E,
        pengingatMenit: null,
        semester: 1,
        sks: 3,
        totalPertemuan: 16,
        minKehadiranPersen: 75,
        hadir: 0,
        izin: 0,
        sakit: 0,
        alpa: 0,
      ),
    ];

    test('menolak jadwal yang tumpang tindih dan mengembalikan matkul bentrok',
        () {
      final bentrok = cariMatkulBentrok(
        jadwalExisting: jadwalExisting,
        jamMulaiBaru: '09:00',
        jamSelesaiBaru: '10:30',
      );
      expect(bentrok, isNotNull);
      expect(bentrok!.nama, 'Basis Data');
    });

    test('mengizinkan jadwal yang bersinggungan tepat di batas waktu', () {
      final setelah = cariMatkulBentrok(
        jadwalExisting: jadwalExisting,
        jamMulaiBaru: '09:40',
        jamSelesaiBaru: '11:20',
      );
      expect(setelah, isNull);

      final sebelum = cariMatkulBentrok(
        jadwalExisting: jadwalExisting,
        jamMulaiBaru: '06:30',
        jamSelesaiBaru: '08:00',
      );
      expect(sebelum, isNull);
    });

    test('tidak menganggap bentrok dengan dirinya sendiri saat excludeId diisi',
        () {
      final bentrok = cariMatkulBentrok(
        jadwalExisting: jadwalExisting,
        jamMulaiBaru: '08:15',
        jamSelesaiBaru: '09:50',
        excludeId: 1,
      );
      expect(bentrok, isNull);
    });
  });

  group('Pure Logic — Dukungan 7 Hari (Senin–Minggu)', () {
    test('Senin (7 Desember 2026) -> hari 1, 7 tanggal (7–13 Desember 2026)',
        () {
      final senin = DateTime(2026, 12, 7, 10, 0);
      expect(getDefaultHari(senin), 1);

      final dates = getWeekDates(senin);
      expect(dates, hasLength(7));
      expect(dates.first, DateTime(2026, 12, 7));
      expect(dates.last, DateTime(2026, 12, 13));
    });

    test('Rabu (9 Desember 2026) -> hari 3, 7 tanggal (7–13 Desember 2026)',
        () {
      final rabu = DateTime(2026, 12, 9, 14, 30);
      expect(getDefaultHari(rabu), 3);

      final dates = getWeekDates(rabu);
      expect(dates, hasLength(7));
      expect(dates.first, DateTime(2026, 12, 7));
      expect(dates[2], DateTime(2026, 12, 9));
      expect(dates.last, DateTime(2026, 12, 13));
      expect(formatHariTanggalJadwal(dates[2]), 'Rabu, 9 Desember');
    });

    test('Sabtu (12 Desember 2026) -> hari 6, 7 tanggal (7–13 Desember 2026)',
        () {
      final sabtu = DateTime(2026, 12, 12, 9, 0);
      expect(getDefaultHari(sabtu), 6);

      final dates = getWeekDates(sabtu);
      expect(dates, hasLength(7));
      expect(dates.first, DateTime(2026, 12, 7));
      expect(dates.last, DateTime(2026, 12, 13));
    });

    test(
        'Minggu (13 Desember 2026) -> hari 7, tetap pada minggu berjalan '
        '(7–13 Desember 2026)', () {
      final minggu = DateTime(2026, 12, 13, 19, 45);
      expect(getDefaultHari(minggu), 7);

      final dates = getWeekDates(minggu);
      expect(dates, hasLength(7));
      expect(dates.first, DateTime(2026, 12, 7));
      expect(dates.last, DateTime(2026, 12, 13));
      expect(formatHariTanggalJadwal(dates[6]), 'Minggu, 13 Desember');
    });
  });

  group('Pure Logic — hitungJadwalPengingat & Teks Notifikasi', () {
    // Acuan: Rabu, 9 Desember 2026 pukul 10:00
    final nowRabu = DateTime(2026, 12, 9, 10, 0);

    test('pengingat mati (null / <= 0) mengembalikan null', () {
      expect(
        hitungJadwalPengingat(
          hari: 3,
          jamMulai: '13:00',
          pengingatMenit: null,
          now: nowRabu,
        ),
        isNull,
      );
      expect(
        hitungJadwalPengingat(
          hari: 3,
          jamMulai: '13:00',
          pengingatMenit: 0,
          now: nowRabu,
        ),
        isNull,
      );
    });

    test('pengingat normal (15, 30, 60 menit) di masa depan minggu ini', () {
      // Kamis 10 Des 08:00 - 15 mnt -> Kamis 10 Des 07:45
      expect(
        hitungJadwalPengingat(
          hari: 4,
          jamMulai: '08:00',
          pengingatMenit: 15,
          now: nowRabu,
        ),
        DateTime(2026, 12, 10, 7, 45),
      );

      // Kamis 10 Des 08:00 - 30 mnt -> Kamis 10 Des 07:30
      expect(
        hitungJadwalPengingat(
          hari: 4,
          jamMulai: '08:00',
          pengingatMenit: 30,
          now: nowRabu,
        ),
        DateTime(2026, 12, 10, 7, 30),
      );

      // Kamis 10 Des 08:00 - 60 mnt -> Kamis 10 Des 07:00
      expect(
        hitungJadwalPengingat(
          hari: 4,
          jamMulai: '08:00',
          pengingatMenit: 60,
          now: nowRabu,
        ),
        DateTime(2026, 12, 10, 7, 0),
      );
    });

    test(
        'lintas tengah malam (midnight rollover): '
        'Senin 00:10 - 30 mnt -> Minggu 23:40 & Minggu 00:15 - 30 mnt -> Sabtu 23:45',
        () {
      // Senin 00:10 - 30 mnt -> Minggu 23:40 (Minggu 13 Des 2026 23:40, masih > nowRabu)
      expect(
        hitungJadwalPengingat(
          hari: 1,
          jamMulai: '00:10',
          pengingatMenit: 30,
          now: nowRabu,
        ),
        DateTime(2026, 12, 13, 23, 40),
      );

      // Minggu 00:15 - 30 mnt -> Sabtu 23:45 (Sabtu 12 Des 2026 23:45, masih > nowRabu)
      expect(
        hitungJadwalPengingat(
          hari: 7,
          jamMulai: '00:15',
          pengingatMenit: 30,
          now: nowRabu,
        ),
        DateTime(2026, 12, 12, 23, 45),
      );
    });

    test('waktu target yang sudah lewat (<= now) otomatis geser ke minggu depan',
        () {
      // Rabu 10:30 - 30 mnt = Rabu 10:00 (sama dengan nowRabu) -> geser ke Rabu 16 Des 10:00
      expect(
        hitungJadwalPengingat(
          hari: 3,
          jamMulai: '10:30',
          pengingatMenit: 30,
          now: nowRabu,
        ),
        DateTime(2026, 12, 16, 10, 0),
      );

      // Senin 08:00 - 15 mnt = Senin 7 Des 07:45 (< nowRabu) -> geser ke Senin 14 Des 07:45
      expect(
        hitungJadwalPengingat(
          hari: 1,
          jamMulai: '08:00',
          pengingatMenit: 15,
          now: nowRabu,
        ),
        DateTime(2026, 12, 14, 7, 45),
      );
    });

    test('pembentuk teks judul & isi notifikasi sesuai format', () {
      expect(
        buatJudulNotifikasiJadwal(
          namaMatkul: 'Pemrograman Mobile',
          pengingatMenit: 30,
        ),
        '30 menit lagi: Pemrograman Mobile',
      );
      expect(
        buatIsiNotifikasiJadwal(
          jamMulai: '08:00',
          jamSelesai: '09:40',
          ruangan: 'Lab R.302',
        ),
        'Mulai 08:00 • Lab R.302',
      );
      expect(
        buatIsiNotifikasiJadwal(
          jamMulai: '08:00',
          jamSelesai: '09:40',
          ruangan: '   ',
        ),
        'Mulai 08:00 – 09:40',
      );
    });
  });
}
