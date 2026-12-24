import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_providers.dart';
import 'package:kuliahku/features/tugas/application/tugas_providers.dart';
import 'package:kuliahku/features/tugas/domain/tugas_logic.dart';
import 'package:kuliahku/features/tugas/domain/tugas_models.dart';
import 'package:kuliahku/features/tugas/presentation/widgets/tugas_style.dart';
import 'package:material_ui/material_ui.dart';

/// BottomSheet Detail Tugas, Pengubah Status 3 Tahap, & Checklist Sub-tugas.
class TugasDetailSheet extends ConsumerStatefulWidget {
  const TugasDetailSheet({
    super.key,
    required this.initialTugas,
    required this.onEdit,
    required this.onDeleteConfirmed,
  });

  final Tugas initialTugas;
  final ValueChanged<Tugas> onEdit;
  final Future<void> Function(Tugas tugas) onDeleteConfirmed;

  @override
  ConsumerState<TugasDetailSheet> createState() => _TugasDetailSheetState();
}

class _TugasDetailSheetState extends ConsumerState<TugasDetailSheet> {
  final TextEditingController _subTugasController = TextEditingController();
  bool _isAddingSubTugas = false;

  @override
  void dispose() {
    _subTugasController.dispose();
    super.dispose();
  }

  Future<void> _submitSubTugas(int tugasId) async {
    final text = _subTugasController.text.trim();
    if (text.isEmpty || _isAddingSubTugas) return;

    setState(() {
      _isAddingSubTugas = true;
    });
    try {
      await ref.read(tugasActionProvider.notifier).tambahSubTugas(
            tugasId: tugasId,
            judul: text,
          );
      if (mounted) {
        _subTugasController.clear();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isAddingSubTugas = false;
        });
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, Tugas tugas) async {
    final colorScheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Tugas?'),
        content: Text(
          'Tugas "${tugas.judul}" beserta seluruh langkah sub-tugasnya akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    Navigator.of(context).pop();
    await widget.onDeleteConfirmed(tugas);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final now = ref.watch(currentTimeProvider);
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;

    final liveTugas =
        ref.watch(tugasByIdProvider(widget.initialTugas.id)).asData?.value ??
            widget.initialTugas;

    final isSelesai = liveTugas.status == StatusTugas.selesai;
    final isTerlambat = !isSelesai && liveTugas.deadline.isBefore(now);
    final accentColor = liveTugas.warnaMatkul != null
        ? Color(liveTugas.warnaMatkul!)
        : colorScheme.primary;
    final prioritasColors = warnaPrioritasTugas(
      liveTugas.prioritas,
      colorScheme,
      theme.brightness,
    );
    final progresSubTugas = hitungProgresSubTugas(liveTugas.subTugas);
    final countdownLabel = formatSisaWaktuTugas(
      deadline: liveTugas.deadline,
      status: liveTugas.status,
      now: now,
    );

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 24 + viewInsetsBottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Judul + Tombol Edit & Hapus
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    color: accentColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        liveTugas.judul,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          decoration: isSelesai
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${liveTugas.namaMatkul ?? 'Umum'} • Semester ${liveTugas.semester}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit Tugas',
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onEdit(liveTugas);
                  },
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Hapus Tugas',
                  onPressed: () => _confirmDelete(context, liveTugas),
                  icon: Icon(
                    Icons.delete_outline,
                    color: colorScheme.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Pengubah Status 3 Tahap
            Text(
              'Status Progres',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: StatusTugas.values.map((status) {
                final isSelected = liveTugas.status == status;
                final style = styleStatusTugas(
                  status,
                  colorScheme,
                  theme.brightness,
                );
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: status == StatusTugas.selesai ? 0 : 6,
                    ),
                    child: InkWell(
                      key: ValueKey('detail_status_${status.dbValue}'),
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        if (!isSelected) {
                          ref
                              .read(tugasActionProvider.notifier)
                              .ubahStatusTugas(
                                id: liveTugas.id,
                                status: status,
                              );
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? style.bg
                              : colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? style.fg
                                : colorScheme.outlineVariant,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              style.icon,
                              size: 18,
                              color: isSelected
                                  ? style.fg
                                  : colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              status.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? style.fg
                                    : colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            // Informasi Lengkap Tugas
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.event_outlined,
                          size: 18,
                          color: isTerlambat
                              ? colorScheme.error
                              : colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            formatDeadlineRingkas(liveTugas.deadline),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isTerlambat
                                  ? colorScheme.error
                                  : colorScheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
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
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _DetailChip(
                          icon: iconJenisTugas(liveTugas.jenis),
                          label: liveTugas.jenis.label,
                          bg: colorScheme.surfaceContainerHigh,
                          fg: colorScheme.onSurfaceVariant,
                        ),
                        _DetailChip(
                          icon: Icons.flag_outlined,
                          label: 'Prioritas ${liveTugas.prioritas.label}',
                          bg: prioritasColors.bg,
                          fg: prioritasColors.fg,
                        ),
                        _DetailChip(
                          icon: liveTugas.pengingatMenit != null
                              ? Icons.notifications_active_outlined
                              : Icons.notifications_off_outlined,
                          label:
                              'Pengingat: ${formatLabelPengingatTugas(liveTugas.pengingatMenit)}',
                          bg: colorScheme.surfaceContainerHigh,
                          fg: colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                    if (liveTugas.deskripsi.trim().isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 10),
                      Text(
                        liveTugas.deskripsi,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            // Bagian Sub-tugas (Checklist)
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Sub-tugas (Checklist)',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (progresSubTugas.adaSubTugas)
                  Text(
                    '${progresSubTugas.selesai} dari ${progresSubTugas.total} selesai',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.primary,
                    ),
                  ),
              ],
            ),
            if (progresSubTugas.adaSubTugas) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progresSubTugas.rasio,
                  minHeight: 7,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  color: progresSubTugas.semuaSelesai
                      ? styleStatusTugas(
                          StatusTugas.selesai,
                          colorScheme,
                          theme.brightness,
                        ).fg
                      : accentColor,
                ),
              ),
            ],
            const SizedBox(height: 10),
            if (liveTugas.subTugas.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  'Belum ada langkah sub-tugas. Tambahkan langkah kecil agar tugas lebih mudah dikerjakan.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              Column(
                children: liveTugas.subTugas.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Container(
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            key: ValueKey('subtugas_checkbox_${item.id}'),
                            value: item.isSelesai,
                            onChanged: (checked) {
                              if (checked == null) return;
                              ref
                                  .read(tugasActionProvider.notifier)
                                  .toggleSubTugas(
                                    subTugasId: item.id,
                                    isSelesai: checked,
                                  );
                            },
                          ),
                          Expanded(
                            child: Text(
                              item.judul,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                decoration: item.isSelesai
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                color: item.isSelesai
                                    ? colorScheme.onSurfaceVariant
                                    : colorScheme.onSurface,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Hapus sub-tugas',
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              Icons.close,
                              size: 18,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            onPressed: () {
                              ref
                                  .read(tugasActionProvider.notifier)
                                  .hapusSubTugas(item.id);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            const SizedBox(height: 4),
            // Input inline cepat untuk tambah langkah sub-tugas
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('input_subtugas_field'),
                    controller: _subTugasController,
                    enabled: !_isAddingSubTugas,
                    textInputAction: TextInputAction.done,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Tambah langkah sub-tugas...',
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                    onSubmitted: (_) => _submitSubTugas(liveTugas.id),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  key: const ValueKey('btn_tambah_subtugas'),
                  tooltip: 'Tambah Sub-tugas',
                  onPressed: _isAddingSubTugas
                      ? null
                      : () => _submitSubTugas(liveTugas.id),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
  });

  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 5),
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
