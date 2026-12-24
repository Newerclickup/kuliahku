import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/database/database_provider.dart';
import 'package:kuliahku/core/notifications/notification_provider.dart';
import 'package:kuliahku/core/notifications/notification_service.dart';
import 'package:kuliahku/core/theme/app_theme.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_providers.dart';
import 'package:kuliahku/features/jadwal/data/matkul_repository.dart';
import 'package:kuliahku/features/tugas/data/tugas_repository.dart';
import 'package:kuliahku/features/tugas/domain/tugas_models.dart';
import 'package:kuliahku/features/tugas/presentation/tugas_screen.dart';
import 'package:material_ui/material_ui.dart';

class _NoopNotificationService implements NotificationService {
  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermissionIfNeeded() async => true;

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
  Future<bool> showTestNotification() async => true;
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  late AppDatabase db;
  // Rabu, 9 Desember 2026 pukul 10:00
  final fixedNow = DateTime(2026, 12, 9, 10, 0);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildTestApp() {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        nowClockProvider.overrideWithValue(() => fixedNow),
        currentTimeProvider.overrideWithValue(fixedNow),
        notificationServiceProvider.overrideWithValue(
          _NoopNotificationService(),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        locale: const Locale('id', 'ID'),
        supportedLocales: const [Locale('id', 'ID')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const TugasScreen(),
      ),
    );
  }

  testWidgets(
      'Tab Tugas bebas overflow di 360dp, tampilkan ringkasan, smart grouping, dan warna matkul',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final matkulRepo = MatkulRepository(db);
    final tugasRepo = TugasRepository(db);

    const matkulColor = 0xFF0F766E;
    final matkulId = await matkulRepo.insertMatkul(
      nama: 'Basis Data',
      hari: 3,
      jamMulai: '08:00',
      jamSelesai: '10:00',
      warna: matkulColor,
      semester: 1,
    );

    final terlambatId = await tugasRepo.insertTugas(
      semester: 1,
      matkulId: matkulId,
      judul: 'Laporan ERD Terlambat',
      prioritas: PrioritasTugas.tinggi,
      status: StatusTugas.belumMulai,
      deadline: DateTime(2026, 12, 8, 23, 59),
      now: fixedNow,
    );
    await tugasRepo.insertTugas(
      semester: 1,
      judul: 'Kuis Hari Ini',
      jenis: JenisTugas.ujian,
      prioritas: PrioritasTugas.sedang,
      status: StatusTugas.dikerjakan,
      deadline: DateTime(2026, 12, 9, 15, 0),
      now: fixedNow,
    );
    await tugasRepo.insertTugas(
      semester: 1,
      judul: 'Proyek Minggu Ini',
      jenis: JenisTugas.proyek,
      prioritas: PrioritasTugas.rendah,
      status: StatusTugas.belumMulai,
      deadline: DateTime(2026, 12, 12, 23, 59),
      now: fixedNow,
    );
    await tugasRepo.insertTugas(
      semester: 1,
      judul: 'Tugas Selesai Lama',
      status: StatusTugas.selesai,
      deadline: DateTime(2026, 12, 5, 23, 59),
      now: fixedNow,
    );

    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    // Header & Semester pill
    expect(find.text('Daftar Tugas'), findsOneWidget);
    expect(find.text('Semester 1 ▾'), findsOneWidget);

    // Ringkasan: 3 Aktif, 1 Terlambat, 1 Selesai
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('summary_aktif')),
        matching: find.text('3'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('summary_terlambat')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('summary_selesai')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );

    // Smart Grouping headers & warna matkul pada kartu
    expect(find.byKey(const ValueKey('group_header_terlambat')), findsOneWidget);
    expect(find.byKey(const ValueKey('group_header_hariIni')), findsOneWidget);
    expect(find.text('Laporan ERD Terlambat'), findsOneWidget);
    expect(find.text('Basis Data'), findsOneWidget);

    final accentContainer = tester.widget<Container>(
      find.byKey(ValueKey('tugas_accent_$terlambatId')),
    );
    expect(accentContainer.color, const Color(matkulColor));

    // Scroll ke bawah untuk cek grup Minggu Ini & Selesai (collapsible)
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('group_header_selesai')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Proyek Minggu Ini'), findsOneWidget);
    expect(find.text('Tugas Selesai Lama'), findsOneWidget);

    // Ketuk header Selesai -> collapse menyembunyikan item selesai
    await tester.tap(find.byKey(const ValueKey('group_header_selesai')));
    await tester.pumpAndSettle();
    expect(find.text('Tugas Selesai Lama'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets(
      'Tambah tugas via form, ubah status 3 tahap di detail, tambah/centang sub-tugas reaktif, pencarian & filter',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final matkulRepo = MatkulRepository(db);
    await matkulRepo.insertMatkul(
      nama: 'Pemrograman Mobile',
      hari: 1,
      jamMulai: '08:00',
      jamSelesai: '10:00',
      warna: 0xFF1D4ED8,
      semester: 1,
    );

    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    // Empty state awal
    expect(find.text('Belum ada tugas di Semester 1'), findsOneWidget);

    // 1. Tambah tugas pertama via FAB '+'
    await tester.tap(find.byTooltip('Tambah Tugas'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Judul Tugas *'),
      'Implementasi Modul Tugas',
    );
    await tester.ensureVisible(find.text('Tinggi'));
    await tester.tap(find.text('Tinggi'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Simpan Tugas'));
    await tester.tap(find.text('Simpan Tugas'));
    await tester.pumpAndSettle();

    expect(find.text('Tugas berhasil ditambahkan.'), findsOneWidget);
    expect(find.text('Implementasi Modul Tugas'), findsOneWidget);
    expect(find.text('Besok, 23:59'), findsOneWidget);

    // Tunggu SnackBar hilang
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // 2. Ketuk kartu -> buka BottomSheet Detail, tambah sub-tugas, centang, dan ubah status 3 tahap
    await tester.tap(find.text('Implementasi Modul Tugas'));
    await tester.pumpAndSettle();

    expect(find.text('Sub-tugas (Checklist)'), findsOneWidget);

    // Tambah sub-tugas inline
    await tester.ensureVisible(find.byKey(const ValueKey('input_subtugas_field')));
    await tester.enterText(
      find.byKey(const ValueKey('input_subtugas_field')),
      'Tulis unit test',
    );
    await tester.tap(find.byKey(const ValueKey('btn_tambah_subtugas')));
    await tester.pumpAndSettle();

    expect(find.text('Tulis unit test'), findsOneWidget);
    expect(find.text('0 dari 1 selesai'), findsOneWidget);

    // Centang sub-tugas satu-satunya -> progres jadi 1 dari 1 selesai & status otomatis naik ke Dikerjakan
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(find.text('1 dari 1 selesai'), findsOneWidget);

    // Ubah status 3 tahap di detail ke Selesai
    await tester.ensureVisible(
      find.byKey(const ValueKey('detail_status_selesai')),
    );
    await tester.tap(find.byKey(const ValueKey('detail_status_selesai')));
    await tester.pumpAndSettle();

    // Tutup BottomSheet Detail
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // Kartu kini tampil di grup Selesai dengan indikator "1/1 langkah"
    expect(find.byKey(const ValueKey('group_header_selesai')), findsOneWidget);
    expect(find.text('1/1 langkah'), findsOneWidget);

    // 3. Tambah tugas kedua (Prioritas Rendah) untuk uji Pencarian & Filter
    await tester.tap(find.byTooltip('Tambah Tugas'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Judul Tugas *'),
      'Resume Jurnal',
    );
    await tester.ensureVisible(find.text('Rendah'));
    await tester.tap(find.text('Rendah'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Simpan Tugas'));
    await tester.tap(find.text('Simpan Tugas'));
    await tester.pumpAndSettle();

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Uji Filter Status chip -> Selesai hanya menampilkan "Implementasi Modul Tugas"
    await tester.ensureVisible(
      find.byKey(const ValueKey('status_filter_selesai')),
    );
    await tester.tap(find.byKey(const ValueKey('status_filter_selesai')));
    await tester.pumpAndSettle();
    expect(find.text('Implementasi Modul Tugas'), findsOneWidget);
    expect(find.text('Resume Jurnal'), findsNothing);

    // Kembali ke Semua
    await tester.ensureVisible(
      find.byKey(const ValueKey('status_filter_semua')),
    );
    await tester.tap(find.byKey(const ValueKey('status_filter_semua')));
    await tester.pumpAndSettle();
    expect(find.text('Resume Jurnal'), findsOneWidget);

    // Uji Filter BottomSheet -> pilih Prioritas Rendah -> badge indikator aktif & hanya Resume Jurnal tampil
    await tester.tap(find.byTooltip('Filter Tugas'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Rendah'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terapkan'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('tugas_filter_badge')), findsOneWidget);
    expect(find.text('Resume Jurnal'), findsOneWidget);
    expect(find.text('Implementasi Modul Tugas'), findsNothing);

    // Reset Filter
    await tester.tap(find.text('Reset Filter'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tugas_filter_badge')), findsNothing);
    expect(find.text('Implementasi Modul Tugas'), findsOneWidget);

    // Uji Pencarian real-time di AppBar
    await tester.tap(find.byTooltip('Cari Tugas'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('tugas_search_field')),
      'jurnal',
    );
    await tester.pumpAndSettle();
    expect(find.text('Resume Jurnal'), findsOneWidget);
    expect(find.text('Implementasi Modul Tugas'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
