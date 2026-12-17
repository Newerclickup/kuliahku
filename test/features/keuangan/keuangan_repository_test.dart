import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/keuangan/application/keuangan_exceptions.dart';
import 'package:kuliahku/features/keuangan/data/keuangan_repository.dart';

void main() {
  late AppDatabase db;
  late KeuanganRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = KeuanganRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> tambah({
    String jenis = 'keluar',
    int jumlah = 10000,
    String kategori = 'Makan',
    String? catatan,
    required DateTime tanggal,
  }) {
    return repo.tambahTransaksi(
      jenis: jenis,
      jumlah: jumlah,
      kategori: kategori,
      catatan: catatan,
      tanggal: tanggal,
    );
  }

  group('KeuanganRepository — transaksi', () {
    test('getTransaksiByBulan hanya mengembalikan bulan itu, terbaru di atas',
        () async {
      await tambah(tanggal: DateTime(2026, 11, 30, 23, 59));
      await tambah(jumlah: 11000, tanggal: DateTime(2026, 12, 1, 0, 0));
      await tambah(jumlah: 12000, tanggal: DateTime(2026, 12, 15, 9));
      await tambah(jumlah: 13000, tanggal: DateTime(2026, 12, 31, 23, 59));
      await tambah(tanggal: DateTime(2027, 1, 1, 0, 0));

      final desember = await repo.getTransaksiByBulan(DateTime(2026, 12, 20));
      expect(desember.map((t) => t.jumlah).toList(), [13000, 12000, 11000]);
    });

    test('watchTransaksiByBulan memancarkan data terbaru setelah insert',
        () async {
      final hasil = <int>[];
      final sub = repo
          .watchTransaksiByBulan(DateTime(2026, 12))
          .listen((list) => hasil.add(list.length));

      await Future<void>.delayed(const Duration(milliseconds: 50));
      await tambah(tanggal: DateTime(2026, 12, 5));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await sub.cancel();

      expect(hasil.first, 0);
      expect(hasil.last, 1);
    });

    test('catatan kosong/spasi disimpan sebagai null, catatan diisi di-trim',
        () async {
      final id1 = await tambah(catatan: '   ', tanggal: DateTime(2026, 12, 5));
      final id2 =
          await tambah(catatan: '  makan siang ', tanggal: DateTime(2026, 12, 5));

      expect((await repo.getTransaksiById(id1))!.catatan, isNull);
      expect((await repo.getTransaksiById(id2))!.catatan, 'makan siang');
    });

    test('ubahTransaksi memperbarui data; id tidak ada mengembalikan false',
        () async {
      final id = await tambah(
        jumlah: 15000,
        catatan: 'lama',
        tanggal: DateTime(2026, 12, 5, 12),
      );

      final berhasil = await repo.ubahTransaksi(
        id: id,
        jenis: 'keluar',
        jumlah: 20000,
        kategori: 'Transport',
        catatan: null,
        tanggal: DateTime(2026, 12, 6, 8),
      );
      expect(berhasil, isTrue);

      final data = (await repo.getTransaksiById(id))!;
      expect(data.jumlah, 20000);
      expect(data.kategori, 'Transport');
      expect(data.catatan, isNull);
      expect(data.tanggal, DateTime(2026, 12, 6, 8));

      final tidakAda = await repo.ubahTransaksi(
        id: 9999,
        jenis: 'keluar',
        jumlah: 1000,
        kategori: 'Makan',
        tanggal: DateTime(2026, 12, 6),
      );
      expect(tidakAda, isFalse);
    });

    test('hapusTransaksi lalu pulihkanTransaksi mengembalikan data dengan id sama',
        () async {
      final id = await tambah(
        jumlah: 15000,
        catatan: 'makan siang',
        tanggal: DateTime(2026, 12, 5, 12),
      );
      final asli = (await repo.getTransaksiById(id))!;

      expect(await repo.hapusTransaksi(id), isTrue);
      expect(await repo.getTransaksiById(id), isNull);
      expect(await repo.hapusTransaksi(id), isFalse);

      await repo.pulihkanTransaksi(asli);
      final pulih = (await repo.getTransaksiById(id))!;
      expect(pulih.id, id);
      expect(pulih.jumlah, 15000);
      expect(pulih.catatan, 'makan siang');
    });

    test('input tidak valid ditolak sebelum menyentuh database', () async {
      await expectLater(
        tambah(jumlah: 0, tanggal: DateTime(2026, 12, 5)),
        throwsA(isA<KeuanganValidationException>()),
      );
      await expectLater(
        tambah(
          jenis: 'masuk',
          kategori: 'Transport',
          tanggal: DateTime(2026, 12, 5),
        ),
        throwsA(isA<KeuanganValidationException>()),
      );
      expect(await repo.getTransaksiByBulan(DateTime(2026, 12)), isEmpty);
    });
  });

  group('KeuanganRepository — budget', () {
    test('setBudget membuat lalu memperbarui satu baris per bulan', () async {
      final desember = DateTime(2026, 12, 11);

      expect(await repo.watchBudgetJumlah(desember).first, isNull);

      await repo.setBudget(desember, 1500000);
      expect(await repo.watchBudgetJumlah(desember).first, 1500000);

      await repo.setBudget(DateTime(2026, 12, 25), 1800000);
      expect(await repo.watchBudgetJumlah(desember).first, 1800000);

      final jumlahBaris = await db.select(db.budget).get();
      expect(jumlahBaris.length, 1);

      expect(await repo.watchBudgetJumlah(DateTime(2027, 1)).first, isNull);
    });

    test('hapusBudget mengembalikan ke belum diatur; budget negatif ditolak',
        () async {
      final desember = DateTime(2026, 12);
      await repo.setBudget(desember, 500000);
      await repo.hapusBudget(desember);
      expect(await repo.watchBudgetJumlah(desember).first, isNull);

      await expectLater(
        repo.setBudget(desember, -1),
        throwsA(isA<KeuanganValidationException>()),
      );
    });
  });
}
