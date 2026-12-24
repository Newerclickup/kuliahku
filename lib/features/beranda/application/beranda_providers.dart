import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/database/database_provider.dart';
import 'package:kuliahku/features/beranda/data/beranda_repository.dart';
import 'package:kuliahku/features/beranda/domain/beranda_logic.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_logic.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_providers.dart';
import 'package:kuliahku/features/jadwal/domain/jadwal_semester_logic.dart';
import 'package:kuliahku/features/keuangan/application/keuangan_providers.dart';
import 'package:kuliahku/features/keuangan/domain/keuangan_logic.dart';
import 'package:kuliahku/features/profil/application/profil_providers.dart';
import 'package:kuliahku/features/profil/domain/profil_logic.dart';
import 'package:kuliahku/features/tugas/application/tugas_providers.dart';
import 'package:kuliahku/features/tugas/domain/tugas_models.dart';

/// Target pintasan 5 tab utama pada `StatefulShellRoute` aplikasi KuliahKu.
enum BerandaTabTarget {
  beranda(0, '/beranda'),
  tugas(1, '/tugas'),
  jadwal(2, '/jadwal'),
  keuangan(3, '/keuangan'),
  profil(4, '/profil');

  const BerandaTabTarget(this.branchIndex, this.routePath);

  final int branchIndex;
  final String routePath;
}

/// Provider tunggal untuk [BerandaRepository].
final berandaRepositoryProvider = Provider<BerandaRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return BerandaRepository(db);
});

/// Stream reaktif status sembunyikan saldo Beranda dari `app_settings`.
final hideSaldoBerandaStreamProvider = StreamProvider<bool>((ref) {
  return ref.watch(berandaRepositoryProvider).watchHideSaldo();
});

/// Notifier toggle sembunyikan/tampilkan nominal keuangan di Beranda.
/// Nilai default `false` dan disimpan persisten di `app_settings` (`beranda_hide_saldo`).
class HideSaldoBerandaNotifier extends Notifier<bool> {
  @override
  bool build() {
    return ref.watch(hideSaldoBerandaStreamProvider).asData?.value ?? false;
  }

  Future<void> toggle() async {
    await setHideSaldo(!state);
  }

  Future<void> setHideSaldo(bool hide) async {
    state = hide;
    await ref.read(berandaRepositoryProvider).saveHideSaldo(hide);
  }
}

final hideSaldoBerandaProvider =
    NotifierProvider<HideSaldoBerandaNotifier, bool>(
  HideSaldoBerandaNotifier.new,
);

/// Ringkasan keuangan (pemasukan, pengeluaran, saldo) untuk bulan berjalan
/// secara *read-only* dari modul Keuangan tanpa membuat `Timer` baru.
final ringkasanKeuanganBerandaProvider =
    StreamProvider<RingkasanBulanan>((ref) {
  final bulanBerjalan = ref.watch(
    currentTimeProvider.select((dt) => DateTime(dt.year, dt.month)),
  );
  return ref
      .watch(keuanganRepositoryProvider)
      .watchTransaksiByBulan(bulanBerjalan)
      .map(KeuanganLogic.hitungRingkasan);
});

/// Snapshot agregasi seluruh data Smart Dashboard Beranda.
class BerandaDashboardData {
  const BerandaDashboardData({
    required this.profil,
    required this.activeSemester,
    required this.now,
    required this.ringkasanSemester,
    required this.jadwalHariIni,
    required this.jadwalBesok,
    required this.fokusJadwal,
    required this.peringatanAbsen,
    required this.ringkasanTugas,
    required this.tugasMendesak,
    required this.ringkasanKeuangan,
    required this.hideSaldo,
  });

  final ProfilMahasiswa profil;
  final int activeSemester;
  final DateTime now;
  final RingkasanSemester ringkasanSemester;
  final List<MatkulData> jadwalHariIni;
  final List<MatkulData> jadwalBesok;
  final FokusJadwalBeranda fokusJadwal;
  final RingkasanPeringatanAbsen peringatanAbsen;
  final RingkasanTugas ringkasanTugas;
  final List<Tugas> tugasMendesak;
  final RingkasanBulanan ringkasanKeuangan;
  final bool hideSaldo;
}

/// Provider agregasi reaktif yang menggabungkan Profil, Jadwal, Tugas,
/// Keuangan (read-only), dan preferensi sensor saldo secara efisien.
final berandaDashboardProvider = Provider<BerandaDashboardData>((ref) {
  final profil = ref.watch(profilMahasiswaProvider);
  final activeSemester = ref.watch(activeSemesterProvider);
  final now = ref.watch(currentTimeProvider);
  final matkulSemesterAktif =
      ref.watch(activeSemesterMatkulProvider).asData?.value ??
          const <MatkulData>[];
  final ringkasanSemester = ref.watch(ringkasanSemesterAktifProvider);
  final daftarTugas =
      ref.watch(activeSemesterTugasProvider).asData?.value ?? const <Tugas>[];
  final ringkasanTugas = ref.watch(tugasRingkasanProvider);
  final ringkasanKeuangan =
      ref.watch(ringkasanKeuanganBerandaProvider).asData?.value ??
          const RingkasanBulanan(pemasukan: 0, pengeluaran: 0);
  final hideSaldo = ref.watch(hideSaldoBerandaProvider);

  final hariIni = now.weekday;
  final hariBesok = hariBesokDari(hariIni);

  final jadwalHariIni = matkulSemesterAktif
      .where((m) => m.hari == hariIni)
      .toList()
    ..sort((a, b) {
      final cmp =
          parseJamKeMenit(a.jamMulai).compareTo(parseJamKeMenit(b.jamMulai));
      return cmp != 0 ? cmp : a.id.compareTo(b.id);
    });

  final jadwalBesok = matkulSemesterAktif
      .where((m) => m.hari == hariBesok)
      .toList()
    ..sort((a, b) {
      final cmp =
          parseJamKeMenit(a.jamMulai).compareTo(parseJamKeMenit(b.jamMulai));
      return cmp != 0 ? cmp : a.id.compareTo(b.id);
    });

  final fokusJadwal = tentukanFokusJadwalBeranda(
    jadwalHariIni: jadwalHariIni,
    jadwalBesok: jadwalBesok,
    now: now,
  );
  final peringatanAbsen = hitungPeringatanAbsen(matkulSemesterAktif);
  final tugasMendesak = pilihTugasMendesak(
    daftarTugas: daftarTugas,
    now: now,
    limit: 3,
  );

  return BerandaDashboardData(
    profil: profil,
    activeSemester: activeSemester,
    now: now,
    ringkasanSemester: ringkasanSemester,
    jadwalHariIni: List<MatkulData>.unmodifiable(jadwalHariIni),
    jadwalBesok: List<MatkulData>.unmodifiable(jadwalBesok),
    fokusJadwal: fokusJadwal,
    peringatanAbsen: peringatanAbsen,
    ringkasanTugas: ringkasanTugas,
    tugasMendesak: tugasMendesak,
    ringkasanKeuangan: ringkasanKeuangan,
    hideSaldo: hideSaldo,
  );
});
