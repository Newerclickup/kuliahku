import 'package:intl/intl.dart';
import 'package:kuliahku/core/constants/app_constants.dart';

/// Utilitas pemformatan mata uang Rupiah, tanggal, dan waktu untuk locale id_ID.
abstract final class AppFormatters {
  static final NumberFormat _rupiahFormatter = NumberFormat.currency(
    locale: AppConstants.localeId,
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  /// Memformat bilangan bulat ke format Rupiah, contoh: 15000 -> "Rp 15.000".
  static String formatRupiah(int amount) {
    return _rupiahFormatter.format(amount);
  }

  /// Contoh: "Senin, 9 Desember 2026".
  static String formatTanggalLengkap(DateTime date) {
    return DateFormat('EEEE, d MMMM y', AppConstants.localeId).format(date);
  }

  /// Contoh: "9 Des 2026".
  static String formatTanggalSingkat(DateTime date) {
    return DateFormat('d MMM y', AppConstants.localeId).format(date);
  }

  /// Contoh: "14:30".
  static String formatWaktu(DateTime date) {
    return DateFormat('HH:mm', AppConstants.localeId).format(date);
  }

  /// Contoh: "Desember 2026".
  static String formatBulanTahun(DateTime date) {
    return DateFormat('MMMM y', AppConstants.localeId).format(date);
  }

  /// Format kunci bulan "YYYY-MM" untuk tabel `budget`.
  static String formatBulanKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$year-$month';
  }

  /// Format jam 2 digit zero-padded "HH:mm" untuk kolom `jamMulai` & `jamSelesai`.
  static String formatJamPad(int hour, int minute) {
    assert(hour >= 0 && hour <= 23, 'Jam harus di antara 0..23');
    assert(minute >= 0 && minute <= 59, 'Menit harus di antara 0..59');
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }
}
