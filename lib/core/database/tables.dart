import 'package:drift/drift.dart';

/// Tabel mata kuliah (`matkul`).
/// `hari`: 1=Senin .. 7=Minggu.
/// `jamMulai` & `jamSelesai`: format "HH:mm" (2 digit zero-padded).
/// `warna`: nilai ARGB hex integer.
/// `pengingatMenit`: null (Mati), 15, 30, atau 60 menit sebelum kelas.
/// `semester`: 1..14, `sks`: 1..6, `totalPertemuan`: 1..32, `minKehadiranPersen`: 1..100.
@DataClassName('MatkulData')
class Matkul extends Table {
  @override
  String get tableName => 'matkul';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get nama => text()();
  TextColumn get dosen => text().nullable()();
  TextColumn get ruangan => text().nullable()();
  IntColumn get hari => integer()();
  TextColumn get jamMulai => text().withLength(min: 5, max: 5)();
  TextColumn get jamSelesai => text().withLength(min: 5, max: 5)();
  IntColumn get warna => integer()();
  IntColumn get pengingatMenit => integer().nullable()();
  IntColumn get semester => integer().withDefault(const Constant(1))();
  IntColumn get sks => integer().withDefault(const Constant(3))();
  IntColumn get totalPertemuan => integer().withDefault(const Constant(16))();
  IntColumn get minKehadiranPersen =>
      integer().withDefault(const Constant(75))();
  IntColumn get hadir => integer().withDefault(const Constant(0))();
  IntColumn get izin => integer().withDefault(const Constant(0))();
  IntColumn get sakit => integer().withDefault(const Constant(0))();
  IntColumn get alpa => integer().withDefault(const Constant(0))();

  @override
  List<String> get customConstraints => const [
        'CHECK (hari BETWEEN 1 AND 7)',
        'CHECK (semester BETWEEN 1 AND 14)',
        'CHECK (sks BETWEEN 1 AND 6)',
        'CHECK (total_pertemuan BETWEEN 1 AND 32)',
        'CHECK (min_kehadiran_persen BETWEEN 1 AND 100)',
        'CHECK (hadir >= 0)',
        'CHECK (izin >= 0)',
        'CHECK (sakit >= 0)',
        'CHECK (alpa >= 0)',
      ];
}

/// Tabel pengaturan lokal key-value (`app_settings`).
@DataClassName('AppSettingData')
class AppSettings extends Table {
  @override
  String get tableName => 'app_settings';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Tabel tugas (`tugas`).
/// Relasi `matkulId` -> `matkul.id` dengan `ON DELETE SET NULL`.
/// `semester`: 1..14.
/// `jenis`: 'tugas' | 'praktikum' | 'proyek' | 'ujian'.
/// `prioritas`: 'rendah' | 'sedang' | 'tinggi'.
/// `status`: 'belum_mulai' | 'dikerjakan' | 'selesai'.
/// `pengingatMenit`: null (Mati), 60 (1 jam), 180 (3 jam), 1440 (H-1), 4320 (H-3).
@DataClassName('TugasData')
class Tugas extends Table {
  @override
  String get tableName => 'tugas';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get semester => integer().withDefault(const Constant(1))();
  IntColumn get matkulId => integer()
      .nullable()
      .references(Matkul, #id, onDelete: KeyAction.setNull)();
  TextColumn get judul => text()();
  TextColumn get deskripsi => text().withDefault(const Constant(''))();
  TextColumn get jenis => text().withDefault(const Constant('tugas'))();
  TextColumn get prioritas => text().withDefault(const Constant('sedang'))();
  TextColumn get status => text().withDefault(const Constant('belum_mulai'))();
  DateTimeColumn get deadline => dateTime()();
  IntColumn get pengingatMenit => integer().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  List<String> get customConstraints => const [
        'CHECK (semester BETWEEN 1 AND 14)',
        "CHECK (jenis IN ('tugas', 'praktikum', 'proyek', 'ujian'))",
        "CHECK (prioritas IN ('rendah', 'sedang', 'tinggi'))",
        "CHECK (status IN ('belum_mulai', 'dikerjakan', 'selesai'))",
      ];
}

/// Tabel sub-tugas checklist (`sub_tugas`).
/// Relasi `tugasId` -> `tugas.id` dengan `ON DELETE CASCADE`.
@DataClassName('SubTugasData')
class SubTugas extends Table {
  @override
  String get tableName => 'sub_tugas';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get tugasId => integer()
      .references(Tugas, #id, onDelete: KeyAction.cascade)();
  TextColumn get judul => text()();
  BoolColumn get isSelesai => boolean().withDefault(const Constant(false))();
  IntColumn get urutan => integer().withDefault(const Constant(0))();
}

/// Tabel transaksi keuangan (`transaksi`).
/// `jenis`: "masuk" | "keluar".
/// `jumlah`: Rupiah bulat (> 0).
@DataClassName('TransaksiData')
class Transaksi extends Table {
  @override
  String get tableName => 'transaksi';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get jenis => text()();
  IntColumn get jumlah => integer()();
  TextColumn get kategori => text()();
  TextColumn get catatan => text().nullable()();
  DateTimeColumn get tanggal => dateTime()();

  @override
  List<String> get customConstraints => const [
        "CHECK (jenis IN ('masuk', 'keluar'))",
        'CHECK (jumlah > 0)',
      ];
}

/// Tabel anggaran bulanan (`budget`).
/// `bulan`: unik dengan format "YYYY-MM".
@DataClassName('BudgetData')
class Budget extends Table {
  @override
  String get tableName => 'budget';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get bulan => text().unique().withLength(min: 7, max: 7)();
  IntColumn get jumlah => integer()();

  @override
  List<String> get customConstraints => const [
        'CHECK (jumlah >= 0)',
      ];
}
