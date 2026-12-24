import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/database/database_provider.dart';
import 'package:kuliahku/core/notifications/notification_provider.dart';
import 'package:kuliahku/core/notifications/notification_service.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_logic.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_providers.dart';

class _ScheduledCall {
  const _ScheduledCall({
    required this.matkulId,
    required this.title,
    required this.body,
    required this.scheduledDate,
  });

  final int matkulId;
  final String title;
  final String body;
  final DateTime scheduledDate;
}

class _FakeNotificationService implements NotificationService {
  bool permissionGranted = true;
  int permissionRequestCount = 0;
  final List<_ScheduledCall> scheduledCalls = [];
  final List<int> cancelledMatkulIds = [];

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermissionIfNeeded() async {
    permissionRequestCount++;
    return permissionGranted;
  }

  @override
  Future<void> scheduleJadwalReminder({
    required int matkulId,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    scheduledCalls.add(
      _ScheduledCall(
        matkulId: matkulId,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
      ),
    );
  }

  @override
  Future<void> cancelJadwalReminder(int matkulId) async {
    cancelledMatkulIds.add(matkulId);
  }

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
  Future<bool> showTestNotification() async => permissionGranted;
}

void main() {
  group('SelectedDateNotifier & Derived SelectedHariProvider (7 Hari)', () {
    test('perpindahan tanggal acuan (termasuk Minggu -> 7) dan reset ke hari ini',
        () {
      final rabu = DateTime(2026, 12, 9, 10, 0);
      final container = ProviderContainer(
        overrides: [
          nowClockProvider.overrideWithValue(() => rabu),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(selectedDateProvider), DateTime(2026, 12, 9));
      expect(container.read(selectedHariProvider), 3);

      // Pilih hari Minggu (27 Desember 2026) -> derived hari = 7 pada minggu 21–27 Des
      final minggu = DateTime(2026, 12, 27);
      container.read(selectedDateProvider.notifier).setDate(minggu);

      expect(container.read(selectedDateProvider), DateTime(2026, 12, 27));
      expect(container.read(selectedHariProvider), 7);
      final weekDates = getWeekDates(container.read(selectedDateProvider));
      expect(weekDates, hasLength(7));
      expect(weekDates.first, DateTime(2026, 12, 21));
      expect(weekDates.last, DateTime(2026, 12, 27));

      // Pindah hari dalam minggu aktif (Senin = 1 -> 21 Desember 2026)
      container.read(selectedDateProvider.notifier).setHariDalamMingguAktif(1);
      expect(container.read(selectedDateProvider), DateTime(2026, 12, 21));
      expect(container.read(selectedHariProvider), 1);

      // Reset ke Hari ini -> kembali ke Rabu, 9 Desember 2026
      container.read(selectedDateProvider.notifier).resetKeHariIni();

      expect(container.read(selectedDateProvider), DateTime(2026, 12, 9));
      expect(container.read(selectedHariProvider), 3);
    });

    test('reset ke hari ini saat hari ini adalah Minggu -> hari 7 minggu berjalan',
        () {
      final mingguIni = DateTime(2026, 12, 13, 18, 0);
      final container = ProviderContainer(
        overrides: [
          nowClockProvider.overrideWithValue(() => mingguIni),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(selectedDateProvider), DateTime(2026, 12, 13));
      expect(container.read(selectedHariProvider), 7);

      // Pindah ke tanggal lain dulu
      container
          .read(selectedDateProvider.notifier)
          .setDate(DateTime(2026, 11, 5));
      expect(container.read(selectedHariProvider), 4);

      // Reset ke Hari ini
      container.read(selectedDateProvider.notifier).resetKeHariIni();

      expect(container.read(selectedDateProvider), DateTime(2026, 12, 13));
      expect(container.read(selectedHariProvider), 7);
      final weekDates = getWeekDates(container.read(selectedDateProvider));
      expect(weekDates.first, DateTime(2026, 12, 7));
      expect(weekDates.last, DateTime(2026, 12, 13));
    });
  });

  group('jadwalCountPerHariProvider — Agregasi Map 1..7', () {
    late AppDatabase db;
    late ProviderContainer container;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('menghasilkan Map key 1..7 yang akurat termasuk hari Minggu',
        () async {
      final repo = container.read(matkulRepositoryProvider);
      await repo.insertMatkul(
        nama: 'Selasa 1',
        hari: 2,
        jamMulai: '08:00',
        jamSelesai: '09:00',
        warna: 0xFF1D4ED8,
      );
      await repo.insertMatkul(
        nama: 'Rabu 1',
        hari: 3,
        jamMulai: '08:00',
        jamSelesai: '09:00',
        warna: 0xFF1D4ED8,
      );
      await repo.insertMatkul(
        nama: 'Rabu 2',
        hari: 3,
        jamMulai: '10:00',
        jamSelesai: '11:00',
        warna: 0xFF1D4ED8,
      );
      for (var i = 0; i < 4; i++) {
        final startHour = (8 + i * 2).toString().padLeft(2, '0');
        final endHour = (9 + i * 2).toString().padLeft(2, '0');
        await repo.insertMatkul(
          nama: 'Minggu $i',
          hari: 7,
          jamMulai: '$startHour:00',
          jamSelesai: '$endHour:00',
          warna: 0xFF0F766E,
        );
      }

      // Aktifkan listener agar StreamProvider tetap hidup saat menunggu emit pertama
      final sub = container.listen(allMatkulProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(allMatkulProvider.future);
      final counts = container.read(jadwalCountPerHariProvider);

      expect(counts.keys.toList(), [1, 2, 3, 4, 5, 6, 7]);
      expect(counts[1], 0);
      expect(counts[2], 1);
      expect(counts[3], 2);
      expect(counts[7], 4);
    });
  });

  group('JadwalActionNotifier — Sinkronisasi Notifikasi & Fail-Safe', () {
    late AppDatabase db;
    late _FakeNotificationService fakeNotif;
    late ProviderContainer container;
    final fixedNow = DateTime(2026, 12, 9, 10, 0); // Rabu 10:00

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      fakeNotif = _FakeNotificationService();
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          notificationServiceProvider.overrideWithValue(fakeNotif),
          nowClockProvider.overrideWithValue(() => fixedNow),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test(
        'tambah/ubah dengan pengingat aktif menjadwalkan notifikasi, '
        'ubah ke Mati dan hapus membatalkan notifikasi', () async {
      final notifier = container.read(jadwalActionProvider.notifier);

      // Tambah matkul Kamis 08:00 dengan pengingat 30 mnt
      final addResult = await notifier.tambahMatkul(
        nama: 'Pemrograman Mobile',
        ruangan: 'Lab R.302',
        hari: 4,
        jamMulai: '08:00',
        jamSelesai: '09:40',
        warna: 0xFF1D4ED8,
        pengingatMenit: 30,
      );
      expect(addResult.warningMessage, isNull);
      expect(fakeNotif.permissionRequestCount, 1);
      expect(fakeNotif.scheduledCalls, hasLength(1));
      expect(
        fakeNotif.scheduledCalls.last.title,
        '30 menit lagi: Pemrograman Mobile',
      );
      expect(
        fakeNotif.scheduledCalls.last.body,
        'Mulai 08:00 • Lab R.302',
      );
      expect(
        fakeNotif.scheduledCalls.last.scheduledDate,
        DateTime(2026, 12, 10, 7, 30),
      );

      final savedId = fakeNotif.scheduledCalls.last.matkulId;

      // Ubah ke pengingat 15 mnt -> cancel lama lalu jadwalkan ulang
      final editActiveResult = await notifier.ubahMatkul(
        id: savedId,
        nama: 'Pemrograman Mobile',
        ruangan: null,
        hari: 4,
        jamMulai: '08:00',
        jamSelesai: '09:40',
        warna: 0xFF1D4ED8,
        pengingatMenit: 15,
      );
      expect(editActiveResult.warningMessage, isNull);
      expect(fakeNotif.cancelledMatkulIds, [savedId]);
      expect(fakeNotif.scheduledCalls, hasLength(2));
      expect(
        fakeNotif.scheduledCalls.last.body,
        'Mulai 08:00 – 09:40',
      );
      expect(
        fakeNotif.scheduledCalls.last.scheduledDate,
        DateTime(2026, 12, 10, 7, 45),
      );

      // Ubah ke Mati (null) -> cancel lama, tidak jadwalkan ulang
      await notifier.ubahMatkul(
        id: savedId,
        nama: 'Pemrograman Mobile',
        hari: 4,
        jamMulai: '08:00',
        jamSelesai: '09:40',
        warna: 0xFF1D4ED8,
        pengingatMenit: null,
      );
      expect(fakeNotif.cancelledMatkulIds, [savedId, savedId]);
      expect(fakeNotif.scheduledCalls, hasLength(2));

      // Hapus -> hapus dari DB & batalkan notifikasi
      await notifier.hapusMatkul(savedId);
      expect(fakeNotif.cancelledMatkulIds, [savedId, savedId, savedId]);
      expect(
        await container.read(matkulRepositoryProvider).getMatkulByHari(4),
        isEmpty,
      );
    });

    test(
        'fail-safe: saat izin notifikasi ditolak, data tetap tersimpan di DB '
        'dan mengembalikan pesan peringatan informatif', () async {
      fakeNotif.permissionGranted = false;
      final notifier = container.read(jadwalActionProvider.notifier);

      final result = await notifier.tambahMatkul(
        nama: 'Sistem Terdistribusi',
        hari: 7,
        jamMulai: '09:00',
        jamSelesai: '10:40',
        warna: 0xFF7C3AED,
        pengingatMenit: 30,
      );

      expect(result.warningMessage, isNotNull);
      expect(result.warningMessage, contains('izin notifikasi'));
      expect(fakeNotif.scheduledCalls, isEmpty);

      final saved =
          await container.read(matkulRepositoryProvider).getMatkulByHari(7);
      expect(saved, hasLength(1));
      expect(saved.first.nama, 'Sistem Terdistribusi');
      expect(saved.first.pengingatMenit, 30);
    });

    test(
        'Tahap 2.8: pindah semester membatalkan notifikasi semester lama dan '
        'menjadwalkan ulang notifikasi semester baru', () async {
      final notifier = container.read(jadwalActionProvider.notifier);

      // Tambah matkul di Semester 1 (aktif) dengan pengingat 30 mnt
      await notifier.tambahMatkul(
        nama: 'Matkul Sem 1',
        hari: 4,
        jamMulai: '08:00',
        jamSelesai: '09:40',
        warna: 0xFF1D4ED8,
        pengingatMenit: 30,
        semester: 1,
      );
      // Tambah matkul di Semester 5 (non-aktif) -> tidak langsung dijadwalkan
      await notifier.tambahMatkul(
        nama: 'Matkul Sem 5',
        hari: 5,
        jamMulai: '10:00',
        jamSelesai: '11:40',
        warna: 0xFF0F766E,
        pengingatMenit: 15,
        semester: 5,
      );

      expect(fakeNotif.scheduledCalls, hasLength(1));
      final sem1Id = fakeNotif.scheduledCalls.first.matkulId;

      // Pindah ke Semester 5 -> cancel Matkul Sem 1, jadwalkan Matkul Sem 5
      final warning = await notifier.gantiSemesterAktif(5);
      expect(warning, isNull);
      expect(fakeNotif.cancelledMatkulIds, contains(sem1Id));
      expect(fakeNotif.scheduledCalls, hasLength(2));
      expect(fakeNotif.scheduledCalls.last.title, '15 menit lagi: Matkul Sem 5');
      expect(
        await container.read(matkulRepositoryProvider).getActiveSemester(),
        5,
      );
    });
  });
}
