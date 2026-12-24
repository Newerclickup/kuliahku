import 'package:kuliahku/core/database/app_database.dart';

/// Repository lokal ringan untuk preferensi halaman Beranda menggunakan
/// tabel `app_settings` existing tanpa mengubah skema database.
class BerandaRepository {
  BerandaRepository(this._db);

  static const String keyHideSaldo = 'beranda_hide_saldo';

  final AppDatabase _db;

  /// Stream reaktif status sensor nominal keuangan di Beranda (default `false`).
  Stream<bool> watchHideSaldo() {
    return _db
        .watchSetting(keyHideSaldo)
        .map((raw) => raw?.trim().toLowerCase() == 'true');
  }

  /// Membaca nilai saat ini status sensor nominal keuangan di Beranda.
  Future<bool> getHideSaldo() async {
    final raw = await _db.getSetting(keyHideSaldo);
    return raw?.trim().toLowerCase() == 'true';
  }

  /// Menyimpan status sensor nominal keuangan secara persisten di `app_settings`.
  Future<void> saveHideSaldo(bool hide) {
    return _db.upsertSetting(keyHideSaldo, hide ? 'true' : 'false');
  }
}
