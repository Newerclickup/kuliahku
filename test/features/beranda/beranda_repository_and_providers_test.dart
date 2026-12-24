import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuliahku/core/constants/app_constants.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/database/database_provider.dart';
import 'package:kuliahku/core/notifications/notification_provider.dart';
import 'package:kuliahku/core/notifications/notification_service.dart';
import 'package:kuliahku/features/beranda/application/beranda_providers.dart';
import 'package:kuliahku/features/beranda/data/beranda_repository.dart';
import 'package:kuliahku/features/beranda/domain/beranda_logic.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_providers.dart';
import 'package:kuliahku/features/jadwal/data/matkul_repository.dart';
import 'package:kuliahku/features/keuangan/data/keuangan_repository.dart';
import 'package:kuliahku/features/profil/data/profil_repository.dart';
import 'package:kuliahku/features/profil/domain/profil_logic.dart';
import 'package:kuliahku/features/tugas/application/tugas_providers.dart';
import 'package:kuliahku/features/tugas/data/tugas_repository.dart';
import 'package:kuliahku/features/tugas/domain/tugas_models.dart';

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

Future<void> _pumpMicrotasks() async {
  await Future<void>.delayed(const Duration(milliseconds: 40));
}

void main() {
  late AppDatabase db;
  // Kamis, 24 Desember 2026 pukul 09:00 (weekday = 4)
  final fixedNow = DateTime(2026, 12, 24, 9, 0);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  ProviderContainer createContainer() {
    return ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        nowClockProvider.overrideWithValue(() => fixedNow),
        currentTimeProvider.overrideWithValue(fixedNow),
        notificationServiceProvider.overrideWithValue(
          _NoopNotificationService(),
        ),
      ],
    );
  }

  test('hideSaldoBerandaProvider default false dan persisten di app_settings',
      () async {
    final container1 = createContainer();
    addTearDown(container1.dispose);

    container1.listen(hideSaldoBerandaProvider, (_, _) {});
    await _pumpMicrotasks();

    expect(container1.read(hideSaldoBerandaProvider), isFalse);

    await container1.read(hideSaldoBerandaProvider.notifier).toggle();
    await _pumpMicrotasks();

    expect(container1.read(hideSaldoBerandaProvider), isTrue);
    expect(
      await db.getSetting(BerandaRepository.keyHideSaldo),
      'true',
    );

    // Simulasikan restart aplikasi dengan ProviderContainer baru pada DB sama
    final container2 = createContainer();
    addTearDown(container2.dispose);
    container2.listen(hideSaldoBerandaProvider, (_, _) {});
    await _pumpMicrotasks();

    expect(container2.read(hideSaldoBerandaProvider), isTrue);

    await container2.read(hideSaldoBerandaProvider.notifier).toggle();
    await _pumpMicrotasks();
    expect(container2.read(hideSaldoBerandaProvider), isFalse);
    expect(
      await db.getSetting(BerandaRepository.keyHideSaldo),
      'false',
    );
  });

  test(
      'berandaDashboardProvider reaktif terhadap perubahan semester, tugas selesai/ditambah, dan transaksi bulan berjalan',
      () async {
    final profilRepo = ProfilRepository(db);
    final matkulRepo = MatkulRepository(db);
    final tugasRepo = TugasRepository(db);
    final keuanganRepo = KeuanganRepository(db);

    await profilRepo.saveProfil(
      const ProfilMahasiswa(nama: 'Kahlil', avatarColorValue: 0xFF0F766E),
    );

    // Semester 1: 1 kelas LIVE hari Kamis (08:00-10:00) dengan absen waspada, 1 kelas besok Jumat
    final matkulSem1Id = await matkulRepo.insertMatkul(
      nama: 'Pemrograman Mobile',
      hari: 4,
      jamMulai: '08:00',
      jamSelesai: '10:00',
      warna: 0xFF1D4ED8,
      semester: 1,
      sks: 3,
      totalPertemuan: 16,
      minKehadiranPersen: 75,
    );
    await matkulRepo.updateAbsensi(
      id: matkulSem1Id,
      hadir: 8,
      izin: 1,
      sakit: 1,
      alpa: 1, // sisa 1 -> waspada
    );
    await matkulRepo.insertMatkul(
      nama: 'Basis Data',
      hari: 5,
      jamMulai: '08:00',
      jamSelesai: '09:30',
      warna: 0xFF0F766E,
      semester: 1,
      sks: 4,
    );

    // Semester 2: 1 kelas berikutnya hari Kamis (13:00-15:00), semua absen aman
    await matkulRepo.insertMatkul(
      nama: 'Kecerdasan Buatan',
      hari: 4,
      jamMulai: '13:00',
      jamSelesai: '15:00',
      warna: 0xFF7C3AED,
      semester: 2,
      sks: 3,
    );

    // Tugas Semester 1
    final tugasSem1Id = await tugasRepo.insertTugas(
      semester: 1,
      matkulId: matkulSem1Id,
      judul: 'Buat Dashboard Beranda',
      prioritas: PrioritasTugas.tinggi,
      status: StatusTugas.dikerjakan,
      deadline: DateTime(2026, 12, 24, 23, 59),
      now: fixedNow,
    );

    // Transaksi bulan berjalan (Desember 2026) & bulan lalu (November 2026)
    await keuanganRepo.tambahTransaksi(
      jenis: AppConstants.jenisMasuk,
      jumlah: 2000000,
      kategori: 'Uang Saku',
      tanggal: DateTime(2026, 12, 5),
    );
    await keuanganRepo.tambahTransaksi(
      jenis: AppConstants.jenisKeluar,
      jumlah: 750000,
      kategori: 'Kos',
      tanggal: DateTime(2026, 12, 10),
    );
    // Transaksi bulan lalu tidak boleh masuk ke ringkasan Desember
    await keuanganRepo.tambahTransaksi(
      jenis: AppConstants.jenisKeluar,
      jumlah: 500000,
      kategori: 'Makan',
      tanggal: DateTime(2026, 11, 20),
    );

    final container = createContainer();
    addTearDown(container.dispose);
    container.listen(berandaDashboardProvider, (_, _) {});
    await _pumpMicrotasks();

    // Cek agregasi awal di Semester 1
    var data = container.read(berandaDashboardProvider);
    expect(data.profil.nama, 'Kahlil');
    expect(data.activeSemester, 1);
    expect(data.ringkasanSemester.totalSks, 7);
    expect(data.jadwalHariIni.length, 1);
    expect(data.fokusJadwal.kondisi, KondisiFokusJadwal.sedangBerlangsung);
    expect(data.fokusJadwal.matkul?.nama, 'Pemrograman Mobile');
    expect(data.fokusJadwal.sisaMenit, 60);
    expect(data.peringatanAbsen.adaPeringatan, isTrue);
    expect(data.peringatanAbsen.jumlahWaspada, 1);
    expect(data.ringkasanTugas.aktif, 1);
    expect(data.tugasMendesak.map((t) => t.judul).toList(), [
      'Buat Dashboard Beranda',
    ]);
    expect(data.ringkasanKeuangan.pemasukan, 2000000);
    expect(data.ringkasanKeuangan.pengeluaran, 750000);
    expect(data.ringkasanKeuangan.saldo, 1250000);

    // 1. Tandai tugas selesai & tambah tugas baru -> reaktif langsung
    await container.read(tugasActionProvider.notifier).ubahStatusTugas(
          id: tugasSem1Id,
          status: StatusTugas.selesai,
        );
    await container.read(tugasActionProvider.notifier).tambahTugas(
          judul: 'Presentasi UAS',
          deadline: DateTime(2026, 12, 26, 10, 0),
          prioritas: PrioritasTugas.tinggi,
          pengingatMenit: null,
        );
    await _pumpMicrotasks();

    data = container.read(berandaDashboardProvider);
    expect(data.ringkasanTugas.selesai, 1);
    expect(data.ringkasanTugas.aktif, 1);
    expect(data.tugasMendesak.map((t) => t.judul).toList(), [
      'Presentasi UAS',
    ]);

    // 2. Ubah semester aktif ke Semester 2 -> data akademik ikut berubah reaktif, keuangan tetap
    await container.read(jadwalActionProvider.notifier).gantiSemesterAktif(2);
    await _pumpMicrotasks();

    data = container.read(berandaDashboardProvider);
    expect(data.activeSemester, 2);
    expect(data.ringkasanSemester.totalSks, 3);
    expect(data.fokusJadwal.kondisi, KondisiFokusJadwal.kelasBerikutnya);
    expect(data.fokusJadwal.matkul?.nama, 'Kecerdasan Buatan');
    expect(data.fokusJadwal.menitMenujuMulai, 240);
    expect(data.peringatanAbsen.adaPeringatan, isFalse);
    expect(data.tugasMendesak, isEmpty);
    expect(data.ringkasanKeuangan.saldo, 1250000);
  });
}
