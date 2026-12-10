import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:kuliahku/core/database/tables.dart';

part 'app_database.g.dart';

/// Database lokal SQLite berbasis Drift untuk aplikasi KuliahKu.
@DriftDatabase(tables: [Matkul, Tugas, Transaksi, Budget, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          // Migrasi skema dilakukan secara inkremental per versi
          // tanpa pernah menghapus atau mereset data pengguna.
          if (from < 2) {
            await m.addColumn(matkul, matkul.pengingatMenit);
          }
          if (from < 3) {
            await m.addColumn(matkul, matkul.semester);
            await m.addColumn(matkul, matkul.sks);
            await m.addColumn(matkul, matkul.totalPertemuan);
            await m.addColumn(matkul, matkul.minKehadiranPersen);
            await m.addColumn(matkul, matkul.hadir);
            await m.addColumn(matkul, matkul.izin);
            await m.addColumn(matkul, matkul.sakit);
            await m.addColumn(matkul, matkul.alpa);
            await m.createTable(appSettings);
          }
        },
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'kuliahku_db');
  }

  /// Memverifikasi bahwa foreign key enforcement aktif saat runtime.
  Future<bool> isForeignKeysEnabled() async {
    final row = await customSelect('PRAGMA foreign_keys;').getSingle();
    return row.read<int>('foreign_keys') == 1;
  }

  // --- Stream reaktif dasar per tabel ---

  Stream<List<MatkulData>> watchAllMatkul() {
    return (select(matkul)
          ..orderBy([
            (t) => OrderingTerm.asc(t.hari),
            (t) => OrderingTerm.asc(t.jamMulai),
          ]))
        .watch();
  }

  Stream<List<TugasData>> watchAllTugas() {
    return (select(tugas)
          ..orderBy([
            (t) => OrderingTerm.asc(t.selesai),
            (t) => OrderingTerm.asc(t.deadline),
          ]))
        .watch();
  }

  Stream<List<TransaksiData>> watchAllTransaksi() {
    return (select(transaksi)
          ..orderBy([(t) => OrderingTerm.desc(t.tanggal)]))
        .watch();
  }

  Stream<BudgetData?> watchBudgetByBulan(String bulan) {
    return (select(budget)..where((t) => t.bulan.equals(bulan)))
        .watchSingleOrNull();
  }

  // --- Pengaturan lokal ringan (`app_settings`) ---

  Stream<String?> watchSetting(String key) {
    return (select(appSettings)..where((t) => t.key.equals(key)))
        .watchSingleOrNull()
        .map((row) => row?.value);
  }

  Future<String?> getSetting(String key) async {
    final row = await (select(appSettings)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> upsertSetting(String key, String value) {
    return into(appSettings).insertOnConflictUpdate(
      AppSettingsCompanion.insert(key: key, value: value),
    );
  }

  // --- Operasi upsert budget dengan conflict target kolom `bulan` ---

  Future<int> upsertBudget({
    required String bulan,
    required int jumlah,
  }) {
    return into(budget).insert(
      BudgetCompanion.insert(bulan: bulan, jumlah: jumlah),
      onConflict: DoUpdate(
        (old) => BudgetCompanion.custom(jumlah: Constant(jumlah)),
        target: [budget.bulan],
      ),
    );
  }
}
