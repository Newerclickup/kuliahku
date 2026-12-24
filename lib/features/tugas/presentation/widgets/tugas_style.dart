import 'package:kuliahku/features/tugas/domain/tugas_models.dart';
import 'package:material_ui/material_ui.dart';

/// Warna semantik untuk chip prioritas yang tetap kontras di Light & Dark Mode.
({Color bg, Color fg}) warnaPrioritasTugas(
  PrioritasTugas prioritas,
  ColorScheme colorScheme,
  Brightness brightness,
) {
  final isDark = brightness == Brightness.dark;
  switch (prioritas) {
    case PrioritasTugas.rendah:
      final accent =
          isDark ? const Color(0xFF4ADE80) : const Color(0xFF15803D);
      return (
        bg: Color.alphaBlend(
          accent.withValues(alpha: isDark ? 0.22 : 0.13),
          colorScheme.surface,
        ),
        fg: accent,
      );
    case PrioritasTugas.sedang:
      final accent =
          isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);
      return (
        bg: Color.alphaBlend(
          accent.withValues(alpha: isDark ? 0.22 : 0.14),
          colorScheme.surface,
        ),
        fg: accent,
      );
    case PrioritasTugas.tinggi:
      return (
        bg: colorScheme.errorContainer,
        fg: colorScheme.onErrorContainer,
      );
  }
}

/// Warna semantik & ikon untuk 3 status progres tugas.
({Color bg, Color fg, IconData icon}) styleStatusTugas(
  StatusTugas status,
  ColorScheme colorScheme,
  Brightness brightness,
) {
  final isDark = brightness == Brightness.dark;
  switch (status) {
    case StatusTugas.belumMulai:
      return (
        bg: colorScheme.surfaceContainerHighest,
        fg: colorScheme.onSurfaceVariant,
        icon: Icons.radio_button_unchecked,
      );
    case StatusTugas.dikerjakan:
      return (
        bg: colorScheme.primaryContainer,
        fg: colorScheme.onPrimaryContainer,
        icon: Icons.timelapse_rounded,
      );
    case StatusTugas.selesai:
      final accent =
          isDark ? const Color(0xFF4ADE80) : const Color(0xFF15803D);
      return (
        bg: Color.alphaBlend(
          accent.withValues(alpha: isDark ? 0.24 : 0.14),
          colorScheme.surface,
        ),
        fg: accent,
        icon: Icons.check_circle_outline,
      );
  }
}

/// Ikon untuk masing-masing jenis tugas.
IconData iconJenisTugas(JenisTugas jenis) {
  switch (jenis) {
    case JenisTugas.tugas:
      return Icons.assignment_outlined;
    case JenisTugas.praktikum:
      return Icons.science_outlined;
    case JenisTugas.proyek:
      return Icons.workspaces_outlined;
    case JenisTugas.ujian:
      return Icons.quiz_outlined;
  }
}
