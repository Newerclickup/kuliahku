import 'package:flutter_test/flutter_test.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/keuangan/application/keuangan_exceptions.dart';
import 'package:kuliahku/features/keuangan/domain/keuangan_logic.dart';

TransaksiData _t({
  int id = 1,
  String jenis = 'keluar',
  int jumlah = 10000,
  String kategori = 'Makan',
  DateTime? tanggal,
}) {
  return TransaksiData(
    id: id,
    jenis: jenis,
    jumlah: jumlah,
    kategori: kategori,
    catatan: null,
    tanggal: tanggal ?? DateTime(2026, 12, 10, 12),
  );
}

void main() {
  group('KeuanganLogic — ringkasan & agregasi', () {
    test('hitungRingkasan menjumlahkan pemasukan, pengeluaran, dan saldo', () {
      final hasil = KeuanganLogic.hitungRingkasan([
        _t(id: 1, jenis: 'masuk', jumlah: 1000000, kategori: 'Uang Saku'),
        _t(id: 2, jumlah: 15000),
        _t(id: 3, jumlah: 25000, kategori: 'Transport'),
      ]);
      expect(hasil.pemasukan, 1000000);
      expect(hasil.pengeluaran, 40000);
      expect(hasil.saldo, 960000);
    });

    test('hitungRingkasan list kosong bernilai nol', () {
      final hasil = KeuanganLogic.hitungRingkasan(const []);
      expect(hasil.pemasukan, 0);
      expect(hasil.pengeluaran, 0);
      expect(hasil.saldo, 0);
    });

    test('pengeluaranPerKategori mengabaikan pemasukan, urut terbesar, persen benar',
        () {
      final hasil = KeuanganLogic.pengeluaranPerKategori([
        _t(id: 1, jumlah: 15000, kategori: 'Makan'),
        _t(id: 2, jumlah: 25000, kategori: 'Makan'),
        _t(id: 3, jumlah: 10000, kategori: 'Transport'),
        _t(id: 4, jenis: 'masuk', jumlah: 999999, kategori: 'Uang Saku'),
      ]);
      expect(hasil.length, 2);
      expect(hasil[0].kategori, 'Makan');
      expect(hasil[0].total, 40000);
      expect(hasil[0].persen, closeTo(80, 0.0001));
      expect(hasil[1].kategori, 'Transport');
      expect(hasil[1].persen, closeTo(20, 0.0001));
    });

    test('pengeluaranPerKategori kosong jika tidak ada pengeluaran', () {
      final hasil = KeuanganLogic.pengeluaranPerKategori([
        _t(jenis: 'masuk', kategori: 'Uang Saku'),
      ]);
      expect(hasil, isEmpty);
    });

    test('kelompokkanPerTanggal: tanggal terbaru di atas, waktu terbaru dulu',
        () {
      final hasil = KeuanganLogic.kelompokkanPerTanggal([
        _t(id: 1, tanggal: DateTime(2026, 12, 9, 20)),
        _t(id: 2, tanggal: DateTime(2026, 12, 10, 8)),
        _t(id: 3, tanggal: DateTime(2026, 12, 10, 19)),
      ]);
      expect(hasil.length, 2);
      expect(hasil[0].tanggal, DateTime(2026, 12, 10));
      expect(hasil[0].transaksi.map((e) => e.id).toList(), [3, 2]);
      expect(hasil[1].tanggal, DateTime(2026, 12, 9));
      expect(hasil[1].transaksi.single.id, 1);
    });

    test('TransaksiHarian menghitung total masuk dan keluar per hari', () {
      final hasil = KeuanganLogic.kelompokkanPerTanggal([
        _t(id: 1, jenis: 'masuk', jumlah: 50000, kategori: 'Uang Saku'),
        _t(id: 2, jumlah: 12000),
        _t(id: 3, jumlah: 8000),
      ]);
      expect(hasil.single.totalMasuk, 50000);
      expect(hasil.single.totalKeluar, 20000);
    });

    test('kelompokkanPerTanggal list kosong menghasilkan list kosong', () {
      expect(KeuanganLogic.kelompokkanPerTanggal(const []), isEmpty);
    });
  });

  group('KeuanganLogic — navigasi bulan', () {
    test('bulanSebelumnya dan bulanBerikutnya melewati batas tahun', () {
      expect(
        KeuanganLogic.bulanSebelumnya(DateTime(2026, 1, 15)),
        DateTime(2025, 12),
      );
      expect(
        KeuanganLogic.bulanBerikutnya(DateTime(2026, 12, 5)),
        DateTime(2027, 1),
      );
    });

    test('awalBulanBerikutnya dari Desember adalah 1 Januari tahun depan', () {
      expect(
        KeuanganLogic.awalBulanBerikutnya(DateTime(2026, 12, 31, 23, 59)),
        DateTime(2027, 1, 1),
      );
    });
  });

  group('KeuanganLogic — budget', () {
    test('statusBudget: ambang 80% dan 100%', () {
      expect(KeuanganLogic.statusBudget(null, 5000), BudgetStatus.tanpaBudget);
      expect(KeuanganLogic.statusBudget(0, 5000), BudgetStatus.tanpaBudget);
      expect(KeuanganLogic.statusBudget(100000, 79999), BudgetStatus.aman);
      expect(
        KeuanganLogic.statusBudget(100000, 80000),
        BudgetStatus.hampirHabis,
      );
      expect(
        KeuanganLogic.statusBudget(100000, 99999),
        BudgetStatus.hampirHabis,
      );
      expect(KeuanganLogic.statusBudget(100000, 100000), BudgetStatus.habis);
      expect(KeuanganLogic.statusBudget(100000, 150000), BudgetStatus.habis);
    });

    test('sisaBudget bisa negatif dan null tanpa budget', () {
      expect(KeuanganLogic.sisaBudget(100000, 30000), 70000);
      expect(KeuanganLogic.sisaBudget(100000, 120000), -20000);
      expect(KeuanganLogic.sisaBudget(null, 1000), isNull);
      expect(KeuanganLogic.sisaBudget(0, 1000), isNull);
    });

    test('BudgetInfo.hitung menggabungkan sisa, persen, dan status', () {
      final info = BudgetInfo.hitung(budget: 200000, pengeluaran: 170000);
      expect(info.sisa, 30000);
      expect(info.persen, closeTo(85, 0.0001));
      expect(info.status, BudgetStatus.hampirHabis);

      final tanpa = BudgetInfo.hitung(budget: null, pengeluaran: 170000);
      expect(tanpa.sisa, isNull);
      expect(tanpa.persen, 0);
      expect(tanpa.status, BudgetStatus.tanpaBudget);
    });
  });

  group('KeuanganLogic — validasi', () {
    test('input valid tidak melempar exception', () {
      expect(
        () => KeuanganLogic.validasiTransaksi(
          jenis: 'keluar',
          jumlah: 15000,
          kategori: 'Makan',
        ),
        returnsNormally,
      );
      expect(
        () => KeuanganLogic.validasiTransaksi(
          jenis: 'masuk',
          jumlah: 1000000,
          kategori: 'Uang Saku',
        ),
        returnsNormally,
      );
    });

    test('jumlah nol/negatif, jenis salah, dan kategori tak sesuai ditolak', () {
      expect(
        () => KeuanganLogic.validasiTransaksi(
          jenis: 'keluar',
          jumlah: 0,
          kategori: 'Makan',
        ),
        throwsA(isA<KeuanganValidationException>()),
      );
      expect(
        () => KeuanganLogic.validasiTransaksi(
          jenis: 'transfer',
          jumlah: 1000,
          kategori: 'Makan',
        ),
        throwsA(isA<KeuanganValidationException>()),
      );
      expect(
        () => KeuanganLogic.validasiTransaksi(
          jenis: 'masuk',
          jumlah: 1000,
          kategori: 'Transport',
        ),
        throwsA(isA<KeuanganValidationException>()),
      );
    });

    test('validasiBudget menolak nilai negatif', () {
      expect(() => KeuanganLogic.validasiBudget(0), returnsNormally);
      expect(
        () => KeuanganLogic.validasiBudget(-1),
        throwsA(isA<KeuanganValidationException>()),
      );
    });
  });
}
