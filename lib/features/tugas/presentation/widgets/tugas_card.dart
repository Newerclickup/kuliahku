import 'package:kuliahku/features/tugas/domain/tugas_logic.dart';
import 'package:kuliahku/features/tugas/domain/tugas_models.dart';
import 'package:kuliahku/features/tugas/presentation/widgets/tugas_style.dart';
import 'package:material_ui/material_ui.dart';

/// Kartu tampilan satu tugas kuliah pada halaman Daftar Tugas.
class TugasCard extends StatelessWidget {
  const TugasCard({
    super.key,
    required this.tugas,
    required this.now,
    required this.onTap,
    required this.onQuickCycleStatus,
  });

  final Tugas tugas;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback onQuickCycleStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final isSelesai = tugas.status == StatusTugas.selesai;
    final isTerlambat = !isSelesai && tugas.deadline.isBefore(now);
    final grupWaktu = tentukanGrupWaktuTugas(
      deadline: tugas.deadline,
      status: tugas.status,
      now: now,
    );

    final Color accentColor = tugas.warnaMatkul != null
        ? Color(tugas.warnaMatkul!)
        : (isSelesai ? colorScheme.outline : colorScheme.primary);

    final statusStyle = styleStatusTugas(
      tugas.status,
      colorScheme,
      theme.brightness,
    );
    final prioritasColors = warnaPrioritasTugas(
      tugas.prioritas,
      colorScheme,
      theme.brightness,
    );

    final countdownLabel = formatSisaWaktuTugas(
      deadline: tugas.deadline,
      status: tugas.status,
      now: now,
    );
    final progresSubTugas = hitungProgresSubTugas(tugas.subTugas);

    final Color countdownBg;
    final Color countdownFg;
    if (isTerlambat) {
      countdownBg = colorScheme.errorContainer;
      countdownFg = colorScheme.onErrorContainer;
    } else if (isSelesai) {
      countdownBg = statusStyle.bg;
      countdownFg = statusStyle.fg;
    } else if (grupWaktu == GrupWaktuTugas.hariIni) {
      countdownBg = colorScheme.tertiaryContainer;
      countdownFg = colorScheme.onTertiaryContainer;
    } else {
      countdownBg = colorScheme.secondaryContainer;
      countdownFg = colorScheme.onSecondaryContainer;
    }

    final ShapeBorder? cardShape = isTerlambat
        ? RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: colorScheme.error.withValues(alpha: 0.6),
              width: 1.2,
            ),
          )
        : null;

    return Card(
      shape: cardShape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                key: ValueKey('tugas_accent_${tugas.id}'),
                width: 6,
                color: isSelesai
                    ? accentColor.withValues(alpha: 0.45)
                    : accentColor,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Baris atas: Badge Mata Kuliah + Chip Status Interaktif
                      Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: accentColor.withValues(
                                    alpha: theme.brightness == Brightness.dark
                                        ? 0.24
                                        : 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: accentColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        tugas.namaMatkul ?? 'Umum',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: colorScheme.onSurface,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Tooltip(
                            message: 'Ubah status cepat',
                            child: InkWell(
                              key: ValueKey('tugas_status_chip_${tugas.id}'),
                              borderRadius: BorderRadius.circular(999),
                              onTap: onQuickCycleStatus,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: statusStyle.bg,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      statusStyle.icon,
                                      size: 13,
                                      color: statusStyle.fg,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      tugas.status.label,
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: statusStyle.fg,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Judul Tugas
                      Text(
                        tugas.judul,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isSelesai
                              ? colorScheme.onSurfaceVariant
                              : colorScheme.onSurface,
                          decoration: isSelesai
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          decorationColor: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Baris meta: Live Countdown, Jenis, Prioritas, Pengingat
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: countdownBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isTerlambat
                                      ? Icons.warning_amber_rounded
                                      : Icons.schedule_outlined,
                                  size: 13,
                                  color: countdownFg,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  countdownLabel,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: countdownFg,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _SmallBadge(
                            icon: iconJenisTugas(tugas.jenis),
                            label: tugas.jenis.label,
                            bg: colorScheme.surfaceContainerHigh,
                            fg: colorScheme.onSurfaceVariant,
                          ),
                          _SmallBadge(
                            label: tugas.prioritas.label,
                            bg: prioritasColors.bg,
                            fg: prioritasColors.fg,
                          ),
                          if (tugas.pengingatMenit != null && !isSelesai)
                            _SmallBadge(
                              icon: Icons.notifications_active_outlined,
                              label: formatLabelPengingatTugas(
                                tugas.pengingatMenit,
                              ),
                              bg: colorScheme.surfaceContainerHigh,
                              fg: colorScheme.primary,
                            ),
                        ],
                      ),
                      // Indikator progres sub-tugas (jika ada)
                      if (progresSubTugas.adaSubTugas) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(
                              Icons.checklist_rounded,
                              size: 14,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${progresSubTugas.selesai}/${progresSubTugas.total} langkah',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: progresSubTugas.rasio,
                                  minHeight: 5,
                                  backgroundColor:
                                      colorScheme.surfaceContainerHighest,
                                  color: progresSubTugas.semuaSelesai
                                      ? styleStatusTugas(
                                          StatusTugas.selesai,
                                          colorScheme,
                                          theme.brightness,
                                        ).fg
                                      : accentColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmallBadge extends StatelessWidget {
  const _SmallBadge({
    this.icon,
    required this.label,
    required this.bg,
    required this.fg,
  });

  final IconData? icon;
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
