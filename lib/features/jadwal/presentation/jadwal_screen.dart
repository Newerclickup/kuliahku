import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/theme/app_theme.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_logic.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_providers.dart';
import 'package:kuliahku/features/jadwal/domain/jadwal_polish_logic.dart';
import 'package:kuliahku/features/jadwal/presentation/widgets/jadwal_search_results_view.dart';
import 'package:kuliahku/features/jadwal/presentation/widgets/matkul_card.dart';
import 'package:kuliahku/features/jadwal/presentation/widgets/matkul_detail_sheet.dart';
import 'package:kuliahku/features/jadwal/presentation/widgets/matkul_form_sheet.dart';
import 'package:kuliahku/features/jadwal/presentation/widgets/semester_picker_sheet.dart';
import 'package:kuliahku/features/jadwal/presentation/widgets/timetable_grid_view.dart';
import 'package:material_ui/material_ui.dart';

/// Halaman utama Modul Jadwal Kuliah (`/jadwal`).
class JadwalScreen extends ConsumerStatefulWidget {
  const JadwalScreen({super.key});

  @override
  ConsumerState<JadwalScreen> createState() => _JadwalScreenState();
}

class _JadwalScreenState extends ConsumerState<JadwalScreen> {
  late PageController _pageController;
  final TextEditingController _searchController = TextEditingController();

  bool _isProgrammaticPageChange = false;
  bool _isGridMode = false;
  bool _isSearching = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    final initialHari = ref.read(selectedHariProvider);
    _pageController = PageController(initialPage: initialHari - 1);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _syncPageToHari(int targetHari, {bool animate = true}) {
    final targetPage = targetHari - 1;
    if (!_pageController.hasClients) return;
    final currentPage =
        _pageController.page?.round() ?? _pageController.initialPage;
    if (currentPage == targetPage) return;

    _isProgrammaticPageChange = true;
    if (!animate) {
      _pageController.jumpToPage(targetPage);
      _isProgrammaticPageChange = false;
      return;
    }
    _pageController
        .animateToPage(
          targetPage,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        )
        .whenComplete(() {
          if (mounted) {
            _isProgrammaticPageChange = false;
          }
        });
  }

  void _toggleGridMode() {
    final nextIsGrid = !_isGridMode;
    setState(() {
      _isGridMode = nextIsGrid;
    });
    if (!nextIsGrid) {
      final activeHari = ref.read(selectedHariProvider);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _syncPageToHari(activeHari, animate: false);
        }
      });
    }
  }

  void _openSearch() {
    setState(() {
      _isSearching = true;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  void _closeSearch() {
    final wasGrid = _isGridMode;
    setState(() {
      _isSearching = false;
      _searchQuery = '';
      _searchController.clear();
    });
    if (!wasGrid) {
      final activeHari = ref.read(selectedHariProvider);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _syncPageToHari(activeHari, animate: false);
        }
      });
    }
  }

  void _onSelectSearchResult(MatkulData matkul) {
    setState(() {
      _isSearching = false;
      _isGridMode = false;
      _searchQuery = '';
      _searchController.clear();
    });
    ref
        .read(selectedDateProvider.notifier)
        .setHariDalamMingguAktif(matkul.hari);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _syncPageToHari(matkul.hari, animate: false);
      }
    });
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

  Future<void> _openDetailSheet(MatkulData matkul) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => MatkulDetailSheet(
        initialMatkul: matkul,
        onEdit: (latestMatkul) => _openFormSheet(
          defaultHari: latestMatkul.hari,
          initialMatkul: latestMatkul,
        ),
      ),
    );
  }

  Future<void> _openFormSheet({
    required int defaultHari,
    MatkulData? initialMatkul,
  }) async {
    final activeSemester = ref.read(activeSemesterProvider);
    final result = await showModalBottomSheet<JadwalSaveResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => MatkulFormSheet(
        defaultHari: defaultHari,
        defaultSemester: activeSemester,
        initialMatkul: initialMatkul,
      ),
    );

    if (result != null && mounted) {
      ref
          .read(selectedDateProvider.notifier)
          .setHariDalamMingguAktif(result.hari);
      if (result.warningMessage != null) {
        _showSnackBar(context, result.warningMessage!);
      } else {
        _showSnackBar(
          context,
          initialMatkul == null
              ? 'Mata kuliah berhasil ditambahkan.'
              : 'Mata kuliah berhasil diperbarui.',
        );
      }
    }
  }

  Future<void> _confirmDelete(MatkulData matkul) async {
    final colorScheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Mata Kuliah?'),
        content: Text(
          'Mata kuliah "${matkul.nama}" akan dihapus dari jadwal. '
          'Tugas yang terkait tetap tersimpan tanpa mata kuliah.',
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

    if (confirmed != true || !mounted) return;

    try {
      await ref.read(jadwalActionProvider.notifier).hapusMatkul(matkul.id);
      if (mounted) {
        _showSnackBar(context, 'Mata kuliah "${matkul.nama}" berhasil dihapus.');
      }
    } catch (_) {
      if (mounted) {
        _showSnackBar(
          context,
          'Gagal menghapus mata kuliah. Silakan coba lagi.',
          isError: true,
        );
      }
    }
  }

  Future<void> _openCalendarPicker(DateTime currentDate) async {
    final firstDate = DateTime(2020);
    final lastDate = DateTime(2035);
    final initialDate = currentDate.isBefore(firstDate)
        ? firstDate
        : (currentDate.isAfter(lastDate) ? lastDate : currentDate);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      locale: const Locale('id', 'ID'),
      helpText: 'Pilih Tanggal',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (picked != null && mounted) {
      ref.read(selectedDateProvider.notifier).setDate(picked);
    }
  }

  void _resetKeHariIni() {
    ref.read(selectedDateProvider.notifier).resetKeHariIni();
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    DateTime selectedDate,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final activeSemester = ref.watch(activeSemesterProvider);
    final ringkasanSemester = ref.watch(ringkasanSemesterAktifProvider);

    if (_isSearching) {
      return AppBar(
        leading: IconButton(
          tooltip: 'Tutup Pencarian',
          icon: const Icon(Icons.arrow_back),
          onPressed: _closeSearch,
        ),
        title: TextField(
          controller: _searchController,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Cari nama matkul, dosen, ruangan...',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            contentPadding: EdgeInsets.zero,
          ),
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
        ),
        actions: [
          if (_searchQuery.isNotEmpty)
            IconButton(
              tooltip: 'Bersihkan',
              icon: const Icon(Icons.close),
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _searchQuery = '';
                });
              },
            ),
        ],
      );
    }

    return AppBar(
      titleSpacing: 16,
      title: Text(
        'Jadwal Kuliah',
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
              InkWell(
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
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Semester $activeSemester',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.arrow_drop_down,
                        size: 18,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${ringkasanSemester.totalSks} SKS • ${ringkasanSemester.totalMatkul} Matkul',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (!_isGridMode) ...[
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: colorScheme.primary,
              backgroundColor: colorScheme.secondaryContainer,
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            onPressed: _resetKeHariIni,
            child: Text(
              'Hari ini',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSecondaryContainer,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Pilih Tanggal',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: () => _openCalendarPicker(selectedDate),
          ),
        ],
        IconButton(
          tooltip: 'Cari Jadwal',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.search),
          onPressed: _openSearch,
        ),
        IconButton(
          tooltip: _isGridMode ? 'Tampilan Harian' : 'Tampilan Grid Mingguan',
          visualDensity: VisualDensity.compact,
          icon: Icon(
            _isGridMode
                ? Icons.view_agenda_outlined
                : Icons.grid_view_outlined,
          ),
          onPressed: _toggleGridMode,
        ),
        const SizedBox(width: 2),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    ref.listen<int>(selectedHariProvider, (previous, next) {
      if (previous != next) {
        _syncPageToHari(next);
      }
    });

    final selectedDate = ref.watch(selectedDateProvider);
    final selectedHari = ref.watch(selectedHariProvider);
    final weekDates = getWeekDates(selectedDate);
    final colorsPerHari = ref.watch(jadwalColorsPerHariProvider);

    Widget body;
    if (_isSearching) {
      final activeMatkulAsync = ref.watch(activeSemesterMatkulProvider);
      body = activeMatkulAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => _ErrorStateView(
          onRetry: () => ref.invalidate(allMatkulProvider),
        ),
        data: (semesterMatkul) => JadwalSearchResultsView(
          semuaMatkul: semesterMatkul,
          query: _searchQuery,
          onSelectMatkul: _onSelectSearchResult,
        ),
      );
    } else if (_isGridMode) {
      final activeMatkulAsync = ref.watch(activeSemesterMatkulProvider);
      body = activeMatkulAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => _ErrorStateView(
          onRetry: () => ref.invalidate(allMatkulProvider),
        ),
        data: (semesterMatkul) => TimetableGridView(
          semuaMatkul: semesterMatkul,
          onTapMatkul: _openDetailSheet,
        ),
      );
    } else {
      final activeMatkulAsync = ref.watch(matkulByHariProvider(selectedHari));
      body = Column(
        children: [
          _DaySelectorBar(
            weekDates: weekDates,
            selectedHari: selectedHari,
            colorsPerHari: colorsPerHari,
            onSelectHari: (hari) {
              ref
                  .read(selectedDateProvider.notifier)
                  .setHariDalamMingguAktif(hari);
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    formatHariTanggalJadwal(selectedDate),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                activeMatkulAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (list) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${list.length} Mata Kuliah',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSecondaryContainer,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: 7,
              onPageChanged: (pageIndex) {
                if (_isProgrammaticPageChange) return;
                ref
                    .read(selectedDateProvider.notifier)
                    .setHariDalamMingguAktif(pageIndex + 1);
              },
              itemBuilder: (context, pageIndex) {
                final hari = pageIndex + 1;
                final pageDate = weekDates[pageIndex];
                return _JadwalDayPage(
                  hari: hari,
                  pageDate: pageDate,
                  onTap: _openDetailSheet,
                  onEdit: (matkul) => _openFormSheet(
                    defaultHari: matkul.hari,
                    initialMatkul: matkul,
                  ),
                  onDelete: _confirmDelete,
                );
              },
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: _buildAppBar(context, selectedDate),
      body: body,
      floatingActionButton: _isSearching
          ? null
          : FloatingActionButton(
              heroTag: 'fab_jadwal',
              tooltip: 'Tambah Mata Kuliah',
              onPressed: () => _openFormSheet(defaultHari: selectedHari),
              child: const Icon(Icons.add),
            ),
    );
  }
}

class _JadwalDayPage extends ConsumerWidget {
  const _JadwalDayPage({
    required this.hari,
    required this.pageDate,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final int hari;
  final DateTime pageDate;
  final ValueChanged<MatkulData> onTap;
  final ValueChanged<MatkulData> onEdit;
  final ValueChanged<MatkulData> onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matkulAsync = ref.watch(matkulByHariProvider(hari));
    final currentTime = ref.watch(currentTimeProvider);
    final isPageDateToday = isSameCalendarDate(pageDate, currentTime);

    return matkulAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (_, _) => _ErrorStateView(
        onRetry: () {
          ref.invalidate(matkulByHariProvider(hari));
        },
      ),
      data: (matkulList) {
        if (matkulList.isEmpty) {
          return const _EmptyJadwalView();
        }

        final sortedList = List<MatkulData>.of(matkulList)
          ..sort(
            (a, b) =>
                parseJamKeMenit(a.jamMulai).compareTo(parseJamKeMenit(b.jamMulai)),
          );

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          itemCount: sortedList.length,
          separatorBuilder: (context, index) {
            final jedaLabel = hitungJedaAntarKelas(
              jamSelesaiSebelumnya: sortedList[index].jamSelesai,
              jamMulaiBerikutnya: sortedList[index + 1].jamMulai,
            );
            if (jedaLabel == null) {
              return const SizedBox(height: 12);
            }
            return _JedaAntarKelasPill(label: jedaLabel);
          },
          itemBuilder: (context, index) {
            final matkul = sortedList[index];
            final statusLive = hitungStatusKelasLive(
              jamMulai: matkul.jamMulai,
              jamSelesai: matkul.jamSelesai,
              isSelectedDateToday: isPageDateToday,
              now: currentTime,
            );
            return MatkulCard(
              matkul: matkul,
              statusLive: statusLive,
              onTap: () => onTap(matkul),
              onEdit: () => onEdit(matkul),
              onDelete: () => onDelete(matkul),
            );
          },
        );
      },
    );
  }
}

class _JedaAntarKelasPill extends StatelessWidget {
  const _JedaAntarKelasPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Divider(
              color: colorScheme.outlineVariant,
              thickness: 1,
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Divider(
              color: colorScheme.outlineVariant,
              thickness: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _DaySelectorBar extends StatelessWidget {
  const _DaySelectorBar({
    required this.weekDates,
    required this.selectedHari,
    required this.colorsPerHari,
    required this.onSelectHari,
  });

  final List<DateTime> weekDates;
  final int selectedHari;
  final Map<int, List<int>> colorsPerHari;
  final ValueChanged<int> onSelectHari;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final selectedBg = isDark ? const Color(0xFF0D9488) : colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
      child: Row(
        children: List.generate(7, (index) {
          final hari = index + 1;
          final date = weekDates[index];
          final isSelected = hari == selectedHari;
          final dotColors = colorsPerHari[hari] ?? const <int>[];

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.5),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => onSelectHari(hari),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? selectedBg : colorScheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: isSelected
                        ? null
                        : Border.all(
                            color: colorScheme.outlineVariant
                                .withValues(alpha: 0.4),
                          ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: selectedBg.withValues(alpha: 0.28),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : (isDark
                            ? const []
                            : [
                                BoxShadow(
                                  color: const Color(0xFF0F172A)
                                      .withValues(alpha: 0.04),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ]),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        singkatanHariJadwal[index],
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.fade,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.9)
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${date.day}',
                        maxLines: 1,
                        softWrap: false,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFeatures: AppTheme.tabularFigures,
                          color: isSelected
                              ? Colors.white
                              : colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        height: 7,
                        child: dotColors.isEmpty
                            ? const SizedBox.shrink()
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(
                                  dotColors.length,
                                  (dotIdx) {
                                    final argb = dotColors[dotIdx];
                                    final dotColor = isSelected
                                        ? Colors.white
                                        : (argb == 0
                                            ? colorScheme.primary
                                            : Color(argb));
                                    return Container(
                                      key: ValueKey('day_dot_${hari}_$dotIdx'),
                                      width: 5.5,
                                      height: 5.5,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: dotColor,
                                        shape: BoxShape.circle,
                                      ),
                                    );
                                  },
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _EmptyJadwalView extends StatelessWidget {
  const _EmptyJadwalView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 16, 28, 88),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.event_available_outlined,
                size: 40,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada jadwal kuliah',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Tidak ada mata kuliah pada hari ini. Tekan tombol + untuk menambahkan jadwal baru.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorStateView extends StatelessWidget {
  const _ErrorStateView({required this.onRetry});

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
              'Gagal memuat jadwal kuliah.',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Terjadi kendala saat membaca data lokal. Silakan coba lagi.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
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
