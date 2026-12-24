import 'dart:math' as math;

import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/utils/formatters.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_logic.dart';
import 'package:kuliahku/features/jadwal/domain/jadwal_semester_logic.dart';
import 'package:kuliahku/features/tugas/domain/tugas_models.dart';

/// Placeholder nominal ketika mode sensor privasi saldo aktif di Beranda.
const String nominalDisensor = 'Rp ••••••';

/// Kondisi utama untuk Hero Card "Fokus Saat Ini" di halaman Beranda.
enum KondisiFokusJadwal {
  sedangBerlangsung,
  kelasBerikutnya,
  selesaiHariIniAdaBesok,
  tidakAdaJadwal,
}

/// Model immutable hasil evaluasi Hero Card "Fokus Saat Ini".
class FokusJadwalBeranda {
  const FokusJadwalBeranda({
    required this.kondisi,
    this.matkul,
    this.sisaMenit,
    this.menitMenujuMulai,
    this.hariIniAdaKelas = false,
  });

  final KondisiFokusJadwal kondisi;

  /// Mata kuliah yang sedang berlangsung, kelas berikutnya hari ini,
  /// atau kelas pertama besok (sesuai [kondisi]). `null` jika [tidakAdaJadwal].
  final MatkulData? matkul;

  /// Sisa menit menuju selesai (terisi saat [KondisiFokusJadwal.sedangBerlangsung]).
  final int? sisaMenit;

  /// Hitung mundur menit menuju mulai (terisi saat [KondisiFokusJadwal.kelasBerikutnya]).
  final int? menitMenujuMulai;

  /// Menandakan apakah hari ini sebenarnya memiliki jadwal (meski sudah selesai).
  final bool hariIniAdaKelas;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FokusJadwalBeranda &&
        other.kondisi == kondisi &&
        other.matkul == matkul &&
        other.sisaMenit == sisaMenit &&
        other.menitMenujuMulai == menitMenujuMulai &&
        other.hariIniAdaKelas == hariIniAdaKelas;
  }

  @override
  int get hashCode => Object.hash(
        kondisi,
        matkul,
        sisaMenit,
        menitMenujuMulai,
        hariIniAdaKelas,
      );
}

/// Status item kelas pada daftar cuplikan "Jadwal Hari Ini".
enum StatusKelasHariIni {
  sedangBerlangsung,
  akanDatang,
  selesai,
}

/// Ringkasan jumlah mata kuliah dengan status kehadiran waspada atau bahaya.
class RingkasanPeringatanAbsen {
  const RingkasanPeringatanAbsen({
    required this.jumlahBahaya,
    required this.jumlahWaspada,
  });

  final int jumlahBahaya;
  final int jumlahWaspada;

  int get totalPeringatan => jumlahBahaya + jumlahWaspada;

  bool get adaPeringatan => jumlahBahaya > 0 || jumlahWaspada > 0;

  /// Pesan ringkas siap tampil untuk Banner Peringatan Kehadiran.
  String get pesanRingkas {
    if (jumlahBahaya > 0 && jumlahWaspada > 0) {
      return '$jumlahBahaya matkul di bawah syarat UAS & $jumlahWaspada mendekati batas';
    }
    if (jumlahBahaya > 0) {
      return '$jumlahBahaya matkul di bawah syarat minimal kehadiran UAS';
    }
    if (jumlahWaspada > 0) {
      return '$jumlahWaspada matkul mendekati batas absen UAS';
    }
    return '';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RingkasanPeringatanAbsen &&
        other.jumlahBahaya == jumlahBahaya &&
        other.jumlahWaspada == jumlahWaspada;
  }

  @override
  int get hashCode => Object.hash(jumlahBahaya, jumlahWaspada);
}

/// Mengembalikan sapaan personal Bahasa Indonesia berdasarkan jam lokal [now]:
/// - `04:00–10:59` -> `"Selamat pagi"`
/// - `11:00–14:59` -> `"Selamat siang"`
/// - `15:00–17:59` -> `"Selamat sore"`
/// - `18:00–03:59` -> `"Selamat malam"`
String sapaanBerdasarkanJam(DateTime now) {
  final hour = now.hour;
  if (hour >= 4 && hour <= 10) {
    return 'Selamat pagi';
  }
  if (hour >= 11 && hour <= 14) {
    return 'Selamat siang';
  }
  if (hour >= 15 && hour <= 17) {
    return 'Selamat sore';
  }
  return 'Selamat malam';
}

/// Mengembalikan nama tampilan untuk sapaan Beranda dengan fallback `"Mahasiswa"`.
String formatNamaSapaan(String nama) {
  final trimmed = nama.trim();
  return trimmed.isEmpty ? 'Mahasiswa' : trimmed;
}

/// Mengonversi hari ini (`1=Senin..7=Minggu`) ke angka hari besok (`1..7`).
int hariBesokDari(int hariIni) => (hariIni % 7) + 1;

DateTime _waktuHariIni(DateTime now, String hhmm) {
  final totalMenit = parseJamKeMenit(hhmm);
  return DateTime(
    now.year,
    now.month,
    now.day,
    totalMenit ~/ 60,
    totalMenit % 60,
  );
}

List<MatkulData> _urutkanMatkulByJamMulai(List<MatkulData> daftar) {
  final sorted = List<MatkulData>.of(daftar);
  sorted.sort((a, b) {
    final cmp =
        parseJamKeMenit(a.jamMulai).compareTo(parseJamKeMenit(b.jamMulai));
    if (cmp != 0) return cmp;
    return a.id.compareTo(b.id);
  });
  return sorted;
}

/// Menentukan satu kondisi hero paling relevan untuk Beranda berdasarkan
/// [jadwalHariIni], [jadwalBesok], dan waktu lokal [now].
///
/// Batas waktu mengikuti aturan modul Jadwal (`hitungStatusKelasLive`):
/// `jamMulai` inklusif (`now >= jamMulai`) dan `jamSelesai` eksklusif (`now < jamSelesai`).
FokusJadwalBeranda tentukanFokusJadwalBeranda({
  required List<MatkulData> jadwalHariIni,
  required List<MatkulData> jadwalBesok,
  required DateTime now,
}) {
  final sortedHariIni = _urutkanMatkulByJamMulai(jadwalHariIni);
  final sortedBesok = _urutkanMatkulByJamMulai(jadwalBesok);
  final hariIniAdaKelas = sortedHariIni.isNotEmpty;

  // 1. Cek apakah ada kelas yang sedang berlangsung saat ini.
  for (final matkul in sortedHariIni) {
    final mulai = _waktuHariIni(now, matkul.jamMulai);
    final selesai = _waktuHariIni(now, matkul.jamSelesai);
    if (!now.isBefore(mulai) && now.isBefore(selesai)) {
      final diffMillis = selesai.difference(now).inMilliseconds;
      final sisaMenit =
          math.max(1, (diffMillis / Duration.millisecondsPerMinute).ceil());
      return FokusJadwalBeranda(
        kondisi: KondisiFokusJadwal.sedangBerlangsung,
        matkul: matkul,
        sisaMenit: sisaMenit,
        hariIniAdaKelas: true,
      );
    }
  }

  // 2. Cek apakah masih ada kelas berikutnya hari ini setelah `now`.
  for (final matkul in sortedHariIni) {
    final mulai = _waktuHariIni(now, matkul.jamMulai);
    if (now.isBefore(mulai)) {
      final diffMillis = mulai.difference(now).inMilliseconds;
      final menitMenujuMulai =
          math.max(1, (diffMillis / Duration.millisecondsPerMinute).ceil());
      return FokusJadwalBeranda(
        kondisi: KondisiFokusJadwal.kelasBerikutnya,
        matkul: matkul,
        menitMenujuMulai: menitMenujuMulai,
        hariIniAdaKelas: true,
      );
    }
  }

  // 3. Semua kelas hari ini selesai (atau hari ini kosong), cek besok.
  if (sortedBesok.isNotEmpty) {
    return FokusJadwalBeranda(
      kondisi: KondisiFokusJadwal.selesaiHariIniAdaBesok,
      matkul: sortedBesok.first,
      hariIniAdaKelas: hariIniAdaKelas,
    );
  }

  // 4. Hari ini dan besok tidak ada jadwal yang tersisa.
  return FokusJadwalBeranda(
    kondisi: KondisiFokusJadwal.tidakAdaJadwal,
    hariIniAdaKelas: hariIniAdaKelas,
  );
}

/// Menentukan status visual satu kelas hari ini (live / akan datang / selesai).
StatusKelasHariIni tentukanStatusKelasHariIni({
  required String jamMulai,
  required String jamSelesai,
  required DateTime now,
}) {
  final mulai = _waktuHariIni(now, jamMulai);
  final selesai = _waktuHariIni(now, jamSelesai);

  if (!now.isBefore(mulai) && now.isBefore(selesai)) {
    return StatusKelasHariIni.sedangBerlangsung;
  }
  if (now.isBefore(mulai)) {
    return StatusKelasHariIni.akanDatang;
  }
  return StatusKelasHariIni.selesai;
}

/// Memilih maksimal [limit] tugas paling mendesak dari [daftarTugas]:
/// - Hanya menyertakan tugas aktif (`status != StatusTugas.selesai`).
/// - Urut berdasarkan `deadline` paling awal (otomatis mendahulukan yang
///   terlambat & paling dekat), lalu `prioritas` lebih tinggi (`tinggi > sedang > rendah`),
///   lalu `id` ascending sebagai tie-breaker deterministik.
List<Tugas> pilihTugasMendesak({
  required List<Tugas> daftarTugas,
  required DateTime now,
  int limit = 3,
}) {
  if (limit <= 0) return const <Tugas>[];

  final aktif = daftarTugas
      .where((tugas) => tugas.status != StatusTugas.selesai)
      .toList();

  aktif.sort((a, b) {
    final deadlineCmp = a.deadline.compareTo(b.deadline);
    if (deadlineCmp != 0) return deadlineCmp;

    final prioritasCmp = b.prioritas.bobot.compareTo(a.prioritas.bobot);
    if (prioritasCmp != 0) return prioritasCmp;

    return a.id.compareTo(b.id);
  });

  if (aktif.length <= limit) {
    return List<Tugas>.unmodifiable(aktif);
  }
  return List<Tugas>.unmodifiable(aktif.take(limit));
}

/// Menghitung jumlah mata kuliah berstatus kehadiran `bahaya` dan `waspada`
/// pada semester aktif menggunakan aturan existing dari Modul Jadwal.
RingkasanPeringatanAbsen hitungPeringatanAbsen(
  List<MatkulData> daftarMatkulSemesterAktif,
) {
  var jumlahBahaya = 0;
  var jumlahWaspada = 0;

  for (final matkul in daftarMatkulSemesterAktif) {
    final ringkasan = hitungRingkasanAbsensi(
      totalPertemuan: matkul.totalPertemuan,
      minKehadiranPersen: matkul.minKehadiranPersen,
      hadir: matkul.hadir,
      izin: matkul.izin,
      sakit: matkul.sakit,
      alpa: matkul.alpa,
    );
    switch (ringkasan.status) {
      case StatusKehadiran.bahaya:
        jumlahBahaya++;
      case StatusKehadiran.waspada:
        jumlahWaspada++;
      case StatusKehadiran.aman:
        break;
    }
  }

  return RingkasanPeringatanAbsen(
    jumlahBahaya: jumlahBahaya,
    jumlahWaspada: jumlahWaspada,
  );
}

/// Memformat durasi menit secara ringkas dalam Bahasa Indonesia,
/// contoh: `80` -> `"1 jam 20 menit"`, `60` -> `"1 jam"`, `25` -> `"25 menit"`.
String formatDurasiMenit(int totalMenit) {
  final safeMenit = math.max(0, totalMenit);
  final jam = safeMenit ~/ 60;
  final menit = safeMenit % 60;

  if (jam > 0 && menit > 0) {
    return '$jam jam $menit menit';
  }
  if (jam > 0) {
    return '$jam jam';
  }
  return '$menit menit';
}

/// Memformat hitung mundur durasi menit, contoh `"1 jam 20 menit lagi"`, `"25 menit lagi"`.
String formatDurasiMenitLagi(int totalMenit) {
  return '${formatDurasiMenit(totalMenit)} lagi';
}

/// Memformat nominal Rupiah untuk kartu Keuangan Beranda dengan dukungan mode sensor.
String formatRupiahBeranda(
  int amount, {
  required bool sembunyikan,
}) {
  if (sembunyikan) {
    return nominalDisensor;
  }
  return AppFormatters.formatRupiah(amount);
}
