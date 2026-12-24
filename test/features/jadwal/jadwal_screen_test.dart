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
import 'package:kuliahku/features/jadwal/presentation/jadwal_screen.dart';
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
  // Rabu, 9 Desember 2026 pukul 08:30
  final fixedWednesday = DateTime(2026, 12, 9, 8, 30);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildTestApp({DateTime? currentTime}) {
    final now = currentTime ?? fixedWednesday;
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
        locale: const Locale('id', 'ID'),
        supportedLocales: const [Locale('id', 'ID')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const JadwalScreen(),
      ),
    );
  }

  testWidgets(
      'Alur lengkap UI Jadwal: 7 hari (Sen–Min), kalender, pengingat, tambah, edit, hapus',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    // Header & sub-header Rabu, 9 Desember + 7 kotak hari (termasuk Min)
    expect(find.text('Jadwal Kuliah'), findsOneWidget);
    expect(find.text('Rabu, 9 Desember'), findsOneWidget);
    expect(find.text('0 Mata Kuliah'), findsOneWidget);
    expect(find.text('Min'), findsOneWidget);
    expect(find.text('Belum ada jadwal kuliah'), findsOneWidget);

    // Ketuk Minggu -> menampilkan Minggu, 13 Desember
    await tester.tap(find.text('Min'));
    await tester.pumpAndSettle();
    expect(find.text('Minggu, 13 Desember'), findsOneWidget);

    // Kembali ke Hari ini (Rabu, 9 Desember)
    await tester.tap(find.text('Hari ini'));
    await tester.pumpAndSettle();
    expect(find.text('Rabu, 9 Desember'), findsOneWidget);

    // Buka pop-up kalender -> batalkan -> state tetap Rabu, 9 Desember
    await tester.tap(find.byTooltip('Pilih Tanggal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Rabu, 9 Desember'), findsOneWidget);

    // Buka pop-up kalender -> pilih tanggal 16 Desember 2026
    await tester.tap(find.byTooltip('Pilih Tanggal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('16'));
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();
    expect(find.text('Rabu, 16 Desember'), findsOneWidget);

    // Ketuk tombol "Hari ini" -> kembali ke Rabu, 9 Desember
    await tester.tap(find.text('Hari ini'));
    await tester.pumpAndSettle();
    expect(find.text('Rabu, 9 Desember'), findsOneWidget);

    // Tambah mata kuliah baru (default pengingat: 30 mnt)
    await tester.tap(find.byTooltip('Tambah Mata Kuliah'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama Mata Kuliah *'),
      'Pemrograman Mobile',
    );
    await tester.ensureVisible(find.text('Simpan Mata Kuliah'));
    await tester.tap(find.text('Simpan Mata Kuliah'));
    await tester.pumpAndSettle();

    expect(find.text('Mata kuliah berhasil ditambahkan.'), findsOneWidget);
    expect(find.text('1 Mata Kuliah'), findsOneWidget);
    expect(find.text('Pemrograman Mobile'), findsOneWidget);
    expect(find.text('08:00 – 09:40'), findsOneWidget);
    expect(find.text('30 mnt'), findsOneWidget);
    expect(find.text('Sedang berlangsung'), findsOneWidget);

    // Edit mata kuliah -> pastikan field opsional null tampil kosong & ubah pengingat ke Mati
    await tester.tap(find.byTooltip('Opsi mata kuliah'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Mata Kuliah'), findsOneWidget);
    expect(find.text('null'), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama Mata Kuliah *'),
      'Pemrograman Mobile Lanjut',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Ruangan (Opsional)'),
      'Lab R.302',
    );
    await tester.ensureVisible(find.text('Mati'));
    await tester.tap(find.text('Mati'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Simpan Perubahan'));
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();

    expect(find.text('Mata kuliah berhasil diperbarui.'), findsOneWidget);
    expect(find.text('1 Mata Kuliah'), findsOneWidget);
    expect(find.text('Pemrograman Mobile Lanjut'), findsOneWidget);
    expect(find.text('Lab R.302'), findsOneWidget);
    expect(find.text('30 mnt'), findsNothing);

    // Hapus mata kuliah dengan dialog konfirmasi
    await tester.tap(find.byTooltip('Opsi mata kuliah'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Hapus Mata Kuliah?'), findsOneWidget);
    expect(
      find.textContaining('Tugas yang terkait tetap tersimpan tanpa mata kuliah'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('0 Mata Kuliah'), findsOneWidget);
    expect(find.text('Belum ada jadwal kuliah'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets(
      'UX Polish: titik 0/1/2/3 (termasuk Minggu), jeda antar kelas, status live, dan swipe PageView',
      (WidgetTester tester) async {
    final repo = MatkulRepository(db);

    // Senin (1): 0 matkul -> 0 titik
    // Selasa (2): 1 matkul -> 1 titik
    await repo.insertMatkul(
      nama: 'Aljabar Linear',
      hari: 2,
      jamMulai: '08:00',
      jamSelesai: '09:40',
      warna: 0xFF1D4ED8,
    );

    // Rabu (3): 2 matkul -> 2 titik + 1 pill jeda "Jeda 30 menit"
    await repo.insertMatkul(
      nama: 'Pemrograman Mobile',
      hari: 3,
      jamMulai: '08:00',
      jamSelesai: '09:40',
      warna: 0xFF1D4ED8,
    );
    await repo.insertMatkul(
      nama: 'Basis Data',
      hari: 3,
      jamMulai: '10:10',
      jamSelesai: '11:50',
      warna: 0xFF0F766E,
    );

    // Minggu (7): 4 matkul -> maks 3 titik
    for (var i = 0; i < 4; i++) {
      final startHour = (8 + i * 2).toString().padLeft(2, '0');
      final endHour = (9 + i * 2).toString().padLeft(2, '0');
      await repo.insertMatkul(
        nama: 'Kelas Minggu $i',
        hari: 7,
        jamMulai: '$startHour:00',
        jamSelesai: '$endHour:00',
        warna: 0xFF7C3AED,
      );
    }

    // Waktu aktif: Rabu, 9 Desember 2026 pukul 09:20
    // -> Pemrograman Mobile (08:00–09:40): Sedang berlangsung
    // -> Basis Data (10:10–11:50): Mulai 50 menit lagi
    await tester.pumpWidget(
      buildTestApp(currentTime: DateTime(2026, 12, 9, 9, 20)),
    );
    await tester.pumpAndSettle();

    // Verifikasi jumlah titik penanda: Senin=0, Selasa=1, Rabu=2, Minggu=3 (dari 4 matkul)
    expect(find.byKey(const ValueKey('day_dot_1_0')), findsNothing);
    expect(find.byKey(const ValueKey('day_dot_2_0')), findsOneWidget);
    expect(find.byKey(const ValueKey('day_dot_2_1')), findsNothing);
    expect(find.byKey(const ValueKey('day_dot_3_0')), findsOneWidget);
    expect(find.byKey(const ValueKey('day_dot_3_1')), findsOneWidget);
    expect(find.byKey(const ValueKey('day_dot_3_2')), findsNothing);
    expect(find.byKey(const ValueKey('day_dot_7_0')), findsOneWidget);
    expect(find.byKey(const ValueKey('day_dot_7_1')), findsOneWidget);
    expect(find.byKey(const ValueKey('day_dot_7_2')), findsOneWidget);
    expect(find.byKey(const ValueKey('day_dot_7_3')), findsNothing);

    // Verifikasi status live & pill jeda di Rabu (hari ini)
    expect(find.text('Sedang berlangsung'), findsOneWidget);
    expect(find.text('Mulai 50 menit lagi'), findsOneWidget);
    expect(find.text('Jeda 30 menit'), findsOneWidget);

    // Swipe PageView ke kiri -> pindah ke Kamis (10 Desember)
    await tester.fling(find.byType(PageView), const Offset(-500, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Kamis, 10 Desember'), findsOneWidget);
    expect(find.text('Belum ada jadwal kuliah'), findsOneWidget);

    // Swipe PageView ke kanan -> kembali ke Rabu (9 Desember)
    await tester.fling(find.byType(PageView), const Offset(500, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Rabu, 9 Desember'), findsOneWidget);
    expect(find.text('Sedang berlangsung'), findsOneWidget);

    // Pindah ke Rabu minggu depan (16 Desember) lewat showDatePicker -> status live TIDAK tampil
    await tester.tap(find.byTooltip('Pilih Tanggal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('16'));
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();

    expect(find.text('Rabu, 16 Desember'), findsOneWidget);
    expect(find.text('Pemrograman Mobile'), findsOneWidget);
    expect(find.text('Sedang berlangsung'), findsNothing);
    expect(find.text('Mulai 50 menit lagi'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets(
      'Tahap 2.7: Toggle Harian <-> Grid Mingguan (layar sempit 360dp) & Quick Search navigasi ke hari matkul',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final repo = MatkulRepository(db);
    await repo.insertMatkul(
      nama: 'Pemrograman Mobile',
      dosen: 'Dr. Budi',
      ruangan: 'Lab R.302',
      hari: 1,
      jamMulai: '08:00',
      jamSelesai: '10:00',
      warna: 0xFF1D4ED8,
    );
    await repo.insertMatkul(
      nama: 'Basis Data',
      dosen: 'Ibu Sari',
      ruangan: 'R.204',
      hari: 5,
      jamMulai: '13:00',
      jamSelesai: '14:30',
      warna: 0xFF0F766E,
    );

    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    // Awal: Rabu, 9 Desember (Harian)
    expect(find.text('Rabu, 9 Desember'), findsOneWidget);

    // Toggle ke Mode Grid 1 Minggu -> bar 7 hari & PageView disembunyikan, Grid tampil tanpa overflow
    await tester.tap(find.byTooltip('Tampilan Grid Mingguan'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Tampilan Harian'), findsOneWidget);
    expect(find.byType(PageView), findsNothing);
    expect(find.text('Pemrograman Mobile'), findsOneWidget);
    expect(find.text('Basis Data'), findsOneWidget);

    // Toggle kembali ke Mode Harian
    await tester.tap(find.byTooltip('Tampilan Harian'));
    await tester.pumpAndSettle();
    expect(find.byType(PageView), findsOneWidget);
    expect(find.text('Rabu, 9 Desember'), findsOneWidget);

    // Buka Quick Search -> panduan awal tampil
    await tester.tap(find.byTooltip('Cari Jadwal'));
    await tester.pumpAndSettle();
    expect(find.text('Cari nama matkul, dosen, atau ruangan...'), findsOneWidget);

    // Cari yang tidak ada -> empty state
    await tester.enterText(find.byType(TextField), 'Kriptografi');
    await tester.pumpAndSettle();
    expect(find.text('Jadwal tidak ditemukan'), findsOneWidget);

    // Cari berdasarkan dosen "Ibu Sari" -> menemukan Basis Data (Jumat)
    await tester.enterText(find.byType(TextField), 'sari');
    await tester.pumpAndSettle();
    expect(find.text('Basis Data'), findsOneWidget);
    expect(find.text('Jumat'), findsOneWidget);

    // Ketuk hasil -> menutup pencarian & langsung berpindah ke hari Jumat (11 Desember)
    await tester.tap(find.text('Basis Data'));
    await tester.pumpAndSettle();
    expect(find.byType(PageView), findsOneWidget);
    expect(find.text('Jumat, 11 Desember'), findsOneWidget);
    expect(find.text('Basis Data'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets(
      'Tahap 2.8: Ringkasan Semester/SKS, pindah semester memfilter jadwal, & pelacak kehadiran reaktif',
      (WidgetTester tester) async {
    final repo = MatkulRepository(db);
    await repo.insertMatkul(
      nama: 'Pemrograman Mobile',
      hari: 3,
      jamMulai: '08:00',
      jamSelesai: '09:40',
      warna: 0xFF1D4ED8,
      semester: 1,
      sks: 3,
      totalPertemuan: 16,
      minKehadiranPersen: 75,
    );
    await repo.insertMatkul(
      nama: 'Basis Data',
      hari: 3,
      jamMulai: '10:00',
      jamSelesai: '11:40',
      warna: 0xFF0F766E,
      semester: 1,
      sks: 3,
      totalPertemuan: 16,
      minKehadiranPersen: 75,
    );
    await repo.insertMatkul(
      nama: 'Skripsi & Seminar',
      hari: 3,
      jamMulai: '13:00',
      jamSelesai: '15:00',
      warna: 0xFF7C3AED,
      semester: 7,
      sks: 6,
      totalPertemuan: 16,
      minKehadiranPersen: 75,
    );

    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    // Header menampilkan Semester 1 & 6 SKS • 2 Matkul
    expect(find.text('Semester 1'), findsOneWidget);
    expect(find.text('6 SKS • 2 Matkul'), findsOneWidget);
    expect(find.text('Pemrograman Mobile'), findsOneWidget);
    expect(find.text('Skripsi & Seminar'), findsNothing);

    // Ketuk kartu Pemrograman Mobile -> buka BottomSheet Detail & Pelacak Kehadiran
    await tester.tap(find.text('Pemrograman Mobile'));
    await tester.pumpAndSettle();

    expect(find.text('Pelacak Kehadiran & Jatah Absen'), findsOneWidget);
    expect(find.text('Hadir 0 / 16 pertemuan'), findsOneWidget);
    expect(find.textContaining('Sisa jatah tidak hadir: 4 kali'), findsOneWidget);

    // Ketuk '+' pada Hadir -> reaktif menjadi Hadir 1 / 16 pertemuan
    await tester.tap(find.byTooltip('Tambah Hadir'));
    await tester.pumpAndSettle();
    expect(find.text('Hadir 1 / 16 pertemuan'), findsOneWidget);

    // Ketuk '+' pada Alpa 3 kali -> sisa jatah tinggal 1 kali (Waspada)
    for (var i = 0; i < 3; i++) {
      await tester.ensureVisible(find.byTooltip('Tambah Alpa'));
      await tester.tap(find.byTooltip('Tambah Alpa'));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('tinggal 1 kali'), findsOneWidget);

    // Tutup BottomSheet Detail
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // Pindah ke Semester 7 via SemesterPickerSheet
    await tester.tap(find.text('Semester 1'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih Semester'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Semester 7'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Semester 7'));
    await tester.pumpAndSettle();

    // Daftar jadwal terfilter ke Semester 7 (6 SKS • 1 Matkul)
    expect(find.text('Semester 7'), findsOneWidget);
    expect(find.text('6 SKS • 1 Matkul'), findsOneWidget);
    expect(find.text('Skripsi & Seminar'), findsOneWidget);
    expect(find.text('Pemrograman Mobile'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
