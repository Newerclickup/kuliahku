import 'package:drift/drift.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/utils/formatters.dart';
import 'package:kuliahku/features/keuangan/domain/keuangan_logic.dart';

/// Repository untuk tabel `transaksi` dan `budget`.
class KeuanganRepository {
  KeuanganRepository(this._db);

  final AppDatabase _db;

  // --- Transaksi: baca ---

  /// Stream transaksi pada rentang [mulai] (inklusif) sampai
  /// [akhirEksklusif] (eksklusif), terbaru di atas.
  Stream<List<TransaksiData>> watchTransaksiByRentang(
    DateTime mulai,
    DateTime akhirEksklusif,
  ) {
    return _queryRentang(mulai, akhirEksklusif).watch();
  }

  /// Stream transaksi pada satu bulan kalender dari [bulan].
  Stream<List<TransaksiData>> watchTransaksiByBulan(DateTime bulan) {
    return watchTransaksiByRentang(
      KeuanganLogic.awalBulan(bulan),
      KeuanganLogic.awalBulanBerikutnya(bulan),
    );
  }

  Future<List<TransaksiData>> getTransaksiByBulan(DateTime bulan) {
    return _queryRentang(
      KeuanganLogic.awalBulan(bulan),
      KeuanganLogic.awalBulanBerikutnya(bulan),
    ).get();
  }

  Future<TransaksiData?> getTransaksiById(int id) {
    return (_db.select(_db.transaksi)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Selectable<TransaksiData> _queryRentang(
    DateTime mulai,
    DateTime akhirEksklusif,
  ) {
    return _db.select(_db.transaksi)
      ..where(
        (t) =>
            t.tanggal.isBiggerOrEqualValue(mulai) &
            t.tanggal.isSmallerThanValue(akhirEksklusif),
      )
      ..orderBy([
        (t) => OrderingTerm.desc(t.tanggal),
        (t) => OrderingTerm.desc(t.id),
      ]);
  }

  // --- Transaksi: tulis ---

  /// Menambah transaksi dan mengembalikan id barunya.
  /// Melempar `KeuanganValidationException` jika input tidak valid.
  Future<int> tambahTransaksi({
    required String jenis,
    required int jumlah,
    required String kategori,
    String? catatan,
    required DateTime tanggal,
  }) async {
    KeuanganLogic.validasiTransaksi(
      jenis: jenis,
      jumlah: jumlah,
      kategori: kategori,
    );
    return _db.into(_db.transaksi).insert(
          TransaksiCompanion.insert(
            jenis: jenis,
            jumlah: jumlah,
            kategori: kategori,
            catatan: Value(_normalisasiCatatan(catatan)),
            tanggal: tanggal,
          ),
        );
  }

  /// Mengubah transaksi. Mengembalikan `false` jika [id] tidak ditemukan.
  Future<bool> ubahTransaksi({
    required int id,
    required String jenis,
    required int jumlah,
    required String kategori,
    String? catatan,
    required DateTime tanggal,
  }) async {
    KeuanganLogic.validasiTransaksi(
      jenis: jenis,
      jumlah: jumlah,
      kategori: kategori,
    );
    final baris = await (_db.update(_db.transaksi)
          ..where((t) => t.id.equals(id)))
        .write(
      TransaksiCompanion(
        jenis: Value(jenis),
        jumlah: Value(jumlah),
        kategori: Value(kategori),
        catatan: Value(_normalisasiCatatan(catatan)),
        tanggal: Value(tanggal),
      ),
    );
    return baris > 0;
  }

  /// Menghapus transaksi. Mengembalikan `true` jika ada baris yang terhapus.
  Future<bool> hapusTransaksi(int id) async {
    final baris =
        await (_db.delete(_db.transaksi)..where((t) => t.id.equals(id))).go();
    return baris > 0;
  }

  /// Mengembalikan transaksi yang baru dihapus (untuk tombol "Urungkan")
  /// dengan id yang sama.
  Future<int> pulihkanTransaksi(TransaksiData data) {
    return _db
        .into(_db.transaksi)
        .insert(data, mode: InsertMode.insertOrReplace);
  }

  String? _normalisasiCatatan(String? catatan) {
    final trimmed = catatan?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  // --- Budget ---

  /// Stream jumlah budget untuk bulan dari [bulan]; `null` jika belum diatur.
  Stream<int?> watchBudgetJumlah(DateTime bulan) {
    return _db
        .watchBudgetByBulan(AppFormatters.formatBulanKey(bulan))
        .map((row) => row?.jumlah);
  }

  /// Menyimpan (atau memperbarui) budget untuk bulan dari [bulan].
  Future<void> setBudget(DateTime bulan, int jumlah) async {
    KeuanganLogic.validasiBudget(jumlah);
    await _db.upsertBudget(
      bulan: AppFormatters.formatBulanKey(bulan),
      jumlah: jumlah,
    );
  }

  /// Menghapus budget bulan dari [bulan] (kembali ke "belum diatur").
  Future<void> hapusBudget(DateTime bulan) async {
    final key = AppFormatters.formatBulanKey(bulan);
    await (_db.delete(_db.budget)..where((t) => t.bulan.equals(key))).go();
  }
}
