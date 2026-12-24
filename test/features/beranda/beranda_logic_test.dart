import 'package:flutter_test/flutter_test.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/beranda/domain/beranda_logic.dart';
import 'package:kuliahku/features/tugas/domain/tugas_models.dart';

MatkulData _buatMatkul({
  required int id,
  required String nama,
  int hari = 4,
  String jamMulai = '08:00',
  String jamSelesai = '10:00',
  int warna = 0xFF1D4ED8,
  int semester = 1,
  int sks = 3,
  int totalPertemuan = 16,
  int minKehadiranPersen = 75,
  int hadir = 0,
  int izin = 0,
  int sakit = 0,
  int alpa = 0,
}) {
  return MatkulData(
    id: id,
    nama: nama,
    dosen: null,
    ruangan: 'R.301',
    hari: hari,
    jamMulai: jamMulai,
    jamSelesai: jamSelesai,
    warna: warna,
    pengingatMenit: null,
    semester: semester,
    sks: sks,
    totalPertemuan: totalPertemuan,
    minKehadiranPersen: minKehadiranPersen,
    hadir: hadir,
    izin: izin,
    sakit: sakit,
    alpa: alpa,
  );
}

Tugas _buatTugas({
  required int id,
  required String judul,
  required DateTime deadline,
  PrioritasTugas prioritas = PrioritasTugas.sedang,
  StatusTugas status = StatusTugas.belumMulai,
}) {
  return Tugas(
    id: id,
    semester: 1,
    judul: judul,
    prioritas: prioritas,
    status: status,
    deadline: deadline,
    createdAt: DateTime(2026, 12, 1, 8, 0),
  );
}

void main() {
  group('Pure Logic — sapaanBerdasarkanJam', () {
    test('rentang waktu dan seluruh titik batas (03:59, 04:00, 10:59, 11:00, 14:59, 15:00, 17:59, 18:00)',
        () {
      expect(sapaanBerdasarkanJam(DateTime(2026, 12, 24, 0, 0)), 'Selamat malam');
      expect(sapaanBerdasarkanJam(DateTime(2026, 12, 24, 3, 59)), 'Selamat malam');
      expect(sapaanBerdasarkanJam(DateTime(2026, 12, 24, 4, 0)), 'Selamat pagi');
      expect(sapaanBerdasarkanJam(DateTime(2026, 12, 24, 8, 30)), 'Selamat pagi');
      expect(sapaanBerdasarkanJam(DateTime(2026, 12, 24, 10, 59)), 'Selamat pagi');
      expect(sapaanBerdasarkanJam(DateTime(2026, 12, 24, 11, 0)), 'Selamat siang');
      expect(sapaanBerdasarkanJam(DateTime(2026, 12, 24, 13, 15)), 'Selamat siang');
      expect(sapaanBerdasarkanJam(DateTime(2026, 12, 24, 14, 59)), 'Selamat siang');
      expect(sapaanBerdasarkanJam(DateTime(2026, 12, 24, 15, 0)), 'Selamat sore');
      expect(sapaanBerdasarkanJam(DateTime(2026, 12, 24, 17, 59)), 'Selamat sore');
      expect(sapaanBerdasarkanJam(DateTime(2026, 12, 24, 18, 0)), 'Selamat malam');
      expect(sapaanBerdasarkanJam(DateTime(2026, 12, 24, 23, 59)), 'Selamat malam');
    });
  });

  group('Pure Logic — tentukanFokusJadwalBeranda', () {
    final matkulPagi = _buatMatkul(
      id: 1,
      nama: 'Algoritma',
      jamMulai: '08:00',
      jamSelesai: '10:00',
    );
    final matkulSiang = _buatMatkul(
      id: 2,
      nama: 'Basis Data',
      jamMulai: '13:00',
      jamSelesai: '15:00',
    );
    final matkulBesok = _buatMatkul(
      id: 3,
      nama: 'Jaringan Komputer',
      hari: 5,
      jamMulai: '09:00',
      jamSelesai: '11:00',
    );
    final matkulBesokAwal = _buatMatkul(
      id: 4,
      nama: 'Sistem Operasi',
      hari: 5,
      jamMulai: '07:30',
      jamSelesai: '09:00',
    );

    test('kondisi 1: sedangBerlangsung (tepat jamMulai inklusif & sisa menit ceil)',
        () {
      final tepatMulai = tentukanFokusJadwalBeranda(
        jadwalHariIni: [matkulSiang, matkulPagi],
        jadwalBesok: [matkulBesok],
        now: DateTime(2026, 12, 24, 8, 0),
      );
      expect(tepatMulai.kondisi, KondisiFokusJadwal.sedangBerlangsung);
      expect(tepatMulai.matkul?.id, matkulPagi.id);
      expect(tepatMulai.sisaMenit, 120);

      final tengahKelas = tentukanFokusJadwalBeranda(
        jadwalHariIni: [matkulPagi, matkulSiang],
        jadwalBesok: [matkulBesok],
        now: DateTime(2026, 12, 24, 9, 25, 20),
      );
      expect(tengahKelas.kondisi, KondisiFokusJadwal.sedangBerlangsung);
      expect(tengahKelas.sisaMenit, 35);
    });

    test('kondisi 2: kelasBerikutnya (termasuk tepat di jamSelesai kelas sebelumnya)',
        () {
      final tepatSelesaiPagi = tentukanFokusJadwalBeranda(
        jadwalHariIni: [matkulSiang, matkulPagi],
        jadwalBesok: [matkulBesok],
        now: DateTime(2026, 12, 24, 10, 0),
      );
      expect(tepatSelesaiPagi.kondisi, KondisiFokusJadwal.kelasBerikutnya);
      expect(tepatSelesaiPagi.matkul?.id, matkulSiang.id);
      expect(tepatSelesaiPagi.menitMenujuMulai, 180);

      final sebelumPagi = tentukanFokusJadwalBeranda(
        jadwalHariIni: [matkulSiang, matkulPagi],
        jadwalBesok: const [],
        now: DateTime(2026, 12, 24, 7, 15, 10),
      );
      expect(sebelumPagi.kondisi, KondisiFokusJadwal.kelasBerikutnya);
      expect(sebelumPagi.matkul?.id, matkulPagi.id);
      expect(sebelumPagi.menitMenujuMulai, 45);
    });

    test('kondisi 3: selesaiHariIniAdaBesok memilih kelas pertama besok', () {
      final setelahSemuaKelas = tentukanFokusJadwalBeranda(
        jadwalHariIni: [matkulPagi, matkulSiang],
        jadwalBesok: [matkulBesok, matkulBesokAwal],
        now: DateTime(2026, 12, 24, 16, 0),
      );
      expect(
        setelahSemuaKelas.kondisi,
        KondisiFokusJadwal.selesaiHariIniAdaBesok,
      );
      expect(setelahSemuaKelas.matkul?.id, matkulBesokAwal.id);
      expect(setelahSemuaKelas.hariIniAdaKelas, isTrue);

      final hariIniKosongBesokAda = tentukanFokusJadwalBeranda(
        jadwalHariIni: const [],
        jadwalBesok: [matkulBesok],
        now: DateTime(2026, 12, 24, 9, 0),
      );
      expect(
        hariIniKosongBesokAda.kondisi,
        KondisiFokusJadwal.selesaiHariIniAdaBesok,
      );
      expect(hariIniKosongBesokAda.matkul?.id, matkulBesok.id);
      expect(hariIniKosongBesokAda.hariIniAdaKelas, isFalse);
    });

    test('kondisi 4: tidakAdaJadwal saat hari ini selesai/kosong dan besok kosong',
        () {
      final kosongTotal = tentukanFokusJadwalBeranda(
        jadwalHariIni: const [],
        jadwalBesok: const [],
        now: DateTime(2026, 12, 24, 10, 0),
      );
      expect(kosongTotal.kondisi, KondisiFokusJadwal.tidakAdaJadwal);
      expect(kosongTotal.matkul, isNull);
      expect(kosongTotal.hariIniAdaKelas, isFalse);

      final selesaiDanBesokKosong = tentukanFokusJadwalBeranda(
        jadwalHariIni: [matkulPagi],
        jadwalBesok: const [],
        now: DateTime(2026, 12, 24, 11, 0),
      );
      expect(selesaiDanBesokKosong.kondisi, KondisiFokusJadwal.tidakAdaJadwal);
      expect(selesaiDanBesokKosong.matkul, isNull);
      expect(selesaiDanBesokKosong.hariIniAdaKelas, isTrue);
    });
  });

  group('Pure Logic — pilihTugasMendesak', () {
    final now = DateTime(2026, 12, 24, 12, 0);

    test(
        'mengecualikan tugas selesai, mendahulukan terlambat & deadline terdekat, tie-break prioritas, limit 3',
        () {
      final daftar = [
        _buatTugas(
          id: 1,
          judul: 'Sudah Selesai Terlambat',
          deadline: DateTime(2026, 12, 20, 23, 59),
          prioritas: PrioritasTugas.tinggi,
          status: StatusTugas.selesai,
        ),
        _buatTugas(
          id: 2,
          judul: 'Deadline Sama Rendah',
          deadline: DateTime(2026, 12, 25, 23, 59),
          prioritas: PrioritasTugas.rendah,
        ),
        _buatTugas(
          id: 3,
          judul: 'Deadline Sama Tinggi',
          deadline: DateTime(2026, 12, 25, 23, 59),
          prioritas: PrioritasTugas.tinggi,
        ),
        _buatTugas(
          id: 4,
          judul: 'Terlambat Kemarin',
          deadline: DateTime(2026, 12, 23, 23, 59),
          prioritas: PrioritasTugas.rendah,
        ),
        _buatTugas(
          id: 5,
          judul: 'Deadline Sama Sedang',
          deadline: DateTime(2026, 12, 25, 23, 59),
          prioritas: PrioritasTugas.sedang,
        ),
        _buatTugas(
          id: 6,
          judul: 'Minggu Depan',
          deadline: DateTime(2026, 12, 31, 23, 59),
          prioritas: PrioritasTugas.tinggi,
        ),
      ];

      final hasil = pilihTugasMendesak(daftarTugas: daftar, now: now);
      expect(hasil.length, 3);
      expect(hasil.map((t) => t.id).toList(), [4, 3, 5]);
    });

    test('limit <= 0 mengembalikan list kosong', () {
      final daftar = [
        _buatTugas(
          id: 1,
          judul: 'Tugas Aktif',
          deadline: DateTime(2026, 12, 25, 10, 0),
        ),
      ];
      expect(pilihTugasMendesak(daftarTugas: daftar, now: now, limit: 0), isEmpty);
    });
  });

  group('Pure Logic — hitungPeringatanAbsen', () {
    test('semua matkul aman -> adaPeringatan false', () {
      final matkulAman = [
        _buatMatkul(id: 1, nama: 'Matkul A', totalPertemuan: 16, alpa: 1),
        _buatMatkul(id: 2, nama: 'Matkul B', totalPertemuan: 16, izin: 2),
      ];

      final res = hitungPeringatanAbsen(matkulAman);
      expect(res.jumlahBahaya, 0);
      expect(res.jumlahWaspada, 0);
      expect(res.adaPeringatan, isFalse);
      expect(res.pesanRingkas, isEmpty);
    });

    test('mendeteksi waspada (sisa 1 atau 0) dan bahaya (sisa < 0) sesuai aturan Jadwal',
        () {
      // 16 pertemuan, min 75% -> min hadir 12, maks tidak hadir = 4.
      // totalTidakHadir 3 -> sisa 1 (waspada)
      // totalTidakHadir 4 -> sisa 0 (waspada)
      // totalTidakHadir 5 -> sisa -1 (bahaya)
      final daftar = [
        _buatMatkul(id: 1, nama: 'Aman', alpa: 1),
        _buatMatkul(id: 2, nama: 'Waspada 1', izin: 1, sakit: 1, alpa: 1),
        _buatMatkul(id: 3, nama: 'Waspada 0', alpa: 4),
        _buatMatkul(id: 4, nama: 'Bahaya', alpa: 5),
      ];

      final res = hitungPeringatanAbsen(daftar);
      expect(res.jumlahBahaya, 1);
      expect(res.jumlahWaspada, 2);
      expect(res.totalPeringatan, 3);
      expect(res.adaPeringatan, isTrue);
      expect(res.pesanRingkas, contains('1 matkul di bawah syarat UAS'));
      expect(res.pesanRingkas, contains('2 mendekati batas'));
    });
  });

  group('Pure Logic — Helper Format & Utilitas', () {
    test('formatDurasiMenit & formatDurasiMenitLagi', () {
      expect(formatDurasiMenit(80), '1 jam 20 menit');
      expect(formatDurasiMenit(60), '1 jam');
      expect(formatDurasiMenit(25), '25 menit');
      expect(formatDurasiMenitLagi(80), '1 jam 20 menit lagi');
      expect(formatDurasiMenitLagi(25), '25 menit lagi');
    });

    test('formatRupiahBeranda & mode sensor', () {
      expect(
        formatRupiahBeranda(1250000, sembunyikan: false),
        'Rp 1.250.000',
      );
      expect(
        formatRupiahBeranda(1250000, sembunyikan: true),
        nominalDisensor,
      );
    });

    test('formatNamaSapaan & hariBesokDari', () {
      expect(formatNamaSapaan('  '), 'Mahasiswa');
      expect(formatNamaSapaan(' Kahlil '), 'Kahlil');
      expect(hariBesokDari(1), 2);
      expect(hariBesokDari(6), 7);
      expect(hariBesokDari(7), 1);
    });
  });
}
