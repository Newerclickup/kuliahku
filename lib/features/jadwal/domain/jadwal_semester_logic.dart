import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_exceptions.dart';

/// Status kelayakan mengikuti UAS berdasarkan sisa jatah tidak hadir.
enum StatusKehadiran {
  aman,
  waspada,
  bahaya,
}

/// Hasil perhitungan ringkasan kehadiran & jatah absen satu mata kuliah.
class RingkasanAbsensi {
  const RingkasanAbsensi({
    required this.totalPertemuan,
    required this.minKehadiranPersen,
    required this.hadir,
    required this.izin,
    required this.sakit,
    required this.alpa,
    required this.totalTidakHadir,
    required this.totalTercatat,
    required this.minHadirWajib,
    required this.maksTidakHadir,
    required this.sisaJatahAbsen,
    required this.persentaseHadir,
    required this.status,
  });

  final int totalPertemuan;
  final int minKehadiranPersen;
  final int hadir;
  final int izin;
  final int sakit;
  final int alpa;
  final int totalTidakHadir;
  final int totalTercatat;
  final int minHadirWajib;
  final int maksTidakHadir;
  final int sisaJatahAbsen;
  final double persentaseHadir;
  final StatusKehadiran status;

  String get pesanStatus {
    switch (status) {
      case StatusKehadiran.aman:
        return 'Aman ikut UAS • Sisa jatah tidak hadir: $sisaJatahAbsen kali';
      case StatusKehadiran.waspada:
        if (sisaJatahAbsen == 1) {
          return 'Hati-hati • Sisa jatah tidak hadir tinggal 1 kali';
        }
        return 'Batas maksimal • Tidak boleh absen lagi agar tetap ≥ $minKehadiranPersen%';
      case StatusKehadiran.bahaya:
        return 'Di bawah syarat UAS ($minKehadiranPersen%) • Melebihi batas tidak hadir';
    }
  }
}

/// Ringkasan jumlah mata kuliah dan total SKS pada satu semester.
class RingkasanSemester {
  const RingkasanSemester({
    required this.totalMatkul,
    required this.totalSks,
  });

  final int totalMatkul;
  final int totalSks;
}

/// Menghitung ringkasan absensi dan status kelayakan UAS.
/// Hanya status **Hadir** yang memenuhi persentase minimal; Izin, Sakit, dan Alpa
/// dicatat terpisah tetapi sama-sama dihitung sebagai tidak hadir.
RingkasanAbsensi hitungRingkasanAbsensi({
  required int totalPertemuan,
  required int minKehadiranPersen,
  required int hadir,
  required int izin,
  required int sakit,
  required int alpa,
}) {
  final totalTidakHadir = izin + sakit + alpa;
  final totalTercatat = hadir + totalTidakHadir;
  final minHadirWajib = ((totalPertemuan * minKehadiranPersen) / 100).ceil();
  final rawMaksTidakHadir = totalPertemuan - minHadirWajib;
  final maksTidakHadir = rawMaksTidakHadir < 0 ? 0 : rawMaksTidakHadir;
  final sisaJatahAbsen = maksTidakHadir - totalTidakHadir;
  final persentaseHadir =
      totalPertemuan > 0 ? (hadir / totalPertemuan) * 100 : 0.0;

  final StatusKehadiran status;
  if (sisaJatahAbsen < 0) {
    status = StatusKehadiran.bahaya;
  } else if (sisaJatahAbsen == 0 || sisaJatahAbsen == 1) {
    status = StatusKehadiran.waspada;
  } else {
    status = StatusKehadiran.aman;
  }

  return RingkasanAbsensi(
    totalPertemuan: totalPertemuan,
    minKehadiranPersen: minKehadiranPersen,
    hadir: hadir,
    izin: izin,
    sakit: sakit,
    alpa: alpa,
    totalTidakHadir: totalTidakHadir,
    totalTercatat: totalTercatat,
    minHadirWajib: minHadirWajib,
    maksTidakHadir: maksTidakHadir,
    sisaJatahAbsen: sisaJatahAbsen,
    persentaseHadir: persentaseHadir,
    status: status,
  );
}

/// Menghitung total mata kuliah dan total SKS pada semester aktif.
RingkasanSemester hitungRingkasanSemester(List<MatkulData> matkulSemesterAktif) {
  var totalSks = 0;
  for (final matkul in matkulSemesterAktif) {
    totalSks += matkul.sks;
  }
  return RingkasanSemester(
    totalMatkul: matkulSemesterAktif.length,
    totalSks: totalSks,
  );
}

/// Memvalidasi parameter akademik mata kuliah (Semester 1–14, SKS 1–6,
/// Total Pertemuan 1–32, Min. Kehadiran 1–100%).
void validasiParameterAkademik({
  required int semester,
  required int sks,
  required int totalPertemuan,
  required int minKehadiranPersen,
}) {
  if (semester < 1 || semester > 14) {
    throw const JadwalValidationException(
      'Semester harus di antara 1 sampai 14.',
    );
  }
  if (sks < 1 || sks > 6) {
    throw const JadwalValidationException(
      'SKS harus di antara 1 sampai 6.',
    );
  }
  if (totalPertemuan < 1 || totalPertemuan > 32) {
    throw const JadwalValidationException(
      'Total pertemuan harus di antara 1 sampai 32.',
    );
  }
  if (minKehadiranPersen < 1 || minKehadiranPersen > 100) {
    throw const JadwalValidationException(
      'Minimal kehadiran harus di antara 1% sampai 100%.',
    );
  }
}

/// Memvalidasi perubahan counter absensi agar tiap counter >= 0 dan
/// `totalTercatat <= totalPertemuan`.
void validasiCounterAbsensi({
  required int totalPertemuan,
  required int hadir,
  required int izin,
  required int sakit,
  required int alpa,
}) {
  if (hadir < 0 || izin < 0 || sakit < 0 || alpa < 0) {
    throw const JadwalValidationException(
      'Jumlah kehadiran tidak boleh bernilai negatif.',
    );
  }
  final totalTercatat = hadir + izin + sakit + alpa;
  if (totalTercatat > totalPertemuan) {
    throw JadwalValidationException(
      'Total pertemuan tercatat ($totalTercatat) tidak boleh melebihi total pertemuan ($totalPertemuan).',
    );
  }
}
