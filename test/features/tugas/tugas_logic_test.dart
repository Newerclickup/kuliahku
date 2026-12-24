import 'package:flutter_test/flutter_test.dart';
import 'package:kuliahku/features/tugas/domain/tugas_logic.dart';
import 'package:kuliahku/features/tugas/domain/tugas_models.dart';

Tugas _buatTugas({
  required int id,
  required String judul,
  String deskripsi = '',
  int? matkulId,
  String? namaMatkul,
  PrioritasTugas prioritas = PrioritasTugas.sedang,
  StatusTugas status = StatusTugas.belumMulai,
  required DateTime deadline,
  DateTime? completedAt,
}) {
  return Tugas(
    id: id,
    semester: 1,
    matkulId: matkulId,
    namaMatkul: namaMatkul,
    judul: judul,
    deskripsi: deskripsi,
    prioritas: prioritas,
    status: status,
    deadline: deadline,
    createdAt: DateTime(2026, 12, 1, 8, 0),
    completedAt: completedAt,
  );
}

void main() {
  final now = DateTime(2026, 12, 9, 10, 0); // Rabu, 9 Desember 2026 10:00

  group('Pure Logic — tentukanGrupWaktuTugas', () {
    test('status selesai selalu masuk grup selesai walau deadline lewat', () {
      expect(
        tentukanGrupWaktuTugas(
          deadline: DateTime(2026, 12, 1, 10, 0),
          status: StatusTugas.selesai,
          now: now,
        ),
        GrupWaktuTugas.selesai,
      );
    });

    test('deadline sebelum now (status aktif) -> terlambat', () {
      expect(
        tentukanGrupWaktuTugas(
          deadline: DateTime(2026, 12, 9, 9, 59),
          status: StatusTugas.belumMulai,
          now: now,
        ),
        GrupWaktuTugas.terlambat,
      );
      expect(
        tentukanGrupWaktuTugas(
          deadline: DateTime(2026, 12, 8, 23, 59),
          status: StatusTugas.dikerjakan,
          now: now,
        ),
        GrupWaktuTugas.terlambat,
      );
    });

    test('tanggal sama dengan now dan belum lewat -> hariIni', () {
      expect(
        tentukanGrupWaktuTugas(
          deadline: DateTime(2026, 12, 9, 10, 0),
          status: StatusTugas.belumMulai,
          now: now,
        ),
        GrupWaktuTugas.hariIni,
      );
      expect(
        tentukanGrupWaktuTugas(
          deadline: DateTime(2026, 12, 9, 23, 59),
          status: StatusTugas.dikerjakan,
          now: now,
        ),
        GrupWaktuTugas.hariIni,
      );
    });

    test('dalam 1–7 hari ke depan -> mingguIni; > 7 hari -> mendatang', () {
      expect(
        tentukanGrupWaktuTugas(
          deadline: DateTime(2026, 12, 10, 8, 0),
          status: StatusTugas.belumMulai,
          now: now,
        ),
        GrupWaktuTugas.mingguIni,
      );
      expect(
        tentukanGrupWaktuTugas(
          deadline: DateTime(2026, 12, 16, 23, 59),
          status: StatusTugas.belumMulai,
          now: now,
        ),
        GrupWaktuTugas.mingguIni,
      );
      expect(
        tentukanGrupWaktuTugas(
          deadline: DateTime(2026, 12, 17, 0, 0),
          status: StatusTugas.belumMulai,
          now: now,
        ),
        GrupWaktuTugas.mendatang,
      );
    });
  });

  group('Pure Logic — formatSisaWaktuTugas', () {
    test('status selesai mengembalikan "Selesai"', () {
      expect(
        formatSisaWaktuTugas(
          deadline: DateTime(2026, 12, 1, 10, 0),
          status: StatusTugas.selesai,
          now: now,
        ),
        'Selesai',
      );
    });

    test('terlambat: menit, jam, dan hari ringkas', () {
      expect(
        formatSisaWaktuTugas(
          deadline: DateTime(2026, 12, 9, 9, 15),
          status: StatusTugas.belumMulai,
          now: now,
        ),
        'Terlambat 45 menit',
      );
      expect(
        formatSisaWaktuTugas(
          deadline: DateTime(2026, 12, 9, 7, 0),
          status: StatusTugas.dikerjakan,
          now: now,
        ),
        'Terlambat 3 jam',
      );
      expect(
        formatSisaWaktuTugas(
          deadline: DateTime(2026, 12, 7, 10, 0),
          status: StatusTugas.belumMulai,
          now: now,
        ),
        'Terlambat 2 hari',
      );
    });

    test('belum lewat: < 60 menit (ceil, min 1), < 24 jam hari sama, besok, 2-7 hari, > 7 hari',
        () {
      // 0 detik sisa -> min 1 menit
      expect(
        formatSisaWaktuTugas(
          deadline: now,
          status: StatusTugas.belumMulai,
          now: now,
        ),
        'Sisa 1 menit lagi',
      );
      // 25 menit 10 detik -> ceil 26 menit
      expect(
        formatSisaWaktuTugas(
          deadline: DateTime(2026, 12, 9, 10, 25, 10),
          status: StatusTugas.belumMulai,
          now: now,
        ),
        'Sisa 26 menit lagi',
      );
      // 5 jam lagi di hari sama
      expect(
        formatSisaWaktuTugas(
          deadline: DateTime(2026, 12, 9, 15, 30),
          status: StatusTugas.dikerjakan,
          now: now,
        ),
        'Sisa 5 jam lagi',
      );
      // Besok -> "Besok, HH:mm"
      expect(
        formatSisaWaktuTugas(
          deadline: DateTime(2026, 12, 10, 23, 59),
          status: StatusTugas.belumMulai,
          now: now,
        ),
        'Besok, 23:59',
      );
      // 2-7 hari -> "X hari lagi"
      expect(
        formatSisaWaktuTugas(
          deadline: DateTime(2026, 12, 12, 18, 0),
          status: StatusTugas.belumMulai,
          now: now,
        ),
        '3 hari lagi',
      );
      // > 7 hari -> format tanggal lokal ringkas ("18 Jan, 23:59")
      expect(
        formatSisaWaktuTugas(
          deadline: DateTime(2027, 1, 18, 23, 59),
          status: StatusTugas.belumMulai,
          now: now,
        ),
        '18 Jan, 23:59',
      );
    });
  });

  group('Pure Logic — hitungProgresSubTugas & hitungRingkasanTugas', () {
    test('hitungProgresSubTugas mengembalikan selesai, total, dan rasio 0.0–1.0',
        () {
      expect(
        hitungProgresSubTugas(const <SubTugas>[]),
        const ProgresSubTugas(selesai: 0, total: 0, rasio: 0.0),
      );

      final items = <SubTugas>[
        const SubTugas(id: 1, tugasId: 10, judul: 'Riset', isSelesai: true),
        const SubTugas(id: 2, tugasId: 10, judul: 'Draft', isSelesai: true),
        const SubTugas(id: 3, tugasId: 10, judul: 'Review', isSelesai: false),
        const SubTugas(id: 4, tugasId: 10, judul: 'Kumpul', isSelesai: false),
      ];
      final progres = hitungProgresSubTugas(items);
      expect(progres.selesai, 2);
      expect(progres.total, 4);
      expect(progres.rasio, 0.5);
    });

    test('hitungRingkasanTugas menghitung aktif, terlambat, dan selesai akurat',
        () {
      final daftar = <Tugas>[
        _buatTugas(
          id: 1,
          judul: 'Telat',
          status: StatusTugas.belumMulai,
          deadline: DateTime(2026, 12, 8, 23, 59),
        ),
        _buatTugas(
          id: 2,
          judul: 'Dikerjakan Hari Ini',
          status: StatusTugas.dikerjakan,
          deadline: DateTime(2026, 12, 9, 20, 0),
        ),
        _buatTugas(
          id: 3,
          judul: 'Selesai Walau Lewat',
          status: StatusTugas.selesai,
          deadline: DateTime(2026, 12, 5, 12, 0),
        ),
      ];

      expect(
        hitungRingkasanTugas(daftar, now),
        const RingkasanTugas(aktif: 2, terlambat: 1, selesai: 1),
      );
    });
  });

  group('Pure Logic — filterDanUrutkanTugas & Helper Pengingat', () {
    test('filter case-insensitive (judul/deskripsi/matkul), status, matkulId, prioritas, dan sorting',
        () {
      final t1 = _buatTugas(
        id: 1,
        judul: 'Makalah AI',
        deskripsi: 'Bahas neural network',
        matkulId: 10,
        namaMatkul: 'Kecerdasan Buatan',
        prioritas: PrioritasTugas.rendah,
        status: StatusTugas.belumMulai,
        deadline: DateTime(2026, 12, 12, 23, 59),
      );
      final t2 = _buatTugas(
        id: 2,
        judul: 'Laporan Praktikum',
        deskripsi: 'Normalisasi tabel',
        matkulId: 20,
        namaMatkul: 'Basis Data',
        prioritas: PrioritasTugas.tinggi,
        status: StatusTugas.dikerjakan,
        deadline: DateTime(2026, 12, 12, 23, 59),
      );
      final t3 = _buatTugas(
        id: 3,
        judul: 'Kuis Cepat',
        matkulId: null,
        namaMatkul: null,
        prioritas: PrioritasTugas.sedang,
        status: StatusTugas.belumMulai,
        deadline: DateTime(2026, 12, 10, 12, 0),
      );
      final t4 = _buatTugas(
        id: 4,
        judul: 'Tugas Lama Selesai',
        status: StatusTugas.selesai,
        deadline: DateTime(2026, 12, 5, 12, 0),
        completedAt: DateTime(2026, 12, 6, 10, 0),
      );
      final t5 = _buatTugas(
        id: 5,
        judul: 'Tugas Baru Selesai',
        status: StatusTugas.selesai,
        deadline: DateTime(2026, 12, 4, 12, 0),
        completedAt: DateTime(2026, 12, 8, 15, 0),
      );

      final all = [t1, t2, t3, t4, t5];

      // Urutan default: aktif dulu (deadline terdekat, lalu prioritas tinggi),
      // baru selesai (completedAt terbaru dulu)
      final sorted = filterDanUrutkanTugas(all);
      expect(sorted.map((e) => e.id).toList(), [3, 2, 1, 5, 4]);

      // Cari berdasarkan deskripsi case-insensitive
      expect(
        filterDanUrutkanTugas(all, query: 'NEURAL').map((e) => e.id).toList(),
        [1],
      );

      // Cari berdasarkan nama matkul
      expect(
        filterDanUrutkanTugas(all, query: 'basis data')
            .map((e) => e.id)
            .toList(),
        [2],
      );

      // Filter status + prioritas + matkulId + hanyaUmum
      expect(
        filterDanUrutkanTugas(all, status: StatusTugas.selesai)
            .map((e) => e.id)
            .toList(),
        [5, 4],
      );
      expect(
        filterDanUrutkanTugas(all, matkulId: 20).map((e) => e.id).toList(),
        [2],
      );
      expect(
        filterDanUrutkanTugas(all, hanyaUmum: true, status: StatusTugas.belumMulai)
            .map((e) => e.id)
            .toList(),
        [3],
      );
      expect(
        filterDanUrutkanTugas(all, prioritas: PrioritasTugas.tinggi)
            .map((e) => e.id)
            .toList(),
        [2],
      );
    });

    test('hitungWaktuPengingatTugas hanya mengembalikan waktu di masa depan untuk tugas aktif',
        () {
      expect(
        hitungWaktuPengingatTugas(
          deadline: DateTime(2026, 12, 12, 10, 0),
          status: StatusTugas.belumMulai,
          pengingatMenit: 1440,
          now: now,
        ),
        DateTime(2026, 12, 11, 10, 0),
      );
      // Tugas selesai -> null
      expect(
        hitungWaktuPengingatTugas(
          deadline: DateTime(2026, 12, 12, 10, 0),
          status: StatusTugas.selesai,
          pengingatMenit: 1440,
          now: now,
        ),
        isNull,
      );
      // Trigger sudah lewat -> null
      expect(
        hitungWaktuPengingatTugas(
          deadline: DateTime(2026, 12, 9, 10, 30),
          status: StatusTugas.belumMulai,
          pengingatMenit: 60,
          now: now,
        ),
        isNull,
      );
      // Pengingat mati -> null
      expect(
        hitungWaktuPengingatTugas(
          deadline: DateTime(2026, 12, 12, 10, 0),
          status: StatusTugas.belumMulai,
          pengingatMenit: null,
          now: now,
        ),
        isNull,
      );
    });
  });
}
