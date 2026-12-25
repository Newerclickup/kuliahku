import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/theme/app_theme.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_providers.dart';
import 'package:kuliahku/features/jadwal/presentation/widgets/semester_picker_sheet.dart';
import 'package:kuliahku/features/tugas/application/tugas_providers.dart';
import 'package:kuliahku/features/tugas/domain/tugas_models.dart';
import 'package:kuliahku/features/tugas/presentation/widgets/tugas_card.dart';
import 'package:kuliahku/features/tugas/presentation/widgets/tugas_detail_sheet.dart';
import 'package:kuliahku/features/tugas/presentation/widgets/tugas_filter_sheet.dart';
import 'package:kuliahku/features/tugas/presentation/widgets/tugas_form_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Halaman utama Modul Daftar Tugas Kuliah (`/tugas`).
class TugasScreen extends ConsumerStatefulWidget {
  const TugasScreen({super.key});

  @override
  ConsumerState<TugasScreen> createState() => _TugasScreenState();
}

class _TugasScreenState extends ConsumerState<TugasScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  bool _isSelesaiExpanded = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openSearch() {
    setState(() {
      _isSearching = true;
    });
    _searchController.text = ref.read(tugasFilterProvider).query;
  }

  void _closeSearch() {
    setState(() {
      _isSearching = false;
    });
    _searchController.clear();
    ref.read(tugasFilterProvider.notifier).setQuery('');
  }

  void _showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style:
                isError ? TextStyle(color: colorScheme.onErrorContainer) : null,
          ),
          backgroundColor: isError ? colorScheme.errorContainer : null,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _openSemesterPicker() async {
    final pickedSemester = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const SemesterPickerSheet(),
    );

    if (pickedSemester == null || !mounted) return;
    final currentSemester = ref.read(activeSemesterProvider);
    if (pickedSemester == currentSemester) return;

    try {
      final warning = await ref
          .read(jadwalActionProvider.notifier)
          .gantiSemesterAktif(pickedSemester);
      if (!mounted) return;
      if (warning != null) {
        _showSnackBar(context, warning);
      } else {
        _showSnackBar(context, 'Beralih ke Semester $pickedSemester.');
      }
    } catch (_) {
      if (mounted) {
        _showSnackBar(
          context,
          'Gagal mengganti semester. Silakan coba lagi.',
          isError: true,
        );
      }
    }
  }

  Future<void> _openFilterSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const TugasFilterSheet(),
    );
  }

  Future<void> _openFormSheet({Tugas? initialTugas}) async {
    final activeSemester = ref.read(activeSemesterProvider);
    final result = await showModalBottomSheet<TugasSaveResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => TugasFormSheet(
        defaultSemester: activeSemester,
        initialTugas: initialTugas,
      ),
    );

    if (result != null && mounted) {
      if (result.warningMessage != null) {
        _showSnackBar(context, result.warningMessage!);
      } else {
        _showSnackBar(
          context,
          initialTugas == null
              ? 'Tugas berhasil ditambahkan.'
              : 'Tugas berhasil diperbarui.',
        );
      }
    }
  }

  Future<void> _openDetailSheet(Tugas tugas) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => TugasDetailSheet(
        initialTugas: tugas,
        onEdit: (latest) => _openFormSheet(initialTugas: latest),
        onDeleteConfirmed: (target) async {
          try {
            await ref.read(tugasActionProvider.notifier).hapusTugas(target.id);
            if (mounted) {
              _showSnackBar(context, 'Tugas "${target.judul}" berhasil dihapus.');
            }
          } catch (_) {
            if (mounted) {
              _showSnackBar(
                context,
                'Gagal menghapus tugas. Silakan coba lagi.',
                isError: true,
              );
            }
          }
        },
      ),
    );
  }

  Future<void> _quickCycleStatus(Tugas tugas) async {
    final nextStatus = tugas.status.nextStatus;
    try {
      final warning = await ref
          .read(tugasActionProvider.notifier)
          .ubahStatusTugas(id: tugas.id, status: nextStatus);
      if (!mounted) return;
      if (warning != null) {
        _showSnackBar(context, warning);
      } else {
        _showSnackBar(
          context,
          'Status "${tugas.judul}" diubah ke ${nextStatus.label}.',
        );
      }
    } catch (_) {
      if (mounted) {
        _showSnackBar(
          context,
          'Gagal mengubah status tugas.',
          isError: true,
        );
      }
    }
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final activeSemester = ref.watch(activeSemesterProvider);
    final filter = ref.watch(tugasFilterProvider);

    if (_isSearching) {
      return AppBar(
        leading: IconButton(
          tooltip: 'Tutup Pencarian',
          icon: const Icon(Icons.arrow_back),
          onPressed: _closeSearch,
        ),
        title: TextField(
          key: const ValueKey('tugas_search_field'),
          controller: _searchController,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Cari judul, deskripsi, mata kuliah...',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            contentPadding: EdgeInsets.zero,
          ),
          onChanged: (value) {
            ref.read(tugasFilterProvider.notifier).setQuery(value);
          },
        ),
        actions: [
          if (filter.query.isNotEmpty)
            IconButton(
              tooltip: 'Bersihkan',
              icon: const Icon(Icons.close),
              onPressed: () {
                _searchController.clear();
                ref.read(tugasFilterProvider.notifier).setQuery('');
              },
            ),
        ],
      );
    }

    return AppBar(
      titleSpacing: 16,
      title: Text(
        'Daftar Tugas',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(38),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            children: [
              Flexible(
                child: InkWell(
                  key: const ValueKey('tugas_semester_pill'),
                  borderRadius: BorderRadius.circular(8),
                  onTap: _openSemesterPicker,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Semester $activeSemester ▾',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
              ),
              if (filter.hasAdvancedFilter) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => ref
                          .read(tugasFilterProvider.notifier)
                          .resetAdvancedFilter(),
                      child: Text(
                        'Reset Filter',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        IconButton(
          tooltip: 'Cari Tugas',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.search),
          onPressed: _openSearch,
        ),
        IconButton(
          tooltip: 'Filter Tugas',
          visualDensity: VisualDensity.compact,
          onPressed: _openFilterSheet,
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.tune_outlined),
              if (filter.hasAdvancedFilter)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    key: const ValueKey('tugas_filter_badge'),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: colorScheme.error,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeSemester = ref.watch(activeSemesterProvider);
    final tugasAsync = ref.watch(activeSemesterTugasProvider);
    final ringkasan = ref.watch(tugasRingkasanProvider);
    final filter = ref.watch(tugasFilterProvider);
    final grouped = ref.watch(groupedTugasProvider);
    final now = ref.watch(currentTimeProvider);
    final matkulList =
        ref.watch(activeSemesterMatkulProvider).asData?.value ??
            const <MatkulData>[];

    return Scaffold(
      appBar: _buildAppBar(context),
      body: tugasAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => _ErrorTugasView(
          onRetry: () => ref.invalidate(activeSemesterTugasProvider),
        ),
        data: (allTugas) {
          final hasFilteredItems =
              grouped.values.any((items) => items.isNotEmpty);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              // 3 Kartu Ringkasan Sejajar
              _RingkasanBar(ringkasan: ringkasan),
              const SizedBox(height: 12),
              // Bar Chip Filter Status Horizontal
              _StatusFilterBar(
                selectedStatus: filter.status,
                onSelected: (status) {
                  ref.read(tugasFilterProvider.notifier).setStatus(status);
                },
              ),
              if (filter.hasAdvancedFilter) ...[
                const SizedBox(height: 8),
                _ActiveFilterSummaryRow(
                  filter: filter,
                  matkulList: matkulList,
                  onClear: () => ref
                      .read(tugasFilterProvider.notifier)
                      .resetAdvancedFilter(),
                ),
              ],
              const SizedBox(height: 14),
              if (allTugas.isEmpty)
                _EmptyTugasView(
                  title: 'Belum ada tugas di Semester $activeSemester',
                  subtitle:
                      'Ketuk tombol + untuk menambahkan tugas kuliah, deadline, dan langkah checklist.',
                )
              else if (!hasFilteredItems)
                _EmptyTugasView(
                  title: 'Tugas tidak ditemukan',
                  subtitle:
                      'Tidak ada tugas yang cocok dengan pencarian atau filter yang dipilih.',
                  actionLabel: 'Reset Filter',
                  onAction: () {
                    _searchController.clear();
                    ref.read(tugasFilterProvider.notifier).resetAll();
                  },
                )
              else
                ..._buildGroupedSections(
                  context: context,
                  grouped: grouped,
                  now: now,
                ),
            ],
          );
        },
      ),
      floatingActionButton: _isSearching
          ? null
          : FloatingActionButton(
              heroTag: 'fab_tugas',
              tooltip: 'Tambah Tugas',
              onPressed: () => _openFormSheet(),
              child: const Icon(Icons.add),
            ),
    );
  }

  List<Widget> _buildGroupedSections({
    required BuildContext context,
    required Map<GrupWaktuTugas, List<Tugas>> grouped,
    required DateTime now,
  }) {
    final widgets = <Widget>[];

    for (final grup in GrupWaktuTugas.values) {
      final items = grouped[grup] ?? const <Tugas>[];
      if (items.isEmpty) continue;

      final isSelesaiGroup = grup == GrupWaktuTugas.selesai;

      widgets.add(
        _GroupHeader(
          grup: grup,
          count: items.length,
          isCollapsible: isSelesaiGroup,
          isExpanded: isSelesaiGroup ? _isSelesaiExpanded : true,
          onToggle: isSelesaiGroup
              ? () {
                  setState(() {
                    _isSelesaiExpanded = !_isSelesaiExpanded;
                  });
                }
              : null,
        ),
      );
      widgets.add(const SizedBox(height: 8));

      if (!isSelesaiGroup || _isSelesaiExpanded) {
        for (final tugas in items) {
          widgets.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TugasCard(
                tugas: tugas,
                now: now,
                onTap: () => _openDetailSheet(tugas),
                onQuickCycleStatus: () => _quickCycleStatus(tugas),
              ),
            ),
          );
        }
      }

      widgets.add(const SizedBox(height: 6));
    }

    return widgets;
  }
}

class _RingkasanBar extends StatelessWidget {
  const _RingkasanBar({required this.ringkasan});

  final RingkasanTugas ringkasan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasTerlambat = ringkasan.terlambat > 0;
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: _SummaryPill(
            key: const ValueKey('summary_aktif'),
            label: 'Aktif',
            count: ringkasan.aktif,
            bg: colorScheme.primaryContainer.withValues(
              alpha: isDark ? 0.55 : 0.72,
            ),
            fg: colorScheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryPill(
            key: const ValueKey('summary_terlambat'),
            label: 'Terlambat',
            count: ringkasan.terlambat,
            bg: hasTerlambat
                ? colorScheme.errorContainer
                : colorScheme.surfaceContainerHigh,
            fg: hasTerlambat
                ? colorScheme.onErrorContainer
                : colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryPill(
            key: const ValueKey('summary_selesai'),
            label: 'Selesai',
            count: ringkasan.selesai,
            bg: colorScheme.secondaryContainer.withValues(
              alpha: isDark ? 0.55 : 0.78,
            ),
            fg: colorScheme.onSecondaryContainer,
          ),
        ),
      ],
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
    super.key,
    required this.label,
    required this.count,
    required this.bg,
    required this.fg,
  });

  final String label;
  final int count;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$count',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: fg,
              height: 1.05,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: fg.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusFilterBar extends StatelessWidget {
  const _StatusFilterBar({
    required this.selectedStatus,
    required this.onSelected,
  });

  final StatusTugas? selectedStatus;
  final ValueChanged<StatusTugas?> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    Widget buildChip({
      required Key key,
      required String label,
      required bool selected,
      required VoidCallback onTap,
    }) {
      return ChoiceChip(
        key: key,
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: colorScheme.primary,
        backgroundColor: colorScheme.surface,
        side: BorderSide(
          color: selected
              ? colorScheme.primary
              : colorScheme.outlineVariant.withValues(alpha: 0.55),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        labelStyle: theme.textTheme.labelMedium?.copyWith(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          color: selected
              ? colorScheme.onPrimary
              : colorScheme.onSurfaceVariant,
        ),
        onSelected: (_) => onTap(),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          buildChip(
            key: const ValueKey('status_filter_semua'),
            label: 'Semua',
            selected: selectedStatus == null,
            onTap: () => onSelected(null),
          ),
          const SizedBox(width: 8),
          ...StatusTugas.values.map(
            (status) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: buildChip(
                key: ValueKey('status_filter_${status.dbValue}'),
                label: status.label,
                selected: selectedStatus == status,
                onTap: () => onSelected(status),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveFilterSummaryRow extends StatelessWidget {
  const _ActiveFilterSummaryRow({
    required this.filter,
    required this.matkulList,
    required this.onClear,
  });

  final TugasFilterState filter;
  final List<MatkulData> matkulList;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final parts = <String>[];

    if (filter.hanyaUmum) {
      parts.add('Matkul: Umum');
    } else if (filter.matkulId != null) {
      final matched = matkulList
          .where((m) => m.id == filter.matkulId)
          .map((m) => m.nama)
          .firstOrNull;
      if (matched != null) {
        parts.add('Matkul: $matched');
      }
    }
    if (filter.prioritas != null) {
      parts.add('Prioritas: ${filter.prioritas!.label}');
    }

    if (parts.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            Icons.filter_alt_outlined,
            size: 16,
            color: colorScheme.onSecondaryContainer,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              parts.join(' • '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSecondaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          InkWell(
            onTap: onClear,
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Icon(
                Icons.close,
                size: 16,
                color: colorScheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.grup,
    required this.count,
    required this.isCollapsible,
    required this.isExpanded,
    this.onToggle,
  });

  final GrupWaktuTugas grup;
  final int count;
  final bool isCollapsible;
  final bool isExpanded;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isTerlambat = grup == GrupWaktuTugas.terlambat;

    final Color titleColor =
        isTerlambat ? colorScheme.error : colorScheme.onSurface;
    final Color badgeBg = isTerlambat
        ? colorScheme.errorContainer
        : colorScheme.surfaceContainerHighest;
    final Color badgeFg = isTerlambat
        ? colorScheme.onErrorContainer
        : colorScheme.onSurfaceVariant;

    final content = Row(
      children: [
        if (isTerlambat) ...[
          Icon(
            Icons.error_outline,
            size: 17,
            color: colorScheme.error,
          ),
          const SizedBox(width: 6),
        ],
        Expanded(
          child: Text(
            grup.label,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: titleColor,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$count',
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: badgeFg,
            ),
          ),
        ),
        if (isCollapsible) ...[
          const SizedBox(width: 4),
          Icon(
            isExpanded ? Icons.expand_less : Icons.expand_more,
            size: 20,
            color: colorScheme.onSurfaceVariant,
          ),
        ],
      ],
    );

    if (!isCollapsible) {
      return Padding(
        key: ValueKey('group_header_${grup.name}'),
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: content,
      );
    }

    return InkWell(
      key: ValueKey('group_header_${grup.name}'),
      borderRadius: BorderRadius.circular(8),
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: content,
      ),
    );
  }
}

class _EmptyTugasView extends StatelessWidget {
  const _EmptyTugasView({
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.55),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.assignment_turned_in_outlined,
              size: 40,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 14),
            FilledButton.tonal(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

class _ErrorTugasView extends StatelessWidget {
  const _ErrorTugasView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 44,
              color: colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              'Gagal memuat daftar tugas.',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: onRetry,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
