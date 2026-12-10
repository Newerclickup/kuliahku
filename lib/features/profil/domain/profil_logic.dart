import 'package:material_ui/material_ui.dart';

/// Warna default avatar profil mahasiswa (Biru Indigo).
const int defaultAvatarColorArgb = 0xFF1D4ED8;

/// Palet 8 warna preset untuk avatar profil mahasiswa.
const List<Color> profilAvatarColorPalette = [
  Color(0xFF1D4ED8), // Biru
  Color(0xFF0F766E), // Teal
  Color(0xFF15803D), // Hijau
  Color(0xFFD97706), // Amber
  Color(0xFFDC2626), // Merah
  Color(0xFF7C3AED), // Ungu
  Color(0xFF4338CA), // Indigo
  Color(0xFFBE185D), // Rose
];

/// Model immutable identitas lokal mahasiswa.
class ProfilMahasiswa {
  const ProfilMahasiswa({
    this.nama = '',
    this.prodi = '',
    this.kampus = '',
    this.nim = '',
    this.avatarColorValue = defaultAvatarColorArgb,
  });

  final String nama;
  final String prodi;
  final String kampus;
  final String nim;
  final int avatarColorValue;

  ProfilMahasiswa copyWith({
    String? nama,
    String? prodi,
    String? kampus,
    String? nim,
    int? avatarColorValue,
  }) {
    return ProfilMahasiswa(
      nama: nama ?? this.nama,
      prodi: prodi ?? this.prodi,
      kampus: kampus ?? this.kampus,
      nim: nim ?? this.nim,
      avatarColorValue: avatarColorValue ?? this.avatarColorValue,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProfilMahasiswa &&
        other.nama == nama &&
        other.prodi == prodi &&
        other.kampus == kampus &&
        other.nim == nim &&
        other.avatarColorValue == avatarColorValue;
  }

  @override
  int get hashCode =>
      Object.hash(nama, prodi, kampus, nim, avatarColorValue);
}

/// Mengambil inisial nama untuk ditampilkan pada avatar lingkaran.
/// - Kosong / spasi saja -> `""` (UI menampilkan ikon `Icons.person`).
/// - 1 kata -> 1 huruf pertama kapital (misal `"Kahlil"` -> `"K"`).
/// - >= 2 kata -> huruf pertama kata pertama & kedua kapital (`"Kahlil Gibran"` -> `"KG"`).
String ambilInisialNama(String nama) {
  final parts = nama
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '';
  if (parts.length == 1) {
    return parts.first[0].toUpperCase();
  }
  return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
}

/// Parsing nilai `theme_mode` dari `app_settings` ke [ThemeMode] (fallback `ThemeMode.system`).
ThemeMode parseThemeMode(String? raw) {
  switch (raw?.trim().toLowerCase()) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    case 'system':
    default:
      return ThemeMode.system;
  }
}

/// Serialisasi [ThemeMode] ke string untuk disimpan pada `app_settings`.
String themeModeToString(ThemeMode mode) {
  switch (mode) {
    case ThemeMode.light:
      return 'light';
    case ThemeMode.dark:
      return 'dark';
    case ThemeMode.system:
      return 'system';
  }
}

/// Parsing nilai `default_reminder_menit` dari `app_settings`.
/// Nilai valid: `null` (`'none'`), `15`, `30`, `60`. Fallback: `30`.
int? parseDefaultReminder(String? raw) {
  if (raw == null) return 30;
  final normalized = raw.trim().toLowerCase();
  if (normalized == 'none') return null;
  final parsed = int.tryParse(normalized);
  if (parsed == 15 || parsed == 30 || parsed == 60) {
    return parsed;
  }
  return 30;
}

/// Serialisasi default pengingat (`null`, `15`, `30`, `60`) ke string `app_settings`.
String defaultReminderToString(int? menit) {
  if (menit == null) return 'none';
  if (menit == 15 || menit == 30 || menit == 60) {
    return '$menit';
  }
  return '30';
}
