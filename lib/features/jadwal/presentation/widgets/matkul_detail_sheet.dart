import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/constants/app_constants.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_providers.dart';
import 'package:kuliahku/features/jadwal/domain/jadwal_semester_logic.dart';
import 'package:material_ui/material_ui.dart';

/// Warna semantik untuk status kehadiran yang tetap kontras di Light & Dark Mode.
({Color bg, Color fg, Color bar}) warnaStatusKehadiran(
  StatusKehadiran status,
  ColorScheme colorScheme,
  Brightness brightness,
) {
  final isDark = brightness == Brightness.dark;
  switch (status) {
    case StatusKehadiran.aman:
      final accent =
          isDark ? const Color(0xFF4ADE80) : const Color(0xFF15803D);
      return (
        bg: Color.alphaBlend(
          accent.withValues(alpha: isDark ? 0.22 : 0.14),
          colorScheme.surface,
        ),
        fg: accent,
        bar: accent,
      );
    case StatusKehadiran.waspada:
      final accent =
          isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);
      return (
        bg: Color.alphaBlend(
          accent.withValues(alpha: isDark ? 0.22 : 0.15),
          colorScheme.surface,
        ),
        fg: accent,
        bar: accent,
      );
    case StatusKehadiran.bahaya:
      return (
        bg: colorScheme.errorContainer,
        fg: colorScheme.onErrorContainer,
        bar: colorScheme.error,
      );
  }
}

/// BottomSheet Detail Mata Kuliah & Pelacak Kehadiran / Jatah Absen.
class MatkulDetailSheet extends ConsumerWidget {
  const MatkulDetailSheet({
    super.key,
    required this.initialMatkul,
    required this.onEdit,
  });

  final MatkulData initialMatkul;
  final ValueChanged<MatkulData> onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final allMatkul = ref.watch(allMatkulProvider).asData?.value;
    final matkul = allMatkul?.cast<MatkulData?>().firstWhere(
              (m) => m?.id == initialMatkul.id,
              orElse: () => null,
            ) ??
        initialMatkul;

    final ringkasan = hitungRingkasanAbsensi(
      totalPertemuan: matkul.totalPertemuan,
      minKehadiranPersen: matkul.minKehadiranPersen,
      hadir: matkul.hadir,
      izin: matkul.izin,
      sakit: matkul.sakit,
      alpa: matkul.alpa,
    );
    final statusColors = warnaStatusKehadiran(
      ringkasan.status,
      colorScheme,
      theme.brightness,
    );

    final namaHari = AppConstants.namaHari[matkul.hari] ?? '';
    final hasRuangan =
        matkul.ruangan != null && matkul.ruangan!.trim().isNotEmpty;
    final hasDosen = matkul.dosen != null && matkul.dosen!.trim().isNotEmpty;
    final progressValue = matkul.totalPertemuan > 0
        ? (matkul.hadir / matkul.totalPertemuan).clamp(0.0, 1.0)
        : 0.0;
    final canIncrement = ringkasan.totalTercatat < matkul.totalPertemuan;

    Future<void> updateCounter({
      int? hadir,
      int? izin,
      int? sakit,
      int? alpa,
    }) async {
      await ref.read(jadwalActionProvider.notifier).updateAbsensi(
            id: matkul.id,
            hadir: hadir ?? matkul.hadir,
            izin: izin ?? matkul.izin,
            sakit: sakit ?? matkul.sakit,
            alpa: alpa ?? matkul.alpa,
          );
    }

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Nama + Tombol Edit
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    color: Color(matkul.warna),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        matkul.nama,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Semester ${matkul.semester} • ${matkul.sks} SKS',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onEdit(matkul);
                  },
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Informasi Jadwal
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    _InfoRow(
                      icon: Icons.schedule_outlined,
                      label: '$namaHari, ${matkul.jamMulai} – ${matkul.jamSelesai}',
                    ),
                    if (hasRuangan) ...[
                      const SizedBox(height: 8),
                      _InfoRow(
                        icon: Icons.location_on_outlined,
                        label: matkul.ruangan!,
                      ),
                    ],
                    if (hasDosen) ...[
                      const SizedBox(height: 8),
                      _InfoRow(
                        icon: Icons.person_outline,
                        label: matkul.dosen!,
                      ),
                    ],
                    const SizedBox(height: 8),
                    _InfoRow(
                      icon: Icons.notifications_outlined,
                      label: matkul.pengingatMenit != null
                          ? 'Pengingat ${matkul.pengingatMenit} menit sebelum kelas'
                          : 'Pengingat mati',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Panel Pelacak Kehadiran & Jatah Absen
            Text(
              'Pelacak Kehadiran & Jatah Absen',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Hadir ${matkul.hadir} / ${matkul.totalPertemuan} pertemuan',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${ringkasan.persentaseHadir.toStringAsFixed(0)}%',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: statusColors.fg,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progressValue,
                minHeight: 8,
                backgroundColor: colorScheme.surfaceContainerHighest,
                color: statusColors.bar,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: statusColors.bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: statusColors.bar.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    ringkasan.status == StatusKehadiran.aman
                        ? Icons.check_circle_outline
                        : ringkasan.status == StatusKehadiran.waspada
                            ? Icons.warning_amber_rounded
                            : Icons.error_outline,
                    size: 20,
                    color: statusColors.fg,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      ringkasan.pesanStatus,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: statusColors.fg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _AttendanceCounterRow(
              label: 'Hadir',
              subtitle: 'Memenuhi syarat minimal ${matkul.minKehadiranPersen}%',
              count: matkul.hadir,
              canDecrement: matkul.hadir > 0,
              canIncrement: canIncrement,
              onDecrement: () => updateCounter(hadir: matkul.hadir - 1),
              onIncrement: () => updateCounter(hadir: matkul.hadir + 1),
            ),
            const SizedBox(height: 8),
            _AttendanceCounterRow(
              label: 'Izin',
              subtitle: 'Mengurangi sisa jatah tidak hadir',
              count: matkul.izin,
              canDecrement: matkul.izin > 0,
              canIncrement: canIncrement,
              onDecrement: () => updateCounter(izin: matkul.izin - 1),
              onIncrement: () => updateCounter(izin: matkul.izin + 1),
            ),
            const SizedBox(height: 8),
            _AttendanceCounterRow(
              label: 'Sakit',
              subtitle: 'Mengurangi sisa jatah tidak hadir',
              count: matkul.sakit,
              canDecrement: matkul.sakit > 0,
              canIncrement: canIncrement,
              onDecrement: () => updateCounter(sakit: matkul.sakit - 1),
              onIncrement: () => updateCounter(sakit: matkul.sakit + 1),
            ),
            const SizedBox(height: 8),
            _AttendanceCounterRow(
              label: 'Alpa',
              subtitle: 'Tanpa keterangan (mengurangi jatah)',
              count: matkul.alpa,
              canDecrement: matkul.alpa > 0,
              canIncrement: canIncrement,
              onDecrement: () => updateCounter(alpa: matkul.alpa - 1),
              onIncrement: () => updateCounter(alpa: matkul.alpa + 1),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, size: 18, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

class _AttendanceCounterRow extends StatelessWidget {
  const _AttendanceCounterRow({
    required this.label,
    required this.subtitle,
    required this.count,
    required this.canDecrement,
    required this.canIncrement,
    required this.onDecrement,
    required this.onIncrement,
  });

  final String label;
  final String subtitle;
  final int count;
  final bool canDecrement;
  final bool canIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Kurangi $label',
            visualDensity: VisualDensity.compact,
            onPressed: canDecrement ? onDecrement : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          SizedBox(
            width: 32,
            child: Text(
              '$count',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Tambah $label',
            visualDensity: VisualDensity.compact,
            onPressed: canIncrement ? onIncrement : null,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }
}
