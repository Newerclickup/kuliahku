import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_exceptions.dart';
import 'package:kuliahku/features/jadwal/data/matkul_repository.dart';

void main() {
  late AppDatabase db;
  late MatkulRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = MatkulRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('MatkulRepository — CRUD, Urutan, Transaksi & Relasi', () {
    test(
        'CRUD berjalan benar, watchAllMatkul mengembalikan semua data, '
        'dan getMatkulByHari mengembalikan data per hari urut ascending jamMulai',
        () async {
      await repository.insertMatkul(
        nama: 'Sistem Operasi',
        dosen: 'Ibu Sari',
        ruangan: 'R.201',
        hari: 1,
        jamMulai: '13:00',
        jamSelesai: '14:40',
        warna: 0xFF0F766E,
      );
      await repository.insertMatkul(
        nama: 'Pemrograman Mobile',
        dosen: 'Dr. Budi',
        ruangan: 'Lab 3',
        hari: 1,
        jamMulai: '08:00',
        jamSelesai: '09:40',
        warna: 0xFF1D4ED8,
      );
      await repository.insertMatkul(
        nama: 'Rekayasa Perangkat Lunak',
        hari: 3,
        jamMulai: '10:00',
        jamSelesai: '11:40',
        warna: 0xFF7C3AED,
      );

      final all = await repository.watchAllMatkul().first;
      expect(all, hasLength(3));

      final seninList = await repository.getMatkulByHari(1);
      expect(seninList, hasLength(2));
      expect(seninList[0].nama, 'Pemrograman Mobile');
      expect(seninList[0].jamMulai, '08:00');
      expect(seninList[1].nama, 'Sistem Operasi');
      expect(seninList[1].jamMulai, '13:00');

      final rabuStream = await repository.watchMatkulByHari(3).first;
      expect(rabuStream, hasLength(1));
      expect(rabuStream.first.nama, 'Rekayasa Perangkat Lunak');
      expect(rabuStream.first.dosen, isNull);
      expect(rabuStream.first.ruangan, isNull);
    });

    test('updateMatkul memperbarui baris berdasarkan ID tanpa duplikasi',
        () async {
      final id = await repository.insertMatkul(
        nama: 'Struktur Data',
        dosen: 'Pak Andi',
        ruangan: 'R.101',
        hari: 2,
        jamMulai: '08:00',
        jamSelesai: '09:40',
        warna: 0xFF1D4ED8,
      );

      final updated = await repository.updateMatkul(
        id: id,
        nama: 'Struktur Data & Algoritma',
        dosen: '   ',
        ruangan: 'Lab 1',
        hari: 2,
        jamMulai: '08:30',
        jamSelesai: '10:10',
        warna: 0xFF15803D,
      );
      expect(updated, isTrue);

      final all = await repository.watchAllMatkul().first;
      expect(all, hasLength(1));
      expect(all.first.id, id);
      expect(all.first.nama, 'Struktur Data & Algoritma');
      expect(all.first.dosen, isNull);
      expect(all.first.ruangan, 'Lab 1');
      expect(all.first.jamMulai, '08:30');
      expect(all.first.jamSelesai, '10:10');
      expect(all.first.warna, 0xFF15803D);
    });

    test('deleteMatkul tidak menghapus tugas terkait (ON DELETE SET NULL)',
        () async {
      final matkulId = await repository.insertMatkul(
        nama: 'Basis Data',
        hari: 4,
        jamMulai: '09:00',
        jamSelesai: '10:40',
        warna: 0xFF1D4ED8,
      );

      final tugasId = await db.into(db.tugas).insert(
            TugasCompanion.insert(
              judul: 'Normalisasi ERD',
              matkulId: Value(matkulId),
              deadline: DateTime(2026, 12, 20, 23, 59),
              prioritas: const Value('tinggi'),
            ),
          );

      final deleted = await repository.deleteMatkul(matkulId);
      expect(deleted, 1);

      final remainingTugas = await (db.select(db.tugas)
            ..where((t) => t.id.equals(tugasId)))
          .getSingleOrNull();
      expect(remainingTugas, isNotNull);
      expect(remainingTugas!.judul, 'Normalisasi ERD');
      expect(remainingTugas.matkulId, isNull);
    });

    test('insertMatkul menolak jamSelesai <= jamMulai', () async {
      await expectLater(
        repository.insertMatkul(
          nama: 'Matematika Diskrit',
          hari: 1,
          jamMulai: '10:00',
          jamSelesai: '09:00',
          warna: 0xFF1D4ED8,
        ),
        throwsA(isA<JadwalValidationException>()),
      );

      expect(await repository.getMatkulByHari(1), isEmpty);
    });

    test(
        'validasi bentrok menolak jadwal tumpang tindih dengan nama matkul, '
        'mengizinkan batas bersinggungan, dan mengizinkan edit diri sendiri',
        () async {
      final id1 = await repository.insertMatkul(
        nama: 'Kecerdasan Buatan',
        hari: 1,
        jamMulai: '08:00',
        jamSelesai: '09:40',
        warna: 0xFF1D4ED8,
      );

      // Tumpang tindih -> ditolak dengan JadwalBentrokException menyebut nama matkul
      await expectLater(
        repository.insertMatkul(
          nama: 'Data Mining',
          hari: 1,
          jamMulai: '09:00',
          jamSelesai: '10:30',
          warna: 0xFF0F766E,
        ),
        throwsA(
          isA<JadwalBentrokException>()
              .having((e) => e.namaMatkulBentrok, 'namaMatkulBentrok',
                  'Kecerdasan Buatan')
              .having((e) => e.message, 'message',
                  contains('Kecerdasan Buatan')),
        ),
      );

      // Bersinggungan tepat di batas 09:40 -> diperbolehkan
      final id2 = await repository.insertMatkul(
        nama: 'Data Mining',
        hari: 1,
        jamMulai: '09:40',
        jamSelesai: '11:20',
        warna: 0xFF0F766E,
      );
      expect(id2, greaterThan(id1));

      // Edit diri sendiri dengan waktu yang masih tumpang tindih dengan waktu lama sendiri -> diperbolehkan
      final selfUpdated = await repository.updateMatkul(
        id: id1,
        nama: 'Kecerdasan Buatan Lanjut',
        hari: 1,
        jamMulai: '08:15',
        jamSelesai: '09:40',
        warna: 0xFF1D4ED8,
      );
      expect(selfUpdated, isTrue);

      // Edit menabrak jadwal lain (id2: 09:40 - 11:20) -> ditolak
      await expectLater(
        repository.updateMatkul(
          id: id1,
          nama: 'Kecerdasan Buatan Lanjut',
          hari: 1,
          jamMulai: '08:15',
          jamSelesai: '10:00',
          warna: 0xFF1D4ED8,
        ),
        throwsA(
          isA<JadwalBentrokException>().having(
            (e) => e.namaMatkulBentrok,
            'namaMatkulBentrok',
            'Data Mining',
          ),
        ),
      );
    });

    test('CRUD, validasi bentrok hari Minggu (7), dan persistensi pengingatMenit',
        () async {
      final id1 = await repository.insertMatkul(
        nama: 'Praktikum Minggu Pagi',
        ruangan: 'Lab Terpadu',
        hari: 7,
        jamMulai: '08:00',
        jamSelesai: '10:00',
        warna: 0xFF1D4ED8,
        pengingatMenit: 15,
      );
      final id2 = await repository.insertMatkul(
        nama: 'Seminar Mingguan',
        hari: 7,
        jamMulai: '10:00',
        jamSelesai: '12:00',
        warna: 0xFF0F766E,
        pengingatMenit: 60,
      );

      // Bentrok di hari Minggu (7) ditolak
      await expectLater(
        repository.insertMatkul(
          nama: 'Kelas Bentrok Minggu',
          hari: 7,
          jamMulai: '09:00',
          jamSelesai: '10:30',
          warna: 0xFFDC2626,
          pengingatMenit: 30,
        ),
        throwsA(isA<JadwalBentrokException>()),
      );

      final mingguList = await repository.getMatkulByHari(7);
      expect(mingguList, hasLength(2));
      expect(mingguList[0].id, id1);
      expect(mingguList[0].pengingatMenit, 15);
      expect(mingguList[1].id, id2);
      expect(mingguList[1].pengingatMenit, 60);

      // Update pengingatMenit ke 30 lalu ke null (Mati)
      await repository.updateMatkul(
        id: id1,
        nama: 'Praktikum Minggu Pagi',
        ruangan: 'Lab Terpadu',
        hari: 7,
        jamMulai: '08:00',
        jamSelesai: '10:00',
        warna: 0xFF1D4ED8,
        pengingatMenit: 30,
      );
      expect((await repository.getMatkulByHari(7)).first.pengingatMenit, 30);

      await repository.updateMatkul(
        id: id1,
        nama: 'Praktikum Minggu Pagi',
        ruangan: 'Lab Terpadu',
        hari: 7,
        jamMulai: '08:00',
        jamSelesai: '10:00',
        warna: 0xFF1D4ED8,
        pengingatMenit: null,
      );
      expect((await repository.getMatkulByHari(7)).first.pengingatMenit, isNull);
    });

    test(
        'Tahap 2.8: bentrok hanya pada semester yang sama, counter absensi & batasnya, serta app_settings semester_aktif',
        () async {
      // Default semester aktif = 1
      expect(await repository.getActiveSemester(), 1);
      await repository.setActiveSemester(5);
      expect(await repository.getActiveSemester(), 5);

      // Insert jam 08:00-10:00 di Semester 1
      final idSem1 = await repository.insertMatkul(
        nama: 'Kalkulus',
        hari: 1,
        jamMulai: '08:00',
        jamSelesai: '10:00',
        warna: 0xFF1D4ED8,
        semester: 1,
        sks: 3,
        totalPertemuan: 16,
        minKehadiranPersen: 75,
      );

      // Jam sama di Semester 5 -> TIDAK bentrok!
      final idSem5 = await repository.insertMatkul(
        nama: 'Pemrograman Mobile',
        hari: 1,
        jamMulai: '08:00',
        jamSelesai: '10:00',
        warna: 0xFF0F766E,
        semester: 5,
        sks: 4,
        totalPertemuan: 14,
        minKehadiranPersen: 80,
      );
      expect(idSem5, greaterThan(idSem1));

      // Jam sama di Semester 5 lagi -> BENTROK!
      await expectLater(
        repository.insertMatkul(
          nama: 'Matkul Bentrok Sem 5',
          hari: 1,
          jamMulai: '09:00',
          jamSelesai: '11:00',
          warna: 0xFFDC2626,
          semester: 5,
        ),
        throwsA(isA<JadwalBentrokException>()),
      );

      // Update counter absensi valid
      await repository.updateAbsensi(
        id: idSem5,
        hadir: 10,
        izin: 2,
        sakit: 1,
        alpa: 1,
      );
      final sem5List = await repository.getMatkulBySemester(5);
      expect(sem5List.first.hadir, 10);
      expect(sem5List.first.izin, 2);
      expect(sem5List.first.sakit, 1);
      expect(sem5List.first.alpa, 1);

      // Menolak counter < 0
      await expectLater(
        repository.updateAbsensi(
          id: idSem5,
          hadir: -1,
          izin: 0,
          sakit: 0,
          alpa: 0,
        ),
        throwsA(isA<JadwalValidationException>()),
      );

      // Menolak totalTercatat > totalPertemuan (14)
      await expectLater(
        repository.updateAbsensi(
          id: idSem5,
          hadir: 12,
          izin: 1,
          sakit: 1,
          alpa: 1,
        ),
        throwsA(isA<JadwalValidationException>()),
      );
    });
  });
}
