import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/database/database_provider.dart';
import 'package:kuliahku/features/keuangan/data/keuangan_repository.dart';
import 'package:kuliahku/features/keuangan/domain/keuangan_logic.dart';

/// Fungsi jam lokal yang dapat di-override pada pengujian agar deterministik.
typedef KeuanganClock = DateTime Function();

final keuanganClockProvider = Provider<KeuanganClock>((ref) => DateTime.now);

/// Provider tunggal untuk [KeuanganRepository].
final keuanganRepositoryProvider = Provider<KeuanganRepository>((ref) {
  return KeuanganRepository(ref.watch(appDatabaseProvider));
});

// --- Bulan terpilih (navigasi per bulan, K-02) ---

/// Menyimpan bulan yang sedang dilihat (selalu tanggal 1, jam 00:00).
class SelectedBulanNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    return KeuanganLogic.awalBulan(ref.read(keuanganClockProvider)());
  }

  void setBulan(DateTime bulan) {
    final normalized = KeuanganLogic.awalBulan(bulan);
    if (state == normalized) return;
    state = normalized;
  }

  void bulanSebelumnya() => state = KeuanganLogic.bulanSebelumnya(state);

  void bulanBerikutnya() => state = KeuanganLogic.bulanBerikutnya(state);

  void resetKeBulanIni() {
    setBulan(ref.read(keuanganClockProvider)());
  }
}

final selectedBulanProvider =
    NotifierProvider<SelectedBulanNotifier, DateTime>(
  SelectedBulanNotifier.new,
);

// --- Data bulan terpilih ---

/// Seluruh transaksi pada bulan terpilih, terbaru di atas.
final transaksiBulanProvider = StreamProvider<List<TransaksiData>>((ref) {
  final bulan = ref.watch(selectedBulanProvider);
  return ref.watch(keuanganRepositoryProvider).watchTransaksiByBulan(bulan);
});

/// Daftar transaksi dikelompokkan per tanggal (K-02).
final transaksiPerTanggalProvider =
    Provider<AsyncValue<List<TransaksiHarian>>>((ref) {
  return ref
      .watch(transaksiBulanProvider)
      .whenData(KeuanganLogic.kelompokkanPerTanggal);
});

/// Total pemasukan, pengeluaran, dan saldo bulan terpilih (K-03).
final ringkasanBulananProvider = Provider<AsyncValue<RingkasanBulanan>>((ref) {
  return ref
      .watch(transaksiBulanProvider)
      .whenData(KeuanganLogic.hitungRingkasan);
});

/// Pengeluaran per kategori bulan terpilih untuk grafik (K-04).
final pengeluaranPerKategoriProvider =
    Provider<AsyncValue<List<KategoriTotal>>>((ref) {
  return ref
      .watch(transaksiBulanProvider)
      .whenData(KeuanganLogic.pengeluaranPerKategori);
});

/// Jumlah budget bulan terpilih; `null` jika belum diatur.
final budgetBulanProvider = StreamProvider<int?>((ref) {
  final bulan = ref.watch(selectedBulanProvider);
  return ref.watch(keuanganRepositoryProvider).watchBudgetJumlah(bulan);
});

/// Budget + pemakaian + status 80%/100% bulan terpilih (K-05).
final budgetInfoProvider = Provider<AsyncValue<BudgetInfo>>((ref) {
  final ringkasan = ref.watch(ringkasanBulananProvider);
  final budget = ref.watch(budgetBulanProvider);

  if (ringkasan.hasError) {
    return AsyncError<BudgetInfo>(
      ringkasan.error!,
      ringkasan.stackTrace ?? StackTrace.empty,
    );
  }
  if (budget.hasError) {
    return AsyncError<BudgetInfo>(
      budget.error!,
      budget.stackTrace ?? StackTrace.empty,
    );
  }
  if (!ringkasan.hasValue || !budget.hasValue) {
    return const AsyncLoading<BudgetInfo>();
  }

  return AsyncData(
    BudgetInfo.hitung(
      budget: budget.value,
      pengeluaran: ringkasan.value!.pengeluaran,
    ),
  );
});

// --- Untuk kartu Keuangan di Beranda (B-04) ---
// Selalu memakai hari/bulan SEKARANG, tidak terpengaruh bulan terpilih.

/// Total pengeluaran hari ini.
final pengeluaranHariIniProvider = StreamProvider<int>((ref) {
  final sekarang = ref.watch(keuanganClockProvider)();
  final mulai = KeuanganLogic.awalHari(sekarang);
  final akhir = DateTime(mulai.year, mulai.month, mulai.day + 1);
  return ref
      .watch(keuanganRepositoryProvider)
      .watchTransaksiByRentang(mulai, akhir)
      .map(KeuanganLogic.totalPengeluaran);
});

/// Total pengeluaran bulan ini.
final pengeluaranBulanIniProvider = StreamProvider<int>((ref) {
  final sekarang = ref.watch(keuanganClockProvider)();
  return ref
      .watch(keuanganRepositoryProvider)
      .watchTransaksiByBulan(sekarang)
      .map(KeuanganLogic.totalPengeluaran);
});

/// Budget bulan ini; `null` jika belum diatur.
final budgetBulanIniProvider = StreamProvider<int?>((ref) {
  final sekarang = ref.watch(keuanganClockProvider)();
  return ref.watch(keuanganRepositoryProvider).watchBudgetJumlah(sekarang);
});

/// Data siap pakai untuk kartu "Ringkasan Keuangan" di Beranda.
class RingkasanBeranda {
  const RingkasanBeranda({
    required this.pengeluaranHariIni,
    required this.pengeluaranBulanIni,
    required this.budgetBulanIni,
  });

  final int pengeluaranHariIni;
  final int pengeluaranBulanIni;

  /// `null` jika budget belum diatur.
  final int? budgetBulanIni;

  /// `null` jika budget belum diatur; negatif jika sudah melebihi budget.
  int? get sisaBudget =>
      KeuanganLogic.sisaBudget(budgetBulanIni, pengeluaranBulanIni);
}

final ringkasanBerandaProvider = Provider<AsyncValue<RingkasanBeranda>>((ref) {
  final hariIni = ref.watch(pengeluaranHariIniProvider);
  final bulanIni = ref.watch(pengeluaranBulanIniProvider);
  final budget = ref.watch(budgetBulanIniProvider);

  for (final v in <AsyncValue<Object?>>[hariIni, bulanIni, budget]) {
    if (v.hasError) {
      return AsyncError<RingkasanBeranda>(
        v.error!,
        v.stackTrace ?? StackTrace.empty,
      );
    }
  }
  if (!hariIni.hasValue || !bulanIni.hasValue || !budget.hasValue) {
    return const AsyncLoading<RingkasanBeranda>();
  }

  return AsyncData(
    RingkasanBeranda(
      pengeluaranHariIni: hariIni.value!,
      pengeluaranBulanIni: bulanIni.value!,
      budgetBulanIni: budget.value,
    ),
  );
});
