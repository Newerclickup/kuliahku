import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/database/database_provider.dart';
import 'package:kuliahku/features/keuangan/application/keuangan_providers.dart';
import 'package:kuliahku/features/keuangan/domain/keuangan_logic.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        keuanganClockProvider
            .overrideWithValue(() => DateTime(2026, 12, 11, 10)),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  /// Memasang pendengar (seperti widget dengan `ref.watch`) lalu menunggu
  /// nilai pertama. Pendengar tetap aktif sampai container di-dispose.
  /// [pasang] menerima listener dan harus memanggil `container.listen`.
  Future<T> tunggu<T>(
    void Function(
      void Function(AsyncValue<T>? sebelumnya, AsyncValue<T> sekarang) listener,
    ) pasang,
  ) {
    final completer = Completer<T>();
    pasang((_, next) {
      if (completer.isCompleted) return;
      if (next.hasError) {
        completer.completeError(next.error!, next.stackTrace);
      } else if (next.hasValue) {
        completer.complete(next.value as T);
      }
    });
    return completer.future.timeout(const Duration(seconds: 5));
  }

  group('Keuangan providers', () {
    test('selectedBulan default bulan berjalan dan bisa dinavigasi', () {
      expect(container.read(selectedBulanProvider), DateTime(2026, 12));

      container.read(selectedBulanProvider.notifier).bulanBerikutnya();
      expect(container.read(selectedBulanProvider), DateTime(2027, 1));

      container.read(selectedBulanProvider.notifier).bulanSebelumnya();
      container.read(selectedBulanProvider.notifier).bulanSebelumnya();
      expect(container.read(selectedBulanProvider), DateTime(2026, 11));

      container.read(selectedBulanProvider.notifier).resetKeBulanIni();
      expect(container.read(selectedBulanProvider), DateTime(2026, 12));
    });

    test('ringkasan bulanan dan budgetInfo dihitung dari data bulan terpilih',
        () async {
      final repo = container.read(keuanganRepositoryProvider);
      await repo.tambahTransaksi(
        jenis: 'masuk',
        jumlah: 1000000,
        kategori: 'Uang Saku',
        tanggal: DateTime(2026, 12, 1),
      );
      await repo.tambahTransaksi(
        jenis: 'keluar',
        jumlah: 850000,
        kategori: 'Kos',
        tanggal: DateTime(2026, 12, 2),
      );
      await repo.tambahTransaksi(
        jenis: 'keluar',
        jumlah: 99999,
        kategori: 'Makan',
        tanggal: DateTime(2026, 11, 20),
      );
      await repo.setBudget(DateTime(2026, 12), 1000000);

      final ringkasan = await tunggu<RingkasanBulanan>(
        (l) => container.listen(ringkasanBulananProvider, l, fireImmediately: true),
      );
      expect(ringkasan.pemasukan, 1000000);
      expect(ringkasan.pengeluaran, 850000);
      expect(ringkasan.saldo, 150000);

      final info = await tunggu<BudgetInfo>(
        (l) => container.listen(budgetInfoProvider, l, fireImmediately: true),
      );
      expect(info.sisa, 150000);
      expect(info.status, BudgetStatus.hampirHabis);
    });

    test('ringkasanBeranda memakai hari/bulan sekarang, bukan bulan terpilih',
        () async {
      final repo = container.read(keuanganRepositoryProvider);
      await repo.tambahTransaksi(
        jenis: 'keluar',
        jumlah: 15000,
        kategori: 'Makan',
        tanggal: DateTime(2026, 12, 11, 12),
      );
      await repo.tambahTransaksi(
        jenis: 'keluar',
        jumlah: 30000,
        kategori: 'Transport',
        tanggal: DateTime(2026, 12, 3),
      );
      await repo.setBudget(DateTime(2026, 12), 100000);

      // Pindah ke bulan lain: kartu Beranda tidak boleh ikut berubah.
      container.read(selectedBulanProvider.notifier).bulanSebelumnya();

      final beranda = await tunggu<RingkasanBeranda>(
        (l) => container.listen(ringkasanBerandaProvider, l, fireImmediately: true),
      );
      expect(beranda.pengeluaranHariIni, 15000);
      expect(beranda.pengeluaranBulanIni, 45000);
      expect(beranda.budgetBulanIni, 100000);
      expect(beranda.sisaBudget, 55000);
    });
  });
}
