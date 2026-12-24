import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuliahku/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('AppDatabase (Drift) — Tahap 1', () {
    test('seluruh tabel berhasil dibuat dan PRAGMA foreign_keys aktif',
        () async {
      expect(await db.isForeignKeysEnabled(), isTrue);

      final rows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' "
            "AND name NOT LIKE 'sqlite_%';",
          )
          .get();
      final tableNames = rows.map((row) => row.read<String>('name')).toSet();

      expect(
        tableNames,
        containsAll(<String>[
          'matkul',
          'tugas',
          'sub_tugas',
          'transaksi',
          'budget',
          'app_settings',
        ]),
      );
    });

    test('insert dan read data berjalan pada seluruh tabel', () async {
      final matkulId = await db.into(db.matkul).insert(
            MatkulCompanion.insert(
              nama: 'Pemrograman Aplikasi Mobile',
              dosen: const Value('Dr. Budi Santoso'),
              ruangan: const Value('Lab R.302'),
              hari: 1,
              jamMulai: '08:00',
              jamSelesai: '10:30',
              warna: 0xFF1D4ED8,
            ),
          );

      final deadline = DateTime(2026, 12, 20, 23, 59);
      final tugasId = await db.into(db.tugas).insert(
            TugasCompanion.insert(
              judul: 'UAS Flutter Offline',
              deskripsi: const Value('Bangun fondasi aplikasi mahasiswa'),
              matkulId: Value(matkulId),
              deadline: deadline,
              prioritas: const Value('tinggi'),
              pengingatMenit: const Value(60),
            ),
          );

      final transaksiId = await db.into(db.transaksi).insert(
            TransaksiCompanion.insert(
              jenis: 'keluar',
              jumlah: 15000,
              kategori: 'Makan',
              catatan: const Value('Nasi goreng kantin'),
              tanggal: DateTime(2026, 12, 9, 12, 30),
            ),
          );

      await db.upsertBudget(bulan: '2026-12', jumlah: 1500000);

      final matkulList = await db.watchAllMatkul().first;
      expect(matkulList, hasLength(1));
      expect(matkulList.first.id, matkulId);
      expect(matkulList.first.nama, 'Pemrograman Aplikasi Mobile');
      expect(matkulList.first.jamMulai, '08:00');
      expect(matkulList.first.jamSelesai, '10:30');

      final tugasList = await db.watchAllTugas().first;
      expect(tugasList, hasLength(1));
      expect(tugasList.first.id, tugasId);
      expect(tugasList.first.matkulId, matkulId);
      expect(tugasList.first.status, 'belum_mulai');

      final transaksiList = await db.watchAllTransaksi().first;
      expect(transaksiList, hasLength(1));
      expect(transaksiList.first.id, transaksiId);
      expect(transaksiList.first.jumlah, 15000);
      expect(transaksiList.first.jenis, 'keluar');

      final budgetRow = await db.watchBudgetByBulan('2026-12').first;
      expect(budgetRow, isNotNull);
      expect(budgetRow!.jumlah, 1500000);
    });

    test('relasi foreign key menolak matkulId yang tidak terdaftar', () async {
      await expectLater(
        db.into(db.tugas).insert(
              TugasCompanion.insert(
                judul: 'Tugas Invalid FK',
                matkulId: const Value(9999),
                deadline: DateTime(2026, 12, 25),
                prioritas: const Value('sedang'),
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });

    test(
        'penghapusan matkul menerapkan ON DELETE SET NULL pada tugas terkait '
        '(tugas tidak ikut terhapus)', () async {
      final matkulId = await db.into(db.matkul).insert(
            MatkulCompanion.insert(
              nama: 'Basis Data Lanjut',
              hari: 3,
              jamMulai: '13:00',
              jamSelesai: '15:00',
              warna: 0xFF047857,
            ),
          );

      final tugasId = await db.into(db.tugas).insert(
            TugasCompanion.insert(
              judul: 'Desain Skema SQLite',
              matkulId: Value(matkulId),
              deadline: DateTime(2026, 12, 18, 17, 0),
              prioritas: const Value('sedang'),
            ),
          );

      final deletedCount = await (db.delete(db.matkul)
            ..where((t) => t.id.equals(matkulId)))
          .go();
      expect(deletedCount, 1);

      final remainingTugas = await (db.select(db.tugas)
            ..where((t) => t.id.equals(tugasId)))
          .getSingleOrNull();

      expect(remainingTugas, isNotNull);
      expect(remainingTugas!.judul, 'Desain Skema SQLite');
      expect(remainingTugas.matkulId, isNull);
    });

    test('upsert budget berdasarkan kolom bulan memperbarui baris tanpa duplikat',
        () async {
      await db.upsertBudget(bulan: '2026-12', jumlah: 1500000);
      final firstRead = await db.watchBudgetByBulan('2026-12').first;
      expect(firstRead, isNotNull);
      expect(firstRead!.jumlah, 1500000);

      await db.upsertBudget(bulan: '2026-12', jumlah: 2250000);
      final updatedRead = await db.watchBudgetByBulan('2026-12').first;
      expect(updatedRead, isNotNull);
      expect(updatedRead!.id, firstRead.id);
      expect(updatedRead.jumlah, 2250000);

      await db.upsertBudget(bulan: '2027-01', jumlah: 1800000);

      final allBudgets = await db.select(db.budget).get();
      expect(allBudgets, hasLength(2));
    });
  });
}
