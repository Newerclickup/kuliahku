import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/database/database_provider.dart';
import 'package:kuliahku/core/notifications/notification_provider.dart';
import 'package:kuliahku/core/notifications/notification_service.dart';
import 'package:kuliahku/core/theme/app_theme.dart';
import 'package:kuliahku/core/theme/theme_provider.dart';
import 'package:kuliahku/features/profil/application/profil_providers.dart';
import 'package:kuliahku/features/profil/presentation/profil_screen.dart';
import 'package:material_ui/material_ui.dart';

class _ConfigurableTestNotificationService implements NotificationService {
  bool granted = true;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermissionIfNeeded() async => granted;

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
  Future<bool> showTestNotification() async => granted;
}

void main() {
  late AppDatabase db;
  late _ConfigurableTestNotificationService fakeNotif;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    fakeNotif = _ConfigurableTestNotificationService();
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets(
      'ProfilScreen: Edit Profil reaktif, ubah tema & default pengingat, Privasi, dan Tes Notifikasi',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          notificationServiceProvider.overrideWithValue(fakeNotif),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            return MaterialApp(
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: ref.watch(themeModeProvider),
              locale: const Locale('id', 'ID'),
              supportedLocales: const [Locale('id', 'ID')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              home: const ProfilScreen(),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Default tampilan identitas
    expect(find.text('Mahasiswa'), findsOneWidget);
    expect(find.text('Ketuk edit untuk melengkapi profil'), findsOneWidget);

    // Edit Profil lewat BottomSheet -> nama & inisial terbarui secara reaktif
    await tester.tap(find.text('Edit Profil'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Nama Panggilan'),
      'Kahlil Gibran',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Program Studi'),
      'Teknik Informatika',
    );
    await tester.ensureVisible(find.text('Simpan Profil'));
    await tester.tap(find.text('Simpan Profil'));
    await tester.pumpAndSettle();

    expect(find.text('Kahlil Gibran'), findsOneWidget);
    expect(find.text('KG'), findsOneWidget);
    expect(find.text('Teknik Informatika'), findsOneWidget);

    // Ubah tema ke Gelap & default pengingat ke 15 menit
    await tester.tap(find.text('Gelap'));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ProfilScreen)),
    );
    expect(container.read(themeModeProvider), ThemeMode.dark);

    await tester.tap(find.text('15 menit'));
    await tester.pumpAndSettle();
    expect(container.read(defaultReminderProvider), 15);

    // Tunggu SnackBar 'Profil berhasil diperbarui.' selesai, lalu scroll ke bawah
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Tes Notifikasi -> sukses
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tes Notifikasi'));
    await tester.pumpAndSettle();
    expect(find.text('Notifikasi tes berhasil dikirim'), findsOneWidget);

    // Tes Notifikasi -> izin belum aktif
    fakeNotif.granted = false;
    await tester.tap(find.text('Tes Notifikasi'));
    await tester.pumpAndSettle();
    expect(
      find.text('Izin notifikasi belum diaktifkan di perangkat ini'),
      findsOneWidget,
    );

    // Tunggu SnackBar selesai sebelum mengetuk item di bawah
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Buka Ringkasan Privasi Data (100% Offline)
    await tester.drag(find.byType(ListView), const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Privasi Data (100% Offline)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('disimpan secara lokal'), findsOneWidget);

    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
