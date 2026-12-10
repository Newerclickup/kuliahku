import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_logic.dart';

/// Konfigurasi adaptif untuk tampilan Grid 1 Minggu (*Timetable View*).
class GridMingguanConfig {
  const GridMingguanConfig({
    required this.kolomHariTampil,
    required this.jamMulaiMin,
    required this.jamSelesaiMax,
  });

  /// Daftar nomor hari (`1..7`) yang ditampilkan pada grid.
  /// Selalu memuat `1..5`; `6` dan `7` hanya disertakan bila ada jadwalnya.
  final List<int> kolomHariTampil;

  /// Batas jam awal (jam penuh, `0..20`).
  final int jamMulaiMin;

  /// Batas jam akhir (jam penuh, `4..24`), selalu >= `jamMulaiMin + 4`.
  final int jamSelesaiMax;

  int get totalJam => jamSelesaiMax - jamMulaiMin;
}

/// Mengambil maksimal 3 warna mata kuliah paling pagi untuk setiap hari (`1–7`).
/// Hari tanpa jadwal menghasilkan list kosong `[]`.
Map<int, List<int>> ambilWarnaTitikPerHari(List<MatkulData> semuaMatkul) {
  final grouped = <int, List<MatkulData>>{
    for (var hari = 1; hari <= 7; hari++) hari: <MatkulData>[],
  };

  for (final matkul in semuaMatkul) {
    if (matkul.hari >= 1 && matkul.hari <= 7) {
      grouped[matkul.hari]!.add(matkul);
    }
  }

  final result = <int, List<int>>{};
  for (var hari = 1; hari <= 7; hari++) {
    final list = grouped[hari]!;
    list.sort(
      (a, b) =>
          parseJamKeMenit(a.jamMulai).compareTo(parseJamKeMenit(b.jamMulai)),
    );
    result[hari] = list.take(3).map((m) => m.warna).toList(growable: false);
  }
  return result;
}

/// Menghitung konfigurasi kolom hari dan rentang jam adaptif untuk Grid 1 Minggu.
GridMingguanConfig hitungKonfigurasiGridMingguan(List<MatkulData> semuaMatkul) {
  final hasSabtu = semuaMatkul.any((m) => m.hari == 6);
  final hasMinggu = semuaMatkul.any((m) => m.hari == 7);

  final kolomHari = <int>[
    1,
    2,
    3,
    4,
    5,
    if (hasSabtu) 6,
    if (hasMinggu) 7,
  ];

  if (semuaMatkul.isEmpty) {
    return GridMingguanConfig(
      kolomHariTampil: kolomHari,
      jamMulaiMin: 8,
      jamSelesaiMax: 16,
    );
  }

  var minStartMenit = 24 * 60;
  var maxEndMenit = 0;

  for (final matkul in semuaMatkul) {
    final start = parseJamKeMenit(matkul.jamMulai);
    final end = parseJamKeMenit(matkul.jamSelesai);
    if (start < minStartMenit) minStartMenit = start;
    if (end > maxEndMenit) maxEndMenit = end;
  }

  var jamMulaiMin = (minStartMenit ~/ 60).clamp(0, 20);
  var jamSelesaiMax = ((maxEndMenit + 59) ~/ 60).clamp(1, 24);

  if (jamSelesaiMax - jamMulaiMin < 4) {
    jamSelesaiMax = (jamMulaiMin + 4).clamp(4, 24);
    if (jamSelesaiMax - jamMulaiMin < 4) {
      jamMulaiMin = (jamSelesaiMax - 4).clamp(0, 20);
    }
  }

  return GridMingguanConfig(
    kolomHariTampil: kolomHari,
    jamMulaiMin: jamMulaiMin,
    jamSelesaiMax: jamSelesaiMax,
  );
}

/// Memfilter jadwal secara case-insensitive terhadap `nama`, `dosen` (null-safe),
/// dan `ruangan` (null-safe). Jika query kosong setelah trim, mengembalikan `[]`.
/// Hasil diurutkan berdasarkan `hari` (1–7), lalu `jamMulai` menaik.
List<MatkulData> filterJadwalCepat(List<MatkulData> semuaMatkul, String query) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) {
    return const <MatkulData>[];
  }

  final matched = semuaMatkul.where((matkul) {
    final inNama = matkul.nama.toLowerCase().contains(normalized);
    final inDosen = matkul.dosen?.toLowerCase().contains(normalized) ?? false;
    final inRuangan =
        matkul.ruangan?.toLowerCase().contains(normalized) ?? false;
    return inNama || inDosen || inRuangan;
  }).toList();

  matched.sort((a, b) {
    final cmpHari = a.hari.compareTo(b.hari);
    if (cmpHari != 0) return cmpHari;
    return parseJamKeMenit(a.jamMulai).compareTo(parseJamKeMenit(b.jamMulai));
  });

  return matched;
}
