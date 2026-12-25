import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/theme/app_theme.dart';
import 'package:kuliahku/features/jadwal/domain/jadwal_polish_logic.dart';
import 'package:kuliahku/features/jadwal/domain/jadwal_semester_logic.dart';
import 'package:kuliahku/features/jadwal/presentation/widgets/matkul_detail_sheet.dart';
import 'package:material_ui/material_ui.dart';

enum _MatkulCardAction { edit, hapus }

/// Kartu tampilan satu mata kuliah pada daftar jadwal harian.
class MatkulCard extends StatelessWidget {
  const MatkulCard({
    super.key,
    required this.matkul,
    required this.onEdit,
    required this.onDelete,
    this.onTap,
    this.statusLive,
  });

  final MatkulData matkul;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onTap;
  final StatusKelasLive? statusLive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = Color(matkul.warna);

    final hasRuangan =
        matkul.ruangan != null && matkul.ruangan!.trim().isNotEmpty;
    final hasDosen = matkul.dosen != null && matkul.dosen!.trim().isNotEmpty;

    final isSedangBerlangsung =
        statusLive?.type == StatusKelasLiveType.sedangBerlangsung;
    final isSegeraDimulai =
        statusLive?.type == StatusKelasLiveType.segeraDimulai;

    final Color cardColor = isSedangBerlangsung
        ? Color.alphaBlend(
            colorScheme.primary.withValues(alpha: isDark ? 0.12 : 0.05),
            colorScheme.surface,
          )
        : isSegeraDimulai
            ? Color.alphaBlend(
                colorScheme.tertiary.withValues(alpha: isDark ? 0.10 : 0.05),
                colorScheme.surface,
              )
            : colorScheme.surface;

    final Color? borderColor = isSedangBerlangsung
        ? colorScheme.primary
        : isSegeraDimulai
            ? colorScheme.tertiary.withValues(alpha: 0.65)
            : null;

    final double borderWidth = isSedangBerlangsung
        ? 1.6
        : (isSegeraDimulai ? 1.2 : 1.0);

    final ringkasanAbsensi = hitungRingkasanAbsensi(
      totalPertemuan: matkul.totalPertemuan,
      minKehadiranPersen: matkul.minKehadiranPersen,
      hadir: matkul.hadir,
      izin: matkul.izin,
      sakit: matkul.sakit,
      alpa: matkul.alpa,
    );
    final absensiColors = warnaStatusKehadiran(
      ringkasanAbsensi.status,
      colorScheme,
      theme.brightness,
    );

    return AppSurfaceCard(
      color: cardColor,
      borderColor: borderColor,
      borderWidth: borderWidth,
      onTap: onTap,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Floating vertical pill dengan margin rapi dari pinggir kartu
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 14, 0, 14),
              child: Container(
                width: 4,
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 8, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (statusLive != null) ...[
                      _LiveStatusBadge(statusLive: statusLive!),
                      const SizedBox(height: 8),
                    ],
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            matkul.nama,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                        PopupMenuButton<_MatkulCardAction>(
                          tooltip: 'Opsi mata kuliah',
                          icon: Icon(
                            Icons.more_vert,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          onSelected: (action) {
                            switch (action) {
                              case _MatkulCardAction.edit:
                                onEdit();
                              case _MatkulCardAction.hapus:
                                onDelete();
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: _MatkulCardAction.edit,
                              child: Row(
                                children: [
                                  Icon(Icons.edit_outlined, size: 20),
                                  SizedBox(width: 12),
                                  Text('Edit'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: _MatkulCardAction.hapus,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline,
                                    size: 20,
                                    color: colorScheme.error,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Hapus',
                                    style: TextStyle(color: colorScheme.error),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.schedule_outlined,
                              size: 16,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${matkul.jamMulai} – ${matkul.jamSelesai}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                                fontFeatures: AppTheme.tabularFigures,
                              ),
                            ),
                          ],
                        ),
                        if (matkul.pengingatMenit != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.notifications_active_outlined,
                                  size: 13,
                                  color: colorScheme.onPrimaryContainer,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${matkul.pengingatMenit} mnt',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: colorScheme.onPrimaryContainer,
                                    fontFeatures: AppTheme.tabularFigures,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    if (hasRuangan) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              matkul.ruangan!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (hasDosen) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline,
                            size: 16,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              matkul.dosen!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${matkul.sks} SKS',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurfaceVariant,
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: absensiColors.bg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.fact_check_outlined,
                                size: 13,
                                color: absensiColors.fg,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${matkul.hadir}/${matkul.totalPertemuan} hadir',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: absensiColors.fg,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveStatusBadge extends StatelessWidget {
  const _LiveStatusBadge({required this.statusLive});

  final StatusKelasLive statusLive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isOngoing =
        statusLive.type == StatusKelasLiveType.sedangBerlangsung;

    final backgroundColor =
        isOngoing ? colorScheme.primary : colorScheme.tertiaryContainer;
    final foregroundColor =
        isOngoing ? colorScheme.onPrimary : colorScheme.onTertiaryContainer;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isOngoing ? Icons.circle : Icons.schedule,
            size: isOngoing ? 8 : 13,
            color: foregroundColor,
          ),
          const SizedBox(width: 6),
          Text(
            statusLive.label,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: foregroundColor,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}
