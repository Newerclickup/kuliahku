import 'package:intl/intl.dart';
import 'package:kuliahku/core/constants/app_constants.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_exceptions.dart';

/// Singkatan nama hari Senin (indeks 0 / hari 1) s.d. Minggu (indeks 6 / hari 7).
const List<String> singkatanHariJadwal = [
  'Sen',
  'Sel',
  'Rab',
  'Kam',
  'Jum',
  'Sab',
  'Min',
];

final RegExp _jamPattern = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');

/// Mengonversi string jam 24 jam zero-padded "HH:mm" menjadi total menit sejak 00:00.
/// Melempar [JadwalValidationException] jika format tidak valid.
int parseJamKeMenit(String hhmm) {
  final match = _jamPattern.firstMatch(hhmm);
  if (match == null) {
    throw const JadwalValidationException(
      'Format jam harus 24 jam HH:mm (contoh: 08:00).',
    );
  }
  final jam = int.parse(match.group(1)!);
  final menit = int.parse(match.group(2)!);
  return jam * 60 + menit;
}

/// Memvalidasi input mata kuliah dan memastikan `jamSelesai > jamMulai`.
/// Mengembalikan nama yang sudah di-trim.
String validasiInputMatkul({
  required String nama,
  required int hari,
  required String jamMulai,
  required String jamSelesai,
}) {
  final trimmedNama = nama.trim();
  if (trimmedNama.isEmpty) {
    throw const JadwalValidationException('Nama mata kuliah wajib diisi.');
  }
  if (hari < 1 || hari > 7) {
    throw const JadwalValidationException(
      'Hari kuliah harus di antara Senin sampai Minggu.',
    );
  }

  final mulaiMenit = parseJamKeMenit(jamMulai);
  final selesaiMenit = parseJamKeMenit(jamSelesai);
  if (selesaiMenit <= mulaiMenit) {
    throw const JadwalValidationException(
      'Jam selesai harus lebih besar dari jam mulai.',
    );
  }

  return trimmedNama;
}

/// Aturan bentrok interval:
/// Bentrok jika `mulaiBaru < selesaiLama && selesaiBaru > mulaiLama`.
/// Bersinggungan tepat di batas waktu (`selesaiLama == mulaiBaru` atau
/// `selesaiBaru == mulaiLama`) diperbolehkan.
bool isIntervalBentrok({
  required int mulaiBaru,
  required int selesaiBaru,
  required int mulaiLama,
  required int selesaiLama,
}) {
  return mulaiBaru < selesaiLama && selesaiBaru > mulaiLama;
}

/// Mencari mata kuliah pertama pada daftar yang bentrok dengan rentang waktu baru.
/// Saat edit, sertakan [excludeId] agar tidak bentrok dengan dirinya sendiri.
MatkulData? cariMatkulBentrok({
  required List<MatkulData> jadwalExisting,
  required String jamMulaiBaru,
  required String jamSelesaiBaru,
  int? excludeId,
}) {
  final mulaiBaru = parseJamKeMenit(jamMulaiBaru);
  final selesaiBaru = parseJamKeMenit(jamSelesaiBaru);

  for (final matkul in jadwalExisting) {
    if (excludeId != null && matkul.id == excludeId) {
      continue;
    }
    final mulaiLama = parseJamKeMenit(matkul.jamMulai);
    final selesaiLama = parseJamKeMenit(matkul.jamSelesai);
    if (isIntervalBentrok(
      mulaiBaru: mulaiBaru,
      selesaiBaru: selesaiBaru,
      mulaiLama: mulaiLama,
      selesaiLama: selesaiLama,
    )) {
      return matkul;
    }
  }
  return null;
}

/// Mengembalikan hari aktif default (1=Senin..7=Minggu) sesuai `now.weekday`.
int getDefaultHari(DateTime now) => now.weekday;

/// Mengembalikan 7 tanggal penuh (Senin s.d. Minggu) pada minggu berjalan yang memuat [now].
/// Awal minggu selalu Senin; jika [now] adalah hari Minggu, tetap mengacu pada
/// Senin–Minggu minggu tersebut.
List<DateTime> getWeekDates(DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final monday = today.subtract(Duration(days: now.weekday - DateTime.monday));

  return List<DateTime>.generate(
    7,
    (index) => DateTime(monday.year, monday.month, monday.day + index),
  );
}

/// Menghitung waktu pemicu notifikasi pengingat berikutnya (selalu di masa depan).
/// - Jika [pengingatMenit] `null` atau `<= 0`, mengembalikan `null`.
/// - Mendukung lintas tengah malam (midnight rollover) untuk rentang hari 1..7.
/// - Jika waktu target pada minggu berjalan `<= now`, otomatis digeser ke minggu depan.
DateTime? hitungJadwalPengingat({
  required int hari,
  required String jamMulai,
  required int? pengingatMenit,
  required DateTime now,
}) {
  if (pengingatMenit == null || pengingatMenit <= 0) {
    return null;
  }
  if (hari < 1 || hari > 7) {
    throw const JadwalValidationException(
      'Hari kuliah harus di antara Senin sampai Minggu.',
    );
  }

  var targetMenit = parseJamKeMenit(jamMulai) - pengingatMenit;
  var targetHari = hari;

  while (targetMenit < 0) {
    targetMenit += 24 * 60;
    targetHari = targetHari == DateTime.monday
        ? DateTime.sunday
        : targetHari - 1;
  }

  final targetJam = targetMenit ~/ 60;
  final targetMnt = targetMenit % 60;

  final weekDates = getWeekDates(now);
  final baseDate = weekDates[targetHari - 1];
  final candidate = DateTime(
    baseDate.year,
    baseDate.month,
    baseDate.day,
    targetJam,
    targetMnt,
  );

  if (!candidate.isAfter(now)) {
    return DateTime(
      candidate.year,
      candidate.month,
      candidate.day + 7,
      targetJam,
      targetMnt,
    );
  }

  return candidate;
}

/// Membentuk judul notifikasi pengingat jadwal kuliah.
String buatJudulNotifikasiJadwal({
  required String namaMatkul,
  required int pengingatMenit,
}) {
  return '$pengingatMenit menit lagi: $namaMatkul';
}

/// Membentuk isi notifikasi pengingat jadwal kuliah.
String buatIsiNotifikasiJadwal({
  required String jamMulai,
  required String jamSelesai,
  String? ruangan,
}) {
  final normalizedRuangan = normalizeOptionalText(ruangan);
  if (normalizedRuangan != null) {
    return 'Mulai $jamMulai • $normalizedRuangan';
  }
  return 'Mulai $jamMulai – $jamSelesai';
}

/// Memformat tanggal untuk sub-header jadwal dalam locale `id_ID`,
/// contoh: "Rabu, 9 Desember".
String formatHariTanggalJadwal(DateTime date) {
  return DateFormat('EEEE, d MMMM', AppConstants.localeId).format(date);
}

/// Membersihkan teks opsional: mengembalikan `null` jika kosong setelah trim.
String? normalizeOptionalText(String? value) {
  if (value == null) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}
