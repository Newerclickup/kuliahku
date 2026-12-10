import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/database/database_provider.dart';
import 'package:kuliahku/core/notifications/notification_provider.dart';
import 'package:kuliahku/features/profil/data/profil_repository.dart';
import 'package:kuliahku/features/profil/domain/profil_logic.dart';
import 'package:material_ui/material_ui.dart';

/// Provider tunggal untuk [ProfilRepository].
final profilRepositoryProvider = Provider<ProfilRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return ProfilRepository(db);
});

/// Stream reaktif [ProfilMahasiswa] dari `app_settings`.
final profilMahasiswaStreamProvider = StreamProvider<ProfilMahasiswa>((ref) {
  return ref.watch(profilRepositoryProvider).watchProfil();
});

/// Nilai sinkron [ProfilMahasiswa] untuk dipakai langsung pada UI.
final profilMahasiswaProvider = Provider<ProfilMahasiswa>((ref) {
  return ref.watch(profilMahasiswaStreamProvider).asData?.value ??
      const ProfilMahasiswa();
});

/// Stream reaktif [ThemeMode] dari `app_settings`.
final themeModeStreamProvider = StreamProvider<ThemeMode>((ref) {
  return ref.watch(profilRepositoryProvider).watchThemeMode();
});

/// Stream reaktif default pengingat kelas baru (`null`, `15`, `30`, `60`).
final defaultReminderStreamProvider = StreamProvider<int?>((ref) {
  return ref.watch(profilRepositoryProvider).watchDefaultReminder();
});

/// Nilai sinkron default pengingat kelas baru (fallback `30` menit).
final defaultReminderProvider = Provider<int?>((ref) {
  final asyncValue = ref.watch(defaultReminderStreamProvider);
  if (asyncValue.hasValue) {
    return asyncValue.value;
  }
  return 30;
});

/// Notifier aksi penyimpanan profil, tema, default pengingat, dan tes notifikasi.
class ProfilActionNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> simpanProfil(ProfilMahasiswa profil) async {
    if (state) return;
    state = true;
    try {
      await ref.read(profilRepositoryProvider).saveProfil(profil);
    } finally {
      state = false;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await ref.read(profilRepositoryProvider).saveThemeMode(mode);
  }

  Future<void> setDefaultReminder(int? menit) async {
    await ref.read(profilRepositoryProvider).saveDefaultReminder(menit);
  }

  Future<bool> kirimTesNotifikasi() {
    return ref.read(notificationServiceProvider).showTestNotification();
  }
}

final profilActionProvider = NotifierProvider<ProfilActionNotifier, bool>(
  ProfilActionNotifier.new,
);
