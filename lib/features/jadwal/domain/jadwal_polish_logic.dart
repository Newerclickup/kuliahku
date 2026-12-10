import 'package:kuliahku/features/jadwal/application/jadwal_logic.dart';

/// Jenis status live untuk sebuah kelas pada hari ini.
enum StatusKelasLiveType {
  sedangBerlangsung,
  segeraDimulai,
}

/// Hasil evaluasi status live suatu kelas.
class StatusKelasLive {
  const StatusKelasLive({
    required this.type,
    required this.label,
    this.menitMenujuMulai,
  });

  final StatusKelasLiveType type;
  final String label;
  final int? menitMenujuMulai;
}

/// Membandingkan dua tanggal berdasarkan tanggal kalender lengkap (`year`, `month`, `day`).
bool isSameCalendarDate(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

/// Menghitung status kelas secara live berdasarkan tanggal & waktu lokal [now].
/// - Jika [!isSelectedDateToday], mengembalikan `null`.
/// - Tepat di `jamMulai` inklusif (`now >= jamMulai`) dan tepat di `jamSelesai`
///   eksklusif (`now < jamSelesai`) -> `sedangBerlangsung` ("Sedang berlangsung").
/// - Jika `now < jamMulai`, selisih detik dibulatkan ke atas (`ceil`) menjadi menit.
///   Jika `1 <= menit <= 60` -> `segeraDimulai` ("Mulai $menit menit lagi").
/// - Selain itu (lebih dari 60 menit sebelum mulai atau sudah selesai) -> `null`.
StatusKelasLive? hitungStatusKelasLive({
  required String jamMulai,
  required String jamSelesai,
  required bool isSelectedDateToday,
  required DateTime now,
}) {
  if (!isSelectedDateToday) {
    return null;
  }

  final mulaiMenit = parseJamKeMenit(jamMulai);
  final selesaiMenit = parseJamKeMenit(jamSelesai);

  final waktuMulai = DateTime(
    now.year,
    now.month,
    now.day,
    mulaiMenit ~/ 60,
    mulaiMenit % 60,
  );
  final waktuSelesai = DateTime(
    now.year,
    now.month,
    now.day,
    selesaiMenit ~/ 60,
    selesaiMenit % 60,
  );

  // Tepat di jamMulai inklusif, tepat di jamSelesai eksklusif.
  if (!now.isBefore(waktuMulai) && now.isBefore(waktuSelesai)) {
    return const StatusKelasLive(
      type: StatusKelasLiveType.sedangBerlangsung,
      label: 'Sedang berlangsung',
    );
  }

  if (now.isBefore(waktuMulai)) {
    final diffMillis = waktuMulai.difference(now).inMilliseconds;
    final menit = (diffMillis / Duration.millisecondsPerMinute).ceil();
    if (menit >= 1 && menit <= 60) {
      return StatusKelasLive(
        type: StatusKelasLiveType.segeraDimulai,
        label: 'Mulai $menit menit lagi',
        menitMenujuMulai: menit,
      );
    }
  }

  return null;
}

/// Menghitung label jeda antara `jamSelesaiSebelumnya` dan `jamMulaiBerikutnya`.
/// - Jika selisih `< 0` (tumpang tindih), mengembalikan `null`.
/// - Jika `0`, mengembalikan `"Langsung lanjut"`.
/// - Jika `> 0`, memformat dalam Bahasa Indonesia:
///   `"Jeda X jam Y menit"`, `"Jeda X jam"`, atau `"Jeda Y menit"`.
String? hitungJedaAntarKelas({
  required String jamSelesaiSebelumnya,
  required String jamMulaiBerikutnya,
}) {
  final selesaiMenit = parseJamKeMenit(jamSelesaiSebelumnya);
  final mulaiMenit = parseJamKeMenit(jamMulaiBerikutnya);
  final selisih = mulaiMenit - selesaiMenit;

  if (selisih < 0) {
    return null;
  }
  if (selisih == 0) {
    return 'Langsung lanjut';
  }

  final jam = selisih ~/ 60;
  final menit = selisih % 60;

  if (jam > 0 && menit > 0) {
    return 'Jeda $jam jam $menit menit';
  }
  if (jam > 0) {
    return 'Jeda $jam jam';
  }
  return 'Jeda $menit menit';
}
