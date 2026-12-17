import 'package:material_ui/material_ui.dart';

/// Warna khusus modul Keuangan.
abstract final class KeuanganWarna {
  static Color masuk(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF4ADE80)
        : const Color(0xFF15803D);
  }

  static Color keluar(BuildContext context) {
    return Theme.of(context).colorScheme.error;
  }

  static const Color peringatan = Color(0xFFD97706);

  /// Warna tetap per kategori agar konsisten antar bulan pada grafik.
  static const Map<String, Color> _kategori = {
    'Makan': Color(0xFFD97706),
    'Transport': Color(0xFF1D4ED8),
    'Kos': Color(0xFF7C3AED),
    'Pendidikan': Color(0xFF0F766E),
    'Hiburan': Color(0xFFBE185D),
    'Belanja': Color(0xFF15803D),
    'Lainnya': Color(0xFF64748B),
  };

  static Color untukKategori(String kategori) {
    return _kategori[kategori] ?? const Color(0xFF64748B);
  }
}
