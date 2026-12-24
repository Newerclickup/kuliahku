import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_providers.dart';
import 'package:kuliahku/features/tugas/application/tugas_providers.dart';
import 'package:kuliahku/features/tugas/domain/tugas_models.dart';
import 'package:material_ui/material_ui.dart';

/// BottomSheet Filter Mata Kuliah (semester aktif) & Prioritas untuk Daftar Tugas.
class TugasFilterSheet extends ConsumerStatefulWidget {
  const TugasFilterSheet({super.key});

  @override
  ConsumerState<TugasFilterSheet> createState() => _TugasFilterSheetState();
}

class _TugasFilterSheetState extends ConsumerState<TugasFilterSheet> {
  int? _selectedMatkulId;
  bool _hanyaUmum = false;
  PrioritasTugas? _selectedPrioritas;

  @override
  void initState() {
    super.initState();
    final current = ref.read(tugasFilterProvider);
    _selectedMatkulId = current.matkulId;
    _hanyaUmum = current.hanyaUmum;
    _selectedPrioritas = current.prioritas;
  }

  void _apply() {
    ref.read(tugasFilterProvider.notifier).setAdvancedFilter(
          matkulId: _selectedMatkulId,
          hanyaUmum: _hanyaUmum,
          prioritas: _selectedPrioritas,
        );
    Navigator.of(context).pop();
  }

  void _reset() {
    ref.read(tugasFilterProvider.notifier).resetAdvancedFilter();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final activeSemester = ref.watch(activeSemesterProvider);
    final matkulList =
        ref.watch(activeSemesterMatkulProvider).asData?.value ??
            const <MatkulData>[];

    // Pastikan matkul terpilih valid di semester aktif.
    final validMatkulIds = matkulList.map((m) => m.id).toSet();
    final effectiveMatkulId =
        (_selectedMatkulId != null && validMatkulIds.contains(_selectedMatkulId))
            ? _selectedMatkulId
            : null;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Filter Tugas',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Saring berdasarkan mata kuliah Semester $activeSemester & prioritas',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Prioritas',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Semua'),
                  selected: _selectedPrioritas == null,
                  onSelected: (_) {
                    setState(() {
                      _selectedPrioritas = null;
                    });
                  },
                ),
                ...PrioritasTugas.values.map(
                  (p) => ChoiceChip(
                    label: Text(p.label),
                    selected: _selectedPrioritas == p,
                    onSelected: (_) {
                      setState(() {
                        _selectedPrioritas = p;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Mata Kuliah (Semester $activeSemester)',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Semua Matkul'),
                  selected: !_hanyaUmum && effectiveMatkulId == null,
                  onSelected: (_) {
                    setState(() {
                      _hanyaUmum = false;
                      _selectedMatkulId = null;
                    });
                  },
                ),
                ChoiceChip(
                  label: const Text('Umum'),
                  selected: _hanyaUmum,
                  onSelected: (_) {
                    setState(() {
                      _hanyaUmum = true;
                      _selectedMatkulId = null;
                    });
                  },
                ),
                ...matkulList.map(
                  (matkul) => ChoiceChip(
                    avatar: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Color(matkul.warna),
                        shape: BoxShape.circle,
                      ),
                    ),
                    label: Text(
                      matkul.nama,
                      overflow: TextOverflow.ellipsis,
                    ),
                    selected: !_hanyaUmum && effectiveMatkulId == matkul.id,
                    onSelected: (_) {
                      setState(() {
                        _hanyaUmum = false;
                        _selectedMatkulId = matkul.id;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _reset,
                    child: const Text('Reset Filter'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _apply,
                    child: const Text('Terapkan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
