import 'package:kuliahku/core/constants/app_constants.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/keuangan/application/keuangan_exceptions.dart';

/// Ringkasan pemasukan, pengeluaran, dan saldo untuk satu rentang waktu.
class RingkasanBulanan {
  const RingkasanBulanan({
    required this.pemasukan,
    required this.pengeluaran,
  });

  final int pemasukan;
  final int pengeluaran;

  int get saldo => pemasukan - pengeluaran;
}

/// Total pengeluaran per kategori (untuk grafik).
class KategoriTotal {
  const KategoriTotal({
    required this.kategori,
    required this.total,
    required this.persen,
  });

  final String kategori;
  final int total;

  /// Persentase terhadap total pengeluaran (0..100).
  final double persen;
}

/// Kumpulan transaksi pada satu tanggal (untuk daftar per tanggal).
class TransaksiHarian {
  const TransaksiHarian({
    required this.tanggal,
    required this.transaksi,
  });

  /// Tanggal tanpa jam (00:00).
  final DateTime tanggal;
  final List<TransaksiData> transaksi;

  int get totalMasuk => transaksi
      .where((t) => t.jenis == AppConstants.jenisMasuk)
      .fold(0, (sum, t) => sum + t.jumlah);

  int get totalKeluar => transaksi
      .where((t) => t.jenis == AppConstants.jenisKeluar)
      .fold(0, (sum, t) => sum + t.jumlah);
}

/// Status pemakaian budget bulanan.
enum BudgetStatus {
  /// Budget belum diatur (atau bernilai 0).
  tanpaBudget,

  /// Pemakaian di bawah 80%.
  aman,

  /// Pemakaian sudah mencapai 80% tetapi belum 100%.
  hampirHabis,

  /// Pemakaian sudah mencapai atau melewati 100%.
  habis,
}

/// Informasi budget bulan tertentu beserta pemakaiannya.
class BudgetInfo {
  const BudgetInfo({
    required this.budget,
    required this.pengeluaran,
    required this.sisa,
    required this.persen,
    required this.status,
  });

  /// `null` jika budget belum diatur.
  final int? budget;
  final int pengeluaran;

  /// `budget - pengeluaran` (bisa negatif jika melebihi). `null` jika tanpa budget.
  final int? sisa;

  /// Persentase pemakaian (bisa > 100). `0` jika tanpa budget.
  final double persen;
  final BudgetStatus status;

  factory BudgetInfo.hitung({
    required int? budget,
    required int pengeluaran,
  }) {
    return BudgetInfo(
      budget: budget,
      pengeluaran: pengeluaran,
      sisa: KeuanganLogic.sisaBudget(budget, pengeluaran),
      persen: KeuanganLogic.persenBudget(budget, pengeluaran),
      status: KeuanganLogic.statusBudget(budget, pengeluaran),
    );
  }
}

/// Logika murni modul Keuangan (tanpa akses database / UI).
abstract final class KeuanganLogic {
  // --- Tanggal & bulan ---

  static DateTime awalHari(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime awalBulan(DateTime d) => DateTime(d.year, d.month);

  static DateTime awalBulanBerikutnya(DateTime d) =>
      DateTime(d.year, d.month + 1);

  static DateTime bulanSebelumnya(DateTime d) => DateTime(d.year, d.month - 1);

  static DateTime bulanBerikutnya(DateTime d) => DateTime(d.year, d.month + 1);

  // --- Agregasi transaksi ---

  static RingkasanBulanan hitungRingkasan(List<TransaksiData> list) {
    var masuk = 0;
    var keluar = 0;
    for (final t in list) {
      if (t.jenis == AppConstants.jenisMasuk) {
        masuk += t.jumlah;
      } else if (t.jenis == AppConstants.jenisKeluar) {
        keluar += t.jumlah;
      }
    }
    return RingkasanBulanan(pemasukan: masuk, pengeluaran: keluar);
  }

  static int totalPengeluaran(List<TransaksiData> list) =>
      hitungRingkasan(list).pengeluaran;

  /// Total pengeluaran per kategori, diurutkan dari yang terbesar.
  /// Transaksi pemasukan diabaikan.
  static List<KategoriTotal> pengeluaranPerKategori(List<TransaksiData> list) {
    final perKategori = <String, int>{};
    var total = 0;
    for (final t in list) {
      if (t.jenis != AppConstants.jenisKeluar) continue;
      perKategori[t.kategori] = (perKategori[t.kategori] ?? 0) + t.jumlah;
      total += t.jumlah;
    }
    if (total == 0) return const [];

    final hasil = perKategori.entries
        .map(
          (e) => KategoriTotal(
            kategori: e.key,
            total: e.value,
            persen: e.value * 100 / total,
          ),
        )
        .toList();
    hasil.sort((a, b) {
      final byTotal = b.total.compareTo(a.total);
      return byTotal != 0 ? byTotal : a.kategori.compareTo(b.kategori);
    });
    return hasil;
  }

  /// Mengelompokkan transaksi per tanggal, tanggal terbaru di atas.
  /// Dalam satu tanggal: waktu terbaru di atas, lalu id terbesar.
  static List<TransaksiHarian> kelompokkanPerTanggal(
    List<TransaksiData> list,
  ) {
    final sorted = [...list]..sort((a, b) {
        final byTanggal = b.tanggal.compareTo(a.tanggal);
        return byTanggal != 0 ? byTanggal : b.id.compareTo(a.id);
      });

    final hasil = <TransaksiHarian>[];
    DateTime? tanggalSaatIni;
    var kumpulan = <TransaksiData>[];

    for (final t in sorted) {
      final hari = awalHari(t.tanggal);
      if (tanggalSaatIni == null || hari != tanggalSaatIni) {
        if (tanggalSaatIni != null) {
          hasil.add(
            TransaksiHarian(tanggal: tanggalSaatIni, transaksi: kumpulan),
          );
        }
        tanggalSaatIni = hari;
        kumpulan = <TransaksiData>[];
      }
      kumpulan.add(t);
    }
    if (tanggalSaatIni != null) {
      hasil.add(TransaksiHarian(tanggal: tanggalSaatIni, transaksi: kumpulan));
    }
    return hasil;
  }

  // --- Budget ---

  /// `null` jika budget belum diatur atau bernilai 0.
  static int? sisaBudget(int? budget, int pengeluaran) {
    if (budget == null || budget <= 0) return null;
    return budget - pengeluaran;
  }

  /// Persentase pemakaian budget (bisa > 100). `0` jika tanpa budget.
  static double persenBudget(int? budget, int pengeluaran) {
    if (budget == null || budget <= 0) return 0;
    return pengeluaran * 100 / budget;
  }

  /// Peringatan di 80% (hampirHabis) dan 100% (habis) sesuai PRD K-05.
  /// Memakai aritmetika bilangan bulat agar tidak ada galat pembulatan.
  static BudgetStatus statusBudget(int? budget, int pengeluaran) {
    if (budget == null || budget <= 0) return BudgetStatus.tanpaBudget;
    if (pengeluaran >= budget) return BudgetStatus.habis;
    if (pengeluaran * 100 >= budget * 80) return BudgetStatus.hampirHabis;
    return BudgetStatus.aman;
  }

  // --- Validasi ---

  /// Daftar kategori yang valid untuk [jenis].
  static List<String> kategoriUntuk(String jenis) {
    return jenis == AppConstants.jenisMasuk
        ? AppConstants.kategoriPemasukan
        : AppConstants.kategoriPengeluaran;
  }

  /// Melempar [KeuanganValidationException] jika input transaksi tidak valid.
  static void validasiTransaksi({
    required String jenis,
    required int jumlah,
    required String kategori,
  }) {
    if (jenis != AppConstants.jenisMasuk &&
        jenis != AppConstants.jenisKeluar) {
      throw const KeuanganValidationException(
        'Jenis transaksi harus pemasukan atau pengeluaran.',
      );
    }
    if (jumlah <= 0) {
      throw const KeuanganValidationException(
        'Jumlah harus lebih dari Rp 0.',
      );
    }
    if (!kategoriUntuk(jenis).contains(kategori)) {
      throw const KeuanganValidationException(
        'Kategori tidak sesuai dengan jenis transaksi.',
      );
    }
  }

  /// Melempar [KeuanganValidationException] jika [jumlah] budget negatif.
  static void validasiBudget(int jumlah) {
    if (jumlah < 0) {
      throw const KeuanganValidationException(
        'Budget tidak boleh negatif.',
      );
    }
  }
}
