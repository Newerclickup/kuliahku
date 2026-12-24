import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/database/database_provider.dart';
import 'package:kuliahku/core/notifications/notification_provider.dart';
import 'package:kuliahku/core/notifications/notification_service.dart';
import 'package:kuliahku/core/theme/theme_provider.dart';
import 'package:kuliahku/features/profil/application/profil_providers.dart';
import 'package:kuliahku/features/profil/domain/profil_logic.dart';
import 'package:material_ui/material_ui.dart';

class _FakeTestNotificationService implements NotificationService {
  bool shouldSucceed = true;
  int testCallCount = 0;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermissionIfNeeded() async => shouldSucceed;

  @override
  Future<void> scheduleJadwalReminder({
    required int matkulId,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {}

  @override
  Future<void> cancelJadwalReminder(int matkulId) async {}

  @override
  Future<void> scheduleTugasReminder({
    required int tugasId,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {}

  @override
  Future<void> cancelTugasReminder(int tugasId) async {}

  @override
  Future<bool> showTestNotification() async {
    testCallCount++;
    return shouldSucceed;
  }
}

void main() {
  late AppDatabase db;
  late _FakeTestNotificationService fakeNotif;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    fakeNotif = _FakeTestNotificationService();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        notificationServiceProvider.overrideWithValue(fakeNotif),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('persistensi ProfilMahasiswa, themeModeProvider, dan defaultReminderProvider di app_settings',
      () async {
    final profilSub = container.listen(profilMahasiswaStreamProvider, (_, _) {});
    final themeSub = container.listen(themeModeStreamProvider, (_, _) {});
    final remSub = container.listen(defaultReminderStreamProvider, (_, _) {});
    addTearDown(() {
      profilSub.close();
      themeSub.close();
      remSub.close();
    });

    final action = container.read(profilActionProvider.notifier);

    // Simpan profil
    const targetProfil = ProfilMahasiswa(
      nama: 'Kahlil Gibran',
      prodi: 'Teknik Informatika',
      kampus: 'Universitas Negeri',
      nim: '23051204001',
      avatarColorValue: 0xFF0F766E,
    );
    await action.simpanProfil(targetProfil);

    // Simpan tema ke Dark & default reminder ke 15 menit lalu Mati (null)
    await action.setThemeMode(ThemeMode.dark);
    await action.setDefaultReminder(15);

    // Tunggu stream terbaru
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(container.read(profilMahasiswaProvider), targetProfil);
    expect(container.read(themeModeProvider), ThemeMode.dark);
    expect(container.read(defaultReminderProvider), 15);

    await action.setDefaultReminder(null);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(container.read(defaultReminderProvider), isNull);
  });

  test('showTestNotification mengembalikan true saat sukses dan false saat fail-safe',
      () async {
    final action = container.read(profilActionProvider.notifier);

    fakeNotif.shouldSucceed = true;
    expect(await action.kirimTesNotifikasi(), isTrue);
    expect(fakeNotif.testCallCount, 1);

    fakeNotif.shouldSucceed = false;
    expect(await action.kirimTesNotifikasi(), isFalse);
    expect(fakeNotif.testCallCount, 2);
  });
}
