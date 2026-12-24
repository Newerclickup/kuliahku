import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/database/database_provider.dart';
import 'package:kuliahku/core/notifications/notification_provider.dart';
import 'package:kuliahku/core/notifications/notification_service.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_providers.dart';
import 'package:kuliahku/features/jadwal/data/matkul_repository.dart';
import 'package:kuliahku/features/tugas/application/tugas_providers.dart';
import 'package:kuliahku/features/tugas/data/tugas_repository.dart';
import 'package:kuliahku/features/tugas/domain/tugas_models.dart';

class _ScheduledTugasCall {
  const _ScheduledTugasCall({
    required this.tugasId,
    required this.notificationId,
    required this.title,
    required this.body,
    required this.scheduledDate,
  });

  final int tugasId;
  final int notificationId;
  final String title;
  final String body;
  final DateTime scheduledDate;
}

class _IsolatedFakeNotificationService implements NotificationService {
  bool permissionGranted = true;
  bool failJadwalSchedule = false;
  bool failTugasSchedule = false;

  final List<int> scheduledJadwalNotifIds = [];
  final List<int> cancelledJadwalNotifIds = [];
  final List<_ScheduledTugasCall> scheduledTugasCalls = [];
  final List<int> cancelledTugasNotifIds = [];

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermissionIfNeeded() async => permissionGranted;

  @override
  Future<void> scheduleJadwalReminder({
    required int matkulId,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    if (failJadwalSchedule) {
      throw Exception('Jadwal notification failure');
    }
    scheduledJadwalNotifIds.add(
      NotificationService.jadwalNotificationId(matkulId),
    );
  }

  @override
  Future<void> cancelJadwalReminder(int matkulId) async {
    cancelledJadwalNotifIds.add(
      NotificationService.jadwalNotificationId(matkulId),
    );
  }

  @override
  Future<void> scheduleTugasReminder({
    required int tugasId,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    if (failTugasSchedule) {
      throw Exception('Tugas notification failure');
    }
    scheduledTugasCalls.add(
      _ScheduledTugasCall(
        tugasId: tugasId,
        notificationId: NotificationService.tugasNotificationId(tugasId),
        title: title,
        body: body,
        scheduledDate: scheduledDate,
      ),
    );
  }

  @override
  Future<void> cancelTugasReminder(int tugasId) async {
    cancelledTugasNotifIds.add(
      NotificationService.tugasNotificationId(tugasId),
    );
  }

  @override
  Future<bool> showTestNotification() async => permissionGranted;
}

void main() {
  group('TugasRepository — CRUD, Cascade Delete, ON DELETE SET NULL, & Migrasi v3->v4',
      () {
    test(
        'CRUD tugas & sub_tugas, cascade delete sub_tugas, ON DELETE SET NULL saat matkul dihapus, '
        'dan transisi status + completedAt', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final matkulRepo = MatkulRepository(db);
      final tugasRepo = TugasRepository(db);
      final fixedNow = DateTime(2026, 12, 9, 10, 0);

      final matkulId = await matkulRepo.insertMatkul(
        nama: 'Pemrograman Mobile',
        hari: 2,
        jamMulai: '08:00',
        jamSelesai: '10:00',
        warna: 0xFF1D4ED8,
        semester: 3,
      );

      final tugasId = await tugasRepo.insertTugas(
        semester: 3,
        matkulId: matkulId,
        judul: 'Proyek UAS Flutter',
        deskripsi: 'Implementasi modul Tugas',
        jenis: JenisTugas.proyek,
        prioritas: PrioritasTugas.tinggi,
        status: StatusTugas.belumMulai,
        deadline: DateTime(2026, 12, 15, 23, 59),
        pengingatMenit: 1440,
        now: fixedNow,
      );

      final sub1 = await tugasRepo.insertSubTugas(
        tugasId: tugasId,
        judul: 'Desain database',
      );
      final sub2 = await tugasRepo.insertSubTugas(
        tugasId: tugasId,
        judul: 'Buat UI halaman',
      );

      var fetched = await tugasRepo.getTugasById(tugasId);
      expect(fetched, isNotNull);
      expect(fetched!.namaMatkul, 'Pemrograman Mobile');
      expect(fetched.warnaMatkul, 0xFF1D4ED8);
      expect(fetched.status, StatusTugas.belumMulai);
      expect(fetched.completedAt, isNull);
      expect(fetched.subTugas, hasLength(2));
      expect(fetched.subTugas[0].judul, 'Desain database');
      expect(fetched.subTugas[1].judul, 'Buat UI halaman');

      // Centang semua sub-tugas saat status masih belumMulai -> naik otomatis ke dikerjakan
      final autoPromoted1 = await tugasRepo.toggleSubTugas(
        subTugasId: sub1,
        isSelesai: true,
      );
      expect(autoPromoted1, isFalse);
      final autoPromoted2 = await tugasRepo.toggleSubTugas(
        subTugasId: sub2,
        isSelesai: true,
      );
      expect(autoPromoted2, isTrue);

      fetched = await tugasRepo.getTugasById(tugasId);
      expect(fetched!.status, StatusTugas.dikerjakan);
      expect(fetched.completedAt, isNull);

      // Transisi ke selesai -> completedAt terisi
      final doneTime = DateTime(2026, 12, 10, 14, 30);
      await tugasRepo.updateStatusTugas(
        id: tugasId,
        status: StatusTugas.selesai,
        now: doneTime,
      );
      fetched = await tugasRepo.getTugasById(tugasId);
      expect(fetched!.status, StatusTugas.selesai);
      expect(fetched.completedAt, doneTime);

      // Transisi balik ke dikerjakan -> completedAt kembali null
      await tugasRepo.updateStatusTugas(
        id: tugasId,
        status: StatusTugas.dikerjakan,
        now: doneTime.add(const Duration(hours: 1)),
      );
      fetched = await tugasRepo.getTugasById(tugasId);
      expect(fetched!.status, StatusTugas.dikerjakan);
      expect(fetched.completedAt, isNull);

      // Hapus matkul -> ON DELETE SET NULL pada tugas, tugas & sub_tugas tetap utuh
      await matkulRepo.deleteMatkul(matkulId);
      fetched = await tugasRepo.getTugasById(tugasId);
      expect(fetched, isNotNull);
      expect(fetched!.matkulId, isNull);
      expect(fetched.namaMatkul, isNull);
      expect(fetched.subTugas, hasLength(2));

      // Hapus tugas -> CASCADE DELETE sub_tugas
      await tugasRepo.deleteTugas(tugasId);
      expect(await tugasRepo.getTugasById(tugasId), isNull);
      final orphanSubs = await db.select(db.subTugas).get();
      expect(orphanSubs, isEmpty);
    });

    test(
        'migrasi aman dari skema v3 ke v4 mempertahankan seluruh data matkul, tugas, transaksi, budget, dan membuat sub_tugas',
        () async {
      final executor = NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute('''
            CREATE TABLE matkul (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              nama TEXT NOT NULL,
              dosen TEXT NULL,
              ruangan TEXT NULL,
              hari INTEGER NOT NULL,
              jam_mulai TEXT NOT NULL,
              jam_selesai TEXT NOT NULL,
              warna INTEGER NOT NULL,
              pengingat_menit INTEGER NULL,
              semester INTEGER NOT NULL DEFAULT 1,
              sks INTEGER NOT NULL DEFAULT 3,
              total_pertemuan INTEGER NOT NULL DEFAULT 16,
              min_kehadiran_persen INTEGER NOT NULL DEFAULT 75,
              hadir INTEGER NOT NULL DEFAULT 0,
              izin INTEGER NOT NULL DEFAULT 0,
              sakit INTEGER NOT NULL DEFAULT 0,
              alpa INTEGER NOT NULL DEFAULT 0
            );
          ''');
          rawDb.execute('''
            CREATE TABLE app_settings (
              key TEXT NOT NULL PRIMARY KEY,
              value TEXT NOT NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE tugas (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              judul TEXT NOT NULL,
              deskripsi TEXT NULL,
              matkul_id INTEGER NULL REFERENCES matkul(id) ON DELETE SET NULL,
              deadline INTEGER NOT NULL,
              prioritas INTEGER NOT NULL CHECK (prioritas BETWEEN 1 AND 3),
              selesai INTEGER NOT NULL DEFAULT 0,
              pengingat_menit INTEGER NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE transaksi (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              jenis TEXT NOT NULL CHECK (jenis IN ('masuk', 'keluar')),
              jumlah INTEGER NOT NULL CHECK (jumlah > 0),
              kategori TEXT NOT NULL,
              catatan TEXT NULL,
              tanggal INTEGER NOT NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE budget (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              bulan TEXT NOT NULL UNIQUE,
              jumlah INTEGER NOT NULL CHECK (jumlah >= 0)
            );
          ''');

          rawDb.execute('''
            INSERT INTO matkul (id, nama, hari, jam_mulai, jam_selesai, warna, semester)
            VALUES (1, 'Basis Data', 2, '08:00', '10:00', 4280110808, 4);
          ''');
          rawDb.execute('''
            INSERT INTO tugas (id, judul, deskripsi, matkul_id, deadline, prioritas, selesai, pengingat_menit)
            VALUES
              (1, 'ERD Lama', NULL, 1, 1797724740, 3, 0, 1440),
              (2, 'Tugas Selesai Lama', 'Sudah dikumpul', NULL, 1797638340, 1, 1, NULL);
          ''');
          rawDb.execute('''
            INSERT INTO transaksi (id, jenis, jumlah, kategori, catatan, tanggal)
            VALUES (1, 'keluar', 25000, 'Makan', 'Bakso', 1796800000);
          ''');
          rawDb.execute('''
            INSERT INTO budget (id, bulan, jumlah) VALUES (1, '2026-12', 2000000);
          ''');
          rawDb.execute('''
            INSERT INTO app_settings (key, value) VALUES ('semester_aktif', '4');
          ''');
          rawDb.execute('PRAGMA user_version = 3;');
        },
      );

      final db = AppDatabase(executor);
      addTearDown(db.close);

      // Trigger opening + onUpgrade v3 -> v4
      final versionRow =
          await db.customSelect('PRAGMA user_version;').getSingle();
      expect(versionRow.read<int>('user_version'), 4);

      final tugasRepo = TugasRepository(db);
      final sem4Tugas = await tugasRepo.getTugasBySemester(4);
      expect(sem4Tugas, hasLength(1));
      expect(sem4Tugas.first.judul, 'ERD Lama');
      expect(sem4Tugas.first.deskripsi, '');
      expect(sem4Tugas.first.prioritas, PrioritasTugas.tinggi);
      expect(sem4Tugas.first.status, StatusTugas.belumMulai);
      expect(sem4Tugas.first.jenis, JenisTugas.tugas);
      expect(sem4Tugas.first.matkulId, 1);
      expect(sem4Tugas.first.namaMatkul, 'Basis Data');

      final sem1Tugas = await tugasRepo.getTugasBySemester(1);
      expect(sem1Tugas, hasLength(1));
      expect(sem1Tugas.first.judul, 'Tugas Selesai Lama');
      expect(sem1Tugas.first.deskripsi, 'Sudah dikumpul');
      expect(sem1Tugas.first.prioritas, PrioritasTugas.rendah);
      expect(sem1Tugas.first.status, StatusTugas.selesai);

      // Tabel sub_tugas siap dipakai pada tugas hasil migrasi
      await tugasRepo.insertSubTugas(tugasId: 1, judul: 'Cek relasi tabel');
      final upgradedTugas1 = await tugasRepo.getTugasById(1);
      expect(upgradedTugas1!.subTugas, hasLength(1));

      // Data Keuangan & app_settings tetap utuh 100%
      final transaksiList = await db.watchAllTransaksi().first;
      expect(transaksiList, hasLength(1));
      expect(transaksiList.first.jumlah, 25000);
      final budgetRow = await db.watchBudgetByBulan('2026-12').first;
      expect(budgetRow!.jumlah, 2000000);
      expect(await db.getSetting('semester_aktif'), '4');
    });
  });

  group('TugasActionNotifier & Isolasi Notifikasi (Namespace 200000+ vs 100000+)',
      () {
    late AppDatabase db;
    late _IsolatedFakeNotificationService fakeNotif;
    late ProviderContainer container;
    final fixedNow = DateTime(2026, 12, 9, 10, 0);

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      fakeNotif = _IsolatedFakeNotificationService();
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          notificationServiceProvider.overrideWithValue(fakeNotif),
          nowClockProvider.overrideWithValue(() => fixedNow),
          currentTimeProvider.overrideWithValue(fixedNow),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test(
        'CRUD tugas hanya menjadwalkan/membatalkan namespace 200000+ dan tidak menyentuh jadwal 100000+',
        () async {
      final tugasNotifier = container.read(tugasActionProvider.notifier);

      // Tambah tugas aktif di semester aktif (1) dengan pengingat H-1 di masa depan
      final res = await tugasNotifier.tambahTugas(
        judul: 'Makalah Jaringan',
        deadline: DateTime(2026, 12, 12, 23, 59),
        pengingatMenit: 1440,
      );
      expect(res.warningMessage, isNull);
      expect(fakeNotif.scheduledTugasCalls, hasLength(1));
      expect(
        fakeNotif.scheduledTugasCalls.last.notificationId,
        NotificationService.tugasIdOffset + res.id,
      );
      expect(
        fakeNotif.scheduledTugasCalls.last.scheduledDate,
        DateTime(2026, 12, 11, 23, 59),
      );
      // Namespace Jadwal (100000+) tidak tersentuh
      expect(fakeNotif.scheduledJadwalNotifIds, isEmpty);
      expect(fakeNotif.cancelledJadwalNotifIds, isEmpty);

      // Ubah status ke selesai -> membatalkan 200000 + id secara spesifik
      await tugasNotifier.ubahStatusTugas(
        id: res.id,
        status: StatusTugas.selesai,
      );
      expect(
        fakeNotif.cancelledTugasNotifIds,
        contains(NotificationService.tugasIdOffset + res.id),
      );
      expect(fakeNotif.cancelledJadwalNotifIds, isEmpty);

      // Tambah tugas dengan pemicu sudah lewat -> TIDAK dijadwalkan
      await tugasNotifier.tambahTugas(
        judul: 'Tugas Mepet',
        deadline: DateTime(2026, 12, 9, 10, 30),
        pengingatMenit: 60,
      );
      expect(fakeNotif.scheduledTugasCalls, hasLength(1));

      // Hapus tugas -> membatalkan ID spesifik
      await tugasNotifier.hapusTugas(res.id);
      expect(
        fakeNotif.cancelledTugasNotifIds
            .where((id) => id == NotificationService.tugasIdOffset + res.id)
            .length,
        2,
      );
    });

    test(
        'pindah semester memfilter tugas reaktif dan menyinkronkan notifikasi Jadwal (100000+) & Tugas (200000+) secara terisolasi',
        () async {
      final jadwalNotifier = container.read(jadwalActionProvider.notifier);
      final tugasNotifier = container.read(tugasActionProvider.notifier);

      final sub = container.listen(activeSemesterTugasProvider, (_, _) {});
      addTearDown(sub.close);

      // Semester 1 (aktif): 1 matkul + 1 tugas aktif (H-1)
      await jadwalNotifier.tambahMatkul(
        nama: 'Algoritma Sem 1',
        hari: 4,
        jamMulai: '08:00',
        jamSelesai: '10:00',
        warna: 0xFF1D4ED8,
        pengingatMenit: 30,
        semester: 1,
      );
      final tugasSem1 = await tugasNotifier.tambahTugas(
        judul: 'Tugas Sem 1',
        semester: 1,
        deadline: DateTime(2026, 12, 12, 23, 59),
        pengingatMenit: 1440,
      );

      // Semester 5 (non-aktif): 1 matkul + 1 tugas aktif (H-1) + 1 tugas selesai
      await jadwalNotifier.tambahMatkul(
        nama: 'Skripsi Sem 5',
        hari: 5,
        jamMulai: '10:00',
        jamSelesai: '12:00',
        warna: 0xFF0F766E,
        pengingatMenit: 15,
        semester: 5,
      );
      final tugasSem5Aktif = await tugasNotifier.tambahTugas(
        judul: 'Tugas Sem 5 Aktif',
        semester: 5,
        deadline: DateTime(2026, 12, 15, 23, 59),
        pengingatMenit: 1440,
      );
      await tugasNotifier.tambahTugas(
        judul: 'Tugas Sem 5 Selesai',
        semester: 5,
        status: StatusTugas.selesai,
        deadline: DateTime(2026, 12, 15, 23, 59),
        pengingatMenit: 1440,
      );

      // Awalnya hanya tugas Sem 1 yang dijadwalkan
      expect(fakeNotif.scheduledTugasCalls, hasLength(1));
      expect(fakeNotif.scheduledTugasCalls.first.tugasId, tugasSem1.id);

      // Pindah ke Semester 5 -> cancel Jadwal Sem 1 & Tugas Sem 1, jadwalkan Jadwal Sem 5 & Tugas Sem 5 Aktif
      await jadwalNotifier.gantiSemesterAktif(5);

      expect(
        fakeNotif.cancelledTugasNotifIds,
        contains(NotificationService.tugasIdOffset + tugasSem1.id),
      );
      expect(
        fakeNotif.scheduledTugasCalls.map((c) => c.notificationId),
        contains(NotificationService.tugasIdOffset + tugasSem5Aktif.id),
      );
      // Tugas selesai di Sem 5 TIDAK dijadwalkan
      expect(fakeNotif.scheduledTugasCalls, hasLength(2));
      // Jadwal juga tersinkron pada namespace 100000+
      expect(fakeNotif.cancelledJadwalNotifIds, isNotEmpty);
      expect(
        fakeNotif.scheduledJadwalNotifIds
            .every((id) => id >= NotificationService.jadwalIdOffset && id < NotificationService.tugasIdOffset),
        isTrue,
      );

      // Pastikan stream activeSemesterTugasProvider kini hanya memuat tugas Semester 5
      await Future<void>.delayed(const Duration(milliseconds: 30));
      final sem5List =
          container.read(activeSemesterTugasProvider).asData?.value ?? [];
      expect(sem5List.map((t) => t.judul).toSet(), {
        'Tugas Sem 5 Aktif',
        'Tugas Sem 5 Selesai',
      });
    });

    test(
        'isolasi try-catch independen: kegagalan notifikasi Jadwal tidak memblokir sinkronisasi notifikasi Tugas saat pindah semester',
        () async {
      final jadwalNotifier = container.read(jadwalActionProvider.notifier);
      final tugasNotifier = container.read(tugasActionProvider.notifier);

      final tugasSem2 = await tugasNotifier.tambahTugas(
        judul: 'Tugas Sem 2',
        semester: 2,
        deadline: DateTime(2026, 12, 15, 23, 59),
        pengingatMenit: 1440,
      );

      fakeNotif.failJadwalSchedule = true;
      await jadwalNotifier.gantiSemesterAktif(2);

      expect(
        fakeNotif.scheduledTugasCalls.map((c) => c.tugasId),
        contains(tugasSem2.id),
      );
    });
  });
}
