import 'package:flutter_test/flutter_test.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/jadwal/domain/jadwal_view_logic.dart';

MatkulData _matkul({
  required int id,
  required String nama,
  String? dosen,
  String? ruangan,
  required int hari,
  required String jamMulai,
  required String jamSelesai,
  required int warna,
}) {
  return MatkulData(
    id: id,
    nama: nama,
    dosen: dosen,
    ruangan: ruangan,
    hari: hari,
    jamMulai: jamMulai,
    jamSelesai: jamSelesai,
    warna: warna,
    pengingatMenit: null,
    semester: 1,
    sks: 3,
    totalPertemuan: 16,
    minKehadiranPersen: 75,
    hadir: 0,
    izin: 0,
    sakit: 0,
    alpa: 0,
  );
}

void main() {
  group('Pure Logic — ambilWarnaTitikPerHari', () {
    test('urut berdasarkan jamMulai, maksimal 3 warna, hari kosong -> [] untuk key 1–7',
        () {
      final list = <MatkulData>[
        _matkul(
          id: 1,
          nama: 'Siang',
          hari: 1,
          jamMulai: '13:00',
          jamSelesai: '14:00',
          warna: 0xFFDC2626,
        ),
        _matkul(
          id: 2,
          nama: 'Pagi',
          hari: 1,
          jamMulai: '07:30',
          jamSelesai: '09:00',
          warna: 0xFF1D4ED8,
        ),
        _matkul(
          id: 3,
          nama: 'Sore',
          hari: 1,
          jamMulai: '16:00',
          jamSelesai: '17:00',
          warna: 0xFF7C3AED,
        ),
        _matkul(
          id: 4,
          nama: 'Pagi 2',
          hari: 1,
          jamMulai: '10:00',
          jamSelesai: '11:30',
          warna: 0xFF15803D,
        ),
      ];

      final map = ambilWarnaTitikPerHari(list);
      expect(map.keys.toList(), [1, 2, 3, 4, 5, 6, 7]);
      // 3 matkul paling pagi pada Senin: 07:30, 10:00, 13:00 (16:00 terpotong)
      expect(map[1], [0xFF1D4ED8, 0xFF15803D, 0xFFDC2626]);
      expect(map[2], isEmpty);
      expect(map[7], isEmpty);
    });
  });

  group('Pure Logic — hitungKonfigurasiGridMingguan', () {
    test('Sabtu & Minggu tersembunyi saat kosong, muncul otomatis saat ada jadwal',
        () {
      final seninOnly = [
        _matkul(
          id: 1,
          nama: 'Matkul A',
          hari: 1,
          jamMulai: '08:15',
          jamSelesai: '14:30',
          warna: 0xFF1D4ED8,
        ),
      ];

      final cfgSenin = hitungKonfigurasiGridMingguan(seninOnly);
      expect(cfgSenin.kolomHariTampil, [1, 2, 3, 4, 5]);
      // 08:15 -> 8, 14:30 -> dibulatkan ke atas ke 15
      expect(cfgSenin.jamMulaiMin, 8);
      expect(cfgSenin.jamSelesaiMax, 15);

      final withSabtu = [
        ...seninOnly,
        _matkul(
          id: 2,
          nama: 'Matkul Sabtu',
          hari: 6,
          jamMulai: '09:00',
          jamSelesai: '11:00',
          warna: 0xFF0F766E,
        ),
      ];
      expect(
        hitungKonfigurasiGridMingguan(withSabtu).kolomHariTampil,
        [1, 2, 3, 4, 5, 6],
      );

      final withMingguOnly = [
        ...seninOnly,
        _matkul(
          id: 3,
          nama: 'Matkul Minggu',
          hari: 7,
          jamMulai: '10:00',
          jamSelesai: '12:00',
          warna: 0xFF7C3AED,
        ),
      ];
      expect(
        hitungKonfigurasiGridMingguan(withMingguOnly).kolomHariTampil,
        [1, 2, 3, 4, 5, 7],
      );
    });

    test('rentang jam menjaga minimal 4 jam', () {
      final singkat = [
        _matkul(
          id: 1,
          nama: 'Singkat',
          hari: 2,
          jamMulai: '09:00',
          jamSelesai: '10:00',
          warna: 0xFF1D4ED8,
        ),
      ];
      final cfg = hitungKonfigurasiGridMingguan(singkat);
      expect(cfg.jamMulaiMin, 9);
      expect(cfg.jamSelesaiMax, 13);
      expect(cfg.totalJam, 4);
    });
  });

  group('Pure Logic — filterJadwalCepat', () {
    final semua = <MatkulData>[
      _matkul(
        id: 1,
        nama: 'Basis Data',
        dosen: 'Dr. Budi Santoso',
        ruangan: 'Lab R.302',
        hari: 3,
        jamMulai: '10:00',
        jamSelesai: '11:40',
        warna: 0xFF0F766E,
      ),
      _matkul(
        id: 2,
        nama: 'Pemrograman Mobile',
        dosen: null,
        ruangan: null,
        hari: 1,
        jamMulai: '13:00',
        jamSelesai: '14:40',
        warna: 0xFF1D4ED8,
      ),
      _matkul(
        id: 3,
        nama: 'Algoritma & Pemrograman',
        dosen: 'Ibu Sari',
        ruangan: 'R.101',
        hari: 1,
        jamMulai: '08:00',
        jamSelesai: '09:40',
        warna: 0xFF15803D,
      ),
    ];

    test('query kosong/spasi mengembalikan list kosong', () {
      expect(filterJadwalCepat(semua, ''), isEmpty);
      expect(filterJadwalCepat(semua, '   '), isEmpty);
    });

    test('mencocokkan nama, dosen, ruangan (case-insensitive & trim) dan urut hari + jamMulai',
        () {
      // By nama -> cocok 2 matkul di hari Senin, terurut 08:00 lalu 13:00
      final byNama = filterJadwalCepat(semua, '  pemrograman ');
      expect(byNama.map((m) => m.id).toList(), [3, 2]);

      // By dosen
      final byDosen = filterJadwalCepat(semua, 'BUDI');
      expect(byDosen.map((m) => m.id).toList(), [1]);

      // By ruangan
      final byRuangan = filterJadwalCepat(semua, 'r.302');
      expect(byRuangan.map((m) => m.id).toList(), [1]);

      // Tidak cocok -> kosong
      expect(filterJadwalCepat(semua, 'fisika kuantum'), isEmpty);
    });
  });
}
