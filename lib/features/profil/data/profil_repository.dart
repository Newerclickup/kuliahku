import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/profil/domain/profil_logic.dart';
import 'package:material_ui/material_ui.dart';

/// Repository profil & preferensi lokal menggunakan tabel `app_settings` existing.
class ProfilRepository {
  ProfilRepository(this._db);

  static const String keyProfileName = 'profile_name';
  static const String keyProfileProdi = 'profile_prodi';
  static const String keyProfileKampus = 'profile_kampus';
  static const String keyProfileNim = 'profile_nim';
  static const String keyProfileAvatarColor = 'profile_avatar_color';
  static const String keyThemeMode = 'theme_mode';
  static const String keyDefaultReminderMenit = 'default_reminder_menit';

  final AppDatabase _db;

  /// Stream reaktif seluruh profil mahasiswa dari `app_settings`.
  Stream<ProfilMahasiswa> watchProfil() {
    return _db.select(_db.appSettings).watch().map((rows) {
      final map = <String, String>{
        for (final row in rows) row.key: row.value,
      };
      final parsedColor = int.tryParse(map[keyProfileAvatarColor] ?? '');
      return ProfilMahasiswa(
        nama: map[keyProfileName] ?? '',
        prodi: map[keyProfileProdi] ?? '',
        kampus: map[keyProfileKampus] ?? '',
        nim: map[keyProfileNim] ?? '',
        avatarColorValue: parsedColor ?? defaultAvatarColorArgb,
      );
    });
  }

  /// Menyimpan seluruh field profil mahasiswa dalam satu transaksi atomik.
  Future<void> saveProfil(ProfilMahasiswa profil) {
    return _db.transaction(() async {
      await _db.upsertSetting(keyProfileName, profil.nama.trim());
      await _db.upsertSetting(keyProfileProdi, profil.prodi.trim());
      await _db.upsertSetting(keyProfileKampus, profil.kampus.trim());
      await _db.upsertSetting(keyProfileNim, profil.nim.trim());
      await _db.upsertSetting(
        keyProfileAvatarColor,
        profil.avatarColorValue.toString(),
      );
    });
  }

  /// Stream reaktif pengaturan tema aplikasi (`ThemeMode`).
  Stream<ThemeMode> watchThemeMode() {
    return _db.watchSetting(keyThemeMode).map(parseThemeMode);
  }

  /// Menyimpan pengaturan tema aplikasi secara persisten di `app_settings`.
  Future<void> saveThemeMode(ThemeMode mode) {
    return _db.upsertSetting(keyThemeMode, themeModeToString(mode));
  }

  /// Stream reaktif default pengingat kelas baru (`null`, `15`, `30`, `60`).
  Stream<int?> watchDefaultReminder() {
    return _db
        .watchSetting(keyDefaultReminderMenit)
        .map(parseDefaultReminder);
  }

  /// Menyimpan default pengingat kelas baru secara persisten di `app_settings`.
  Future<void> saveDefaultReminder(int? menit) {
    return _db.upsertSetting(
      keyDefaultReminderMenit,
      defaultReminderToString(menit),
    );
  }
}
