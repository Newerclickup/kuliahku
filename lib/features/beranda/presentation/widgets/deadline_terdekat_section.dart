import 'package:kuliahku/features/tugas/domain/tugas_logic.dart';
import 'package:kuliahku/features/tugas/domain/tugas_models.dart';
import 'package:kuliahku/features/tugas/presentation/widgets/tugas_style.dart';
import 'package:material_ui/material_ui.dart';

/// Cuplikan "Deadline Terdekat" (maksimal 3 tugas aktif paling mendesak) di halaman Beranda.
class DeadlineTerdekatSection extends StatelessWidget {
  const DeadlineTerdekatSection({
    super.key,
    required this.tugasMendesak,
    required this.now,
    required this.onLihatSemua,
    required this.onTapTugas,
  });

  final List<Tugas> tugasMendesak;
  final DateTime now;
  final VoidCallback onLihatSemua;
  final ValueChanged<Tugas> onTapTugas;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final positiveColor =
        isDark ? const Color(0xFF4ADE80) : const Color(0xFF15803D);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Deadline Terdekat',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton(
              key: const ValueKey('beranda_lihat_semua_tugas'),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: onLihatSemua,
              child: const Text('Lihat Semua'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (tugasMendesak.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 20,
                    color: positiveColor,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Semua tugas semester ini sudah beres!',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Column(
            children: [
              for (var i = 0; i < tugasMendesak.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                _TugasPreviewCard(
                  tugas: tugasMendesak[i],
                  now: now,
                  onTap: () => onTapTugas(tugasMendesak[i]),
                ),
              ],
            ],
          ),
      ],
    );
  }
}

class _TugasPreviewCard extends StatelessWidget {
  const _TugasPreviewCard({
    required this.tugas,
    required this.now,
    required this.onTap,
  });

  final Tugas tugas;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final accentColor = tugas.warnaMatkul != null
        ? Color(tugas.warnaMatkul!)
        : colorScheme.outline;
    final isTerlambat = tugas.deadline.isBefore(now);
    final countdownLabel = formatSisaWaktuTugas(
      deadline: tugas.deadline,
      status: tugas.status,
      now: now,
    );
    final statusStyle = styleStatusTugas(
      tugas.status,
      colorScheme,
      theme.brightness,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('beranda_tugas_card_${tugas.id}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 48,
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tugas.judul,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tugas.namaMatkul ?? 'Umum',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isTerlambat
                                ? colorScheme.errorContainer
                                : colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            countdownLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isTerlambat
                                  ? colorScheme.onErrorContainer
                                  : colorScheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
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
                                size: 12,
                                color: statusStyle.fg,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                tugas.status.label,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: statusStyle.fg,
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
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right,
                size: 20,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
