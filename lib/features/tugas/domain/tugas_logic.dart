import 'dart:math' as math;

import 'package:kuliahku/core/utils/formatters.dart';
import 'package:kuliahku/features/tugas/domain/tugas_models.dart';

const List<String> _singkatanBulanId = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

int _selisihHariKalender(DateTime from, DateTime to) {
  final fromDate = DateTime.utc(from.year, from.month, from.day);
  final toDate = DateTime.utc(to.year, to.month, to.day);
  return toDate.difference(fromDate).inDays;
}

/// Menentukan grup Smart Grouping tugas berdasarkan [deadline], [status], dan [now].
GrupWaktuTugas tentukanGrupWaktuTugas({
  required DateTime deadline,
  required StatusTugas status,
  required DateTime now,
}) {
  if (status == StatusTugas.selesai) {
    return GrupWaktuTugas.selesai;
  }
  if (deadline.isBefore(now)) {
    return GrupWaktuTugas.terlambat;
  }

  final selisihHari = _selisihHariKalender(now, deadline);
  if (selisihHari == 0) {
    return GrupWaktuTugas.hariIni;
  }
  if (selisihHari >= 1 && selisihHari <= 7) {
    return GrupWaktuTugas.mingguIni;
  }
  return GrupWaktuTugas.mendatang;
}

/// Memformat live countdown / keterlambatan tugas secara ringkas dan deterministik.
String formatSisaWaktuTugas({
  required DateTime deadline,
  required StatusTugas status,
  required DateTime now,
}) {
  if (status == StatusTugas.selesai) {
    return 'Selesai';
  }

  if (deadline.isBefore(now)) {
    final diff = now.difference(deadline);
    final totalMenit = math.max(1, (diff.inSeconds / 60).ceil());
    if (totalMenit < 60) {
      return 'Terlambat $totalMenit menit';
    }
    final totalJam = totalMenit ~/ 60;
    if (totalJam < 24) {
      return 'Terlambat $totalJam jam';
    }
    final totalHari = totalJam ~/ 24;
    return 'Terlambat $totalHari hari';
  }

  final diff = deadline.difference(now);
  final sisaMenitCeil = math.max(1, (diff.inSeconds / 60).ceil());
  if (diff.inSeconds < 3600 && sisaMenitCeil < 60) {
    return 'Sisa $sisaMenitCeil menit lagi';
  }

  final selisihHari = _selisihHariKalender(now, deadline);
  if (selisihHari == 0 && diff.inHours < 24) {
    final jam = math.max(1, diff.inHours);
    return 'Sisa $jam jam lagi';
  }

  if (selisihHari == 1) {
    final jamStr = AppFormatters.formatJamPad(deadline.hour, deadline.minute);
    return 'Besok, $jamStr';
  }

  if (selisihHari >= 2 && selisihHari <= 7) {
    return '$selisihHari hari lagi';
  }

  final bulan = _singkatanBulanId[deadline.month - 1];
  final jamStr = AppFormatters.formatJamPad(deadline.hour, deadline.minute);
  return '${deadline.day} $bulan, $jamStr';
}

/// Memformat tanggal + jam deadline ringkas, misal `"18 Jan 2026, 23:59"`.
String formatDeadlineRingkas(DateTime deadline) {
  final bulan = _singkatanBulanId[deadline.month - 1];
  final jamStr = AppFormatters.formatJamPad(deadline.hour, deadline.minute);
  return '${deadline.day} $bulan ${deadline.year}, $jamStr';
}

/// Menghitung progres penyelesaian checklist sub-tugas (`0.0`–`1.0`).
ProgresSubTugas hitungProgresSubTugas(List<SubTugas> items) {
  final total = items.length;
  if (total == 0) {
    return const ProgresSubTugas(selesai: 0, total: 0, rasio: 0.0);
  }
  final selesai = items.where((item) => item.isSelesai).length;
  final rasio = (selesai / total).clamp(0.0, 1.0);
  return ProgresSubTugas(
    selesai: selesai,
    total: total,
    rasio: rasio,
  );
}

/// Menghitung ringkasan jumlah tugas aktif, terlambat, dan selesai.
RingkasanTugas hitungRingkasanTugas(List<Tugas> daftarTugas, DateTime now) {
  var aktif = 0;
  var terlambat = 0;
  var selesai = 0;

  for (final tugas in daftarTugas) {
    if (tugas.status == StatusTugas.selesai) {
      selesai++;
    } else {
      aktif++;
      if (tugas.deadline.isBefore(now)) {
        terlambat++;
      }
    }
  }

  return RingkasanTugas(
    aktif: aktif,
    terlambat: terlambat,
    selesai: selesai,
  );
}

/// Memfilter dan mengurutkan daftar tugas secara deterministik.
///
/// - Pencarian [query] bersifat *case-insensitive* pada `judul`, `deskripsi`, dan `namaMatkul`.
/// - Filter opsional: [status], [matkulId], [hanyaUmum] (`matkulId == null`), dan [prioritas].
/// - Urutan tugas aktif: `deadline` terdekat dulu, lalu `prioritas` lebih tinggi.
/// - Urutan tugas selesai: `completedAt` / `deadline` terbaru dulu.
List<Tugas> filterDanUrutkanTugas(
  List<Tugas> daftarTugas, {
  String query = '',
  StatusTugas? status,
  int? matkulId,
  bool hanyaUmum = false,
  PrioritasTugas? prioritas,
}) {
  final normalizedQuery = query.trim().toLowerCase();

  final filtered = daftarTugas.where((tugas) {
    if (status != null && tugas.status != status) {
      return false;
    }
    if (hanyaUmum) {
      if (tugas.matkulId != null) return false;
    } else if (matkulId != null && tugas.matkulId != matkulId) {
      return false;
    }
    if (prioritas != null && tugas.prioritas != prioritas) {
      return false;
    }
    if (normalizedQuery.isNotEmpty) {
      final matchJudul = tugas.judul.toLowerCase().contains(normalizedQuery);
      final matchDeskripsi =
          tugas.deskripsi.toLowerCase().contains(normalizedQuery);
      final matchMatkul = (tugas.namaMatkul ?? '')
          .toLowerCase()
          .contains(normalizedQuery);
      if (!matchJudul && !matchDeskripsi && !matchMatkul) {
        return false;
      }
    }
    return true;
  }).toList();

  filtered.sort((a, b) {
    final aSelesai = a.status == StatusTugas.selesai;
    final bSelesai = b.status == StatusTugas.selesai;

    if (aSelesai != bSelesai) {
      return aSelesai ? 1 : -1;
    }

    if (!aSelesai) {
      final deadlineCmp = a.deadline.compareTo(b.deadline);
      if (deadlineCmp != 0) return deadlineCmp;

      final prioritasCmp = b.prioritas.bobot.compareTo(a.prioritas.bobot);
      if (prioritasCmp != 0) return prioritasCmp;

      return a.id.compareTo(b.id);
    }

    final aRef = a.completedAt ?? a.deadline;
    final bRef = b.completedAt ?? b.deadline;
    final selesaiCmp = bRef.compareTo(aRef);
    if (selesaiCmp != 0) return selesaiCmp;

    return b.id.compareTo(a.id);
  });

  return filtered;
}

/// Mengelompokkan daftar tugas yang sudah diurutkan ke dalam [GrupWaktuTugas].
Map<GrupWaktuTugas, List<Tugas>> kelompokkanTugasPerGrup(
  List<Tugas> daftarTugas,
  DateTime now,
) {
  final result = <GrupWaktuTugas, List<Tugas>>{
    for (final grup in GrupWaktuTugas.values) grup: <Tugas>[],
  };

  for (final tugas in daftarTugas) {
    final grup = tentukanGrupWaktuTugas(
      deadline: tugas.deadline,
      status: tugas.status,
      now: now,
    );
    result[grup]!.add(tugas);
  }

  return result;
}

/// Menghitung waktu pemicu notifikasi pengingat tugas (`deadline - pengingatMenit`).
/// Mengembalikan `null` jika pengingat mati, tugas sudah selesai, atau pemicu <= [now].
DateTime? hitungWaktuPengingatTugas({
  required DateTime deadline,
  required StatusTugas status,
  required int? pengingatMenit,
  required DateTime now,
}) {
  if (status == StatusTugas.selesai) return null;
  if (pengingatMenit == null || pengingatMenit <= 0) return null;

  final triggerTime = deadline.subtract(Duration(minutes: pengingatMenit));
  if (!triggerTime.isAfter(now)) {
    return null;
  }
  return triggerTime;
}

/// Label singkat opsi pengingat deadline tugas (`Mati`, `1 jam`, `3 jam`, `H-1`, `H-3`).
String formatLabelPengingatTugas(int? pengingatMenit) {
  switch (pengingatMenit) {
    case null:
      return 'Mati';
    case 60:
      return '1 jam';
    case 180:
      return '3 jam';
    case 1440:
      return 'H-1';
    case 4320:
      return 'H-3';
    default:
      if (pengingatMenit >= 1440 && pengingatMenit % 1440 == 0) {
        return 'H-${pengingatMenit ~/ 1440}';
      }
      if (pengingatMenit >= 60 && pengingatMenit % 60 == 0) {
        return '${pengingatMenit ~/ 60} jam';
      }
      return '$pengingatMenit menit';
  }
}

/// Membentuk judul notifikasi pengingat tugas.
String buatJudulNotifikasiTugas({
  required String judulTugas,
  required int pengingatMenit,
}) {
  final prefix = switch (pengingatMenit) {
    60 => '1 jam lagi',
    180 => '3 jam lagi',
    1440 => 'Besok deadline',
    4320 => '3 hari lagi',
    _ => 'Pengingat deadline',
  };
  return '$prefix: ${judulTugas.trim()}';
}

/// Membentuk isi notifikasi pengingat tugas.
String buatIsiNotifikasiTugas({
  required DateTime deadline,
  String? namaMatkul,
}) {
  final waktu = formatDeadlineRingkas(deadline);
  final matkul = namaMatkul?.trim();
  if (matkul != null && matkul.isNotEmpty) {
    return '$matkul • Tenggat $waktu';
  }
  return 'Tenggat $waktu';
}

/// Deadline default untuk form Tambah Tugas: besok pukul 23:59 waktu lokal.
DateTime defaultDeadlineTugas(DateTime now) {
  final besok = DateTime(now.year, now.month, now.day + 1, 23, 59);
  return besok;
}
