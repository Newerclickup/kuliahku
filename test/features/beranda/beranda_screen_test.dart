import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kuliahku/core/constants/app_constants.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/database/database_provider.dart';
import 'package:kuliahku/core/notifications/notification_provider.dart';
import 'package:kuliahku/core/notifications/notification_service.dart';
import 'package:kuliahku/core/theme/app_theme.dart';
import 'package:kuliahku/features/beranda/application/beranda_providers.dart';
import 'package:kuliahku/features/beranda/domain/beranda_logic.dart';
import 'package:kuliahku/features/beranda/presentation/beranda_screen.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_providers.dart';
import 'package:kuliahku/features/jadwal/data/matkul_repository.dart';
import 'package:kuliahku/features/keuangan/application/keuangan_providers.dart';
import 'package:kuliahku/features/keuangan/data/keuangan_repository.dart';
import 'package:kuliahku/features/profil/data/profil_repository.dart';
import 'package:kuliahku/features/profil/domain/profil_logic.dart';
import 'package:kuliahku/features/tugas/data/tugas_repository.dart';
import 'package:kuliahku/features/tugas/domain/tugas_models.dart';
import 'package:kuliahku/main.dart';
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
  // Kamis, 24 Desember 2026 pukul 12:30 (weekday = 4 -> Selamat siang)
  final fixedSiang = DateTime(2026, 12, 24, 12, 30);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedSampleData({required bool buatAbsenBahaya}) async {
    final profilRepo = ProfilRepository(db);
    final matkulRepo = MatkulRepository(db);
    final tugasRepo = TugasRepository(db);
    final keuanganRepo = KeuanganRepository(db);

    await profilRepo.saveProfil(
      const ProfilMahasiswa(
        nama: 'Kahlil',
        prodi: 'Informatika',
        avatarColorValue: 0xFF1D4ED8,
      ),
    );

    // 4 kelas pada hari Kamis (weekday = 4) untuk uji "+1 kelas lainnya"
    final m1 = await matkulRepo.insertMatkul(
      nama: 'Algoritma Lanjut',
      ruangan: 'Lab A',
      hari: 4,
      jamMulai: '08:00',
      jamSelesai: '10:00',
      warna: 0xFF0F766E,
      semester: 1,
      sks: 3,
    );
    final m2 = await matkulRepo.insertMatkul(
      nama: 'Pemrograman Mobile',
      ruangan: 'R.302',
      hari: 4,
      jamMulai: '12:00',
      jamSelesai: '13:05',
      warna: 0xFF1D4ED8,
      semester: 1,
      sks: 3,
    );
    await matkulRepo.insertMatkul(
      nama: 'Jaringan Komputer',
      ruangan: 'R.204',
      hari: 4,
      jamMulai: '14:00',
      jamSelesai: '16:00',
      warna: 0xFFD97706,
      semester: 1,
      sks: 3,
    );
    await matkulRepo.insertMatkul(
      nama: 'Etika Profesi',
      ruangan: 'R.105',
      hari: 4,
      jamMulai: '16:30',
      jamSelesai: '18:00',
      warna: 0xFF7C3AED,
      semester: 1,
      sks: 2,
    );

    if (buatAbsenBahaya) {
      await matkulRepo.updateAbsensi(
        id: m1,
        hadir: 5,
        izin: 1,
        sakit: 1,
        alpa: 3, // total tidak hadir 5 (> maks 4) -> bahaya
      );
    }

    // 2 tugas aktif (1 terlambat, 1 besok) + 1 tugas selesai
    await tugasRepo.insertTugas(
      semester: 1,
      matkulId: m2,
      judul: 'Laporan Praktikum PAM',
      prioritas: PrioritasTugas.tinggi,
      status: StatusTugas.dikerjakan,
      deadline: DateTime(2026, 12, 24, 10, 0), // terlambat
      now: fixedSiang,
    );
    await tugasRepo.insertTugas(
      semester: 1,
      matkulId: m1,
      judul: 'Quiz Struktur Data',
      prioritas: PrioritasTugas.sedang,
      status: StatusTugas.belumMulai,
      deadline: DateTime(2026, 12, 25, 23, 59),
      now: fixedSiang,
    );
    await tugasRepo.insertTugas(
      semester: 1,
      judul: 'Tugas Selesai Jangan Muncul',
      prioritas: PrioritasTugas.tinggi,
      status: StatusTugas.selesai,
      deadline: DateTime(2026, 12, 20, 23, 59),
      now: fixedSiang,
    );

    // Transaksi bulan Desember 2026
    await keuanganRepo.tambahTransaksi(
      jenis: AppConstants.jenisMasuk,
      jumlah: 1500000,
      kategori: 'Uang Saku',
      tanggal: DateTime(2026, 12, 2),
    );
    await keuanganRepo.tambahTransaksi(
      jenis: AppConstants.jenisKeluar,
      jumlah: 250000,
      kategori: 'Makan',
      tanggal: DateTime(2026, 12, 12),
    );
  }

  Widget buildIsolatedBeranda({
    required DateTime now,
    ThemeMode themeMode = ThemeMode.light,
    ValueChanged<BerandaTabTarget>? onNavigateTab,
  }) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        nowClockProvider.overrideWithValue(() => now),
        currentTimeProvider.overrideWithValue(now),
        notificationServiceProvider.overrideWithValue(
          _NoopNotificationService(),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        locale: const Locale('id', 'ID'),
        supportedLocales: const [Locale('id', 'ID')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: BerandaScreen(onNavigateTab: onNavigateTab),
      ),
    );
  }

  testWidgets(
      'Beranda bebas overflow di 360dp Light & Dark Mode, tampilkan sapaan, Hero LIVE, toggle sensor saldo, banner absen, & detail tugas',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await seedSampleData(buatAbsenBahaya: true);

    // 1. Render dalam Light Mode
    await tester.pumpWidget(
      buildIsolatedBeranda(now: fixedSiang, themeMode: ThemeMode.light),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Selamat siang, Kahlil'), findsOneWidget);
    expect(find.text('Kamis, 24 Desember 2026'), findsOneWidget);
    expect(find.text('Semester 1 ▾'), findsOneWidget);
    expect(find.text('K'), findsOneWidget);

    // Hero Card LIVE
    expect(find.text('LIVE'), findsWidgets);
    expect(find.text('Berakhir dalam 35 menit'), findsOneWidget);
    expect(find.text('Pemrograman Mobile'), findsWidgets);

    // Banner peringatan absen tampil karena ada matkul bahaya
    expect(
      find.byKey(const ValueKey('beranda_peringatan_absen_banner')),
      findsOneWidget,
    );

    // Kartu Keuangan + toggle sensor saldo
    expect(find.text('Rp 1.250.000'), findsOneWidget);
    expect(find.text('Rp 1.500.000'), findsOneWidget);
    expect(find.text('Rp 250.000'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('beranda_toggle_hide_saldo')));
    await tester.pumpAndSettle();

    expect(find.text(nominalDisensor), findsNWidgets(3));
    expect(find.text('Rp 1.250.000'), findsNothing);

    // 2 Kartu Mini Sejajar
    expect(find.text('4 Kelas • 11 SKS'), findsOneWidget);
    expect(find.text('2 Tugas Aktif'), findsOneWidget);
    expect(find.text('1 terlambat'), findsOneWidget);

    // Preview Jadwal Hari Ini (maks 3 + "+1 kelas lainnya")
    await tester.scrollUntilVisible(
      find.text('+1 kelas lainnya'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('+1 kelas lainnya'), findsOneWidget);

    // Preview Deadline Terdekat (tugas selesai tidak muncul, tap membuka TugasDetailSheet)
    await tester.scrollUntilVisible(
      find.text('Laporan Praktikum PAM'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Laporan Praktikum PAM'), findsOneWidget);
    expect(find.text('Quiz Struktur Data'), findsOneWidget);
    expect(find.text('Tugas Selesai Jangan Muncul'), findsNothing);

    await tester.tap(find.text('Laporan Praktikum PAM'));
    await tester.pumpAndSettle();
    expect(find.text('Sub-tugas (Checklist)'), findsOneWidget);
    Navigator.of(tester.element(find.text('Sub-tugas (Checklist)'))).pop();
    await tester.pumpAndSettle();

    // 2. Render ulang dalam Dark Mode di 360dp (memastikan bebas overflow & sensor persisten)
    await tester.pumpWidget(
      buildIsolatedBeranda(now: fixedSiang, themeMode: ThemeMode.dark),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(nominalDisensor), findsNWidgets(3));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets(
      'Banner Peringatan Absen TIDAK tampil saat semua matkul aman, dan Hero menampilkan kondisi Berikutnya / Selesai',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await seedSampleData(buatAbsenBahaya: false);

    // Pukul 10:45 -> kelas berikutnya Pemrograman Mobile (12:00) = 1 jam 15 menit lagi
    await tester.pumpWidget(
      buildIsolatedBeranda(now: DateTime(2026, 12, 24, 10, 45)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Selamat pagi, Kahlil'), findsOneWidget);
    expect(find.text('Berikutnya'), findsOneWidget);
    expect(find.text('Mulai dalam 1 jam 15 menit'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('beranda_peringatan_absen_banner')),
      findsNothing,
    );

    // Pukul 19:00 -> semua kelas hari ini selesai, besok kosong
    await tester.pumpWidget(
      buildIsolatedBeranda(now: DateTime(2026, 12, 24, 19, 0)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Selamat malam, Kahlil'), findsOneWidget);
    expect(find.text('Jadwal hari ini selesai'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets(
      'Seluruh pintasan navigasi Beranda berpindah ke tab yang tepat pada KuliahKuApp (GoRouter 5 tab)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await seedSampleData(buatAbsenBahaya: true);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          nowClockProvider.overrideWithValue(() => fixedSiang),
          currentTimeProvider.overrideWithValue(fixedSiang),
          keuanganClockProvider.overrideWithValue(() => fixedSiang),
          notificationServiceProvider.overrideWithValue(
            _NoopNotificationService(),
          ),
        ],
        child: const KuliahKuApp(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Tap Avatar Profil -> Tab Profil
    await tester.tap(find.byKey(const ValueKey('beranda_avatar_button')));
    await tester.pumpAndSettle();
    expect(find.text('Ringkasan Akademik'), findsOneWidget);

    // Kembali ke Beranda
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();

    // 2. Tap Kartu Keuangan -> Tab Keuangan
    await tester.tap(find.byKey(const ValueKey('beranda_keuangan_card')));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Catat Transaksi'), findsOneWidget);

    // Kembali ke Beranda
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();

    // 3. Tap Hero Card -> Tab Jadwal
    await tester.tap(find.byKey(const ValueKey('beranda_hero_card')));
    await tester.pumpAndSettle();
    expect(find.text('Jadwal Kuliah'), findsOneWidget);

    // Kembali ke Beranda
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();

    // 4. Tap Kartu Mini Tugas -> Tab Tugas
    await tester.ensureVisible(
      find.byKey(const ValueKey('beranda_mini_tugas_card')),
    );
    await tester.tap(find.byKey(const ValueKey('beranda_mini_tugas_card')));
    await tester.pumpAndSettle();
    expect(find.text('Daftar Tugas'), findsOneWidget);

    // Kembali ke Beranda
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();

    final berandaScrollable = find.descendant(
      of: find.byKey(const ValueKey('beranda_scroll_view')),
      matching: find.byType(Scrollable),
    );

    // 5. Tap "Lihat Semua" pada seksi Jadwal Hari Ini -> Tab Jadwal
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('beranda_lihat_semua_jadwal')),
      200,
      scrollable: berandaScrollable,
    );
    await tester.tap(find.byKey(const ValueKey('beranda_lihat_semua_jadwal')));
    await tester.pumpAndSettle();
    expect(find.text('Jadwal Kuliah'), findsOneWidget);

    // Kembali ke Beranda
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();

    // 6. Tap "Lihat Semua" pada seksi Deadline Terdekat -> Tab Tugas
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('beranda_lihat_semua_tugas')),
      200,
      scrollable: berandaScrollable,
    );
    await tester.tap(find.byKey(const ValueKey('beranda_lihat_semua_tugas')));
    await tester.pumpAndSettle();
    expect(find.text('Daftar Tugas'), findsOneWidget);

    // Bersihkan widget tree sebelum dispose
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
