import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/tugas/application/tugas_providers.dart';
import 'package:kuliahku/features/tugas/data/tugas_repository.dart';
import 'package:material_ui/material_ui.dart';

class TugasScreen extends ConsumerWidget {
  const TugasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final filteredTugas = ref.watch(filteredTugasProvider);
    final allTugasAsync = ref.watch(allTugasStreamProvider);
    final selectedStatus = ref.watch(filterStatusTugasProvider);
    final matkulListAsync = ref.watch(allMatkulForTugasProvider);
    final selectedMatkulId = ref.watch(filterMatkulTugasProvider);
    final selectedPrioritas = ref.watch(filterPrioritasTugasProvider);

    final totalBelumSelesai = allTugasAsync.maybeWhen(
      data: (list) => list.where((e) => !e.tugas.selesai).length,
      orElse: () => 0,
    );
    final totalSelesai = allTugasAsync.maybeWhen(
      data: (list) => list.where((e) => e.tugas.selesai).length,
      orElse: () => 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tugas'),
        actions: [
          if (selectedMatkulId != null || selectedPrioritas != null)
            TextButton(
              onPressed: () {
                ref.read(filterMatkulTugasProvider.notifier).setMatkul(null);
                ref
                    .read(filterPrioritasTugasProvider.notifier)
                    .setPrioritas(null);
              },
              child: const Text('Reset'),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTugasForm(context, ref),
        tooltip: 'Tambah Tugas',
        child: const Icon(Icons.add),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sub-info ringkasan gaya tab Jadwal ("0 SKS • 0 Matkul")
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$totalBelumSelesai Aktif',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$totalBelumSelesai Belum Selesai • $totalSelesai Selesai',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          // Bilah Pencarian
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              style: theme.textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Cari judul tugas...',
                hintStyle: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  size: 20,
                  color: colorScheme.onSurfaceVariant,
                ),
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colorScheme.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colorScheme.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
                ),
                isDense: true,
              ),
              onChanged: (val) =>
                  ref.read(searchTugasQueryProvider.notifier).setQuery(val),
            ),
          ),

          // Filter Status (Segmented gaya Profil: Sistem / Terang / Gelap)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<FilterStatusTugas>(
                showSelectedIcon: false,
                style: ButtonStyle(
                  textStyle: WidgetStatePropertyAll(
                    theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                segments: const [
                  ButtonSegment(
                    value: FilterStatusTugas.belumSelesai,
                    label: Text('Belum Selesai'),
                  ),
                  ButtonSegment(
                    value: FilterStatusTugas.semua,
                    label: Text('Semua'),
                  ),
                  ButtonSegment(
                    value: FilterStatusTugas.selesai,
                    label: Text('Selesai'),
                  ),
                ],
                selected: {selectedStatus},
                onSelectionChanged: (selection) {
                  ref
                      .read(filterStatusTugasProvider.notifier)
                      .setStatus(selection.first);
                },
              ),
            ),
          ),

          // Filter Lanjutan: Mata Kuliah & Prioritas
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: matkulListAsync.when(
                    data: (matkuls) => _CompactDropdown<int?>(
                      value: selectedMatkulId,
                      hint: 'Semua Matkul',
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text(
                            'Semua Matkul',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ...matkuls.map(
                          (m) => DropdownMenuItem<int?>(
                            value: m.id,
                            child: Text(
                              m.nama,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (val) => ref
                          .read(filterMatkulTugasProvider.notifier)
                          .setMatkul(val),
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CompactDropdown<int?>(
                    value: selectedPrioritas,
                    hint: 'Semua Prioritas',
                    items: const [
                      DropdownMenuItem<int?>(
                        value: null,
                        child: Text('Semua Prioritas'),
                      ),
                      DropdownMenuItem<int?>(value: 3, child: Text('Tinggi')),
                      DropdownMenuItem<int?>(value: 2, child: Text('Sedang')),
                      DropdownMenuItem<int?>(value: 1, child: Text('Rendah')),
                    ],
                    onChanged: (val) => ref
                        .read(filterPrioritasTugasProvider.notifier)
                        .setPrioritas(val),
                  ),
                ),
              ],
            ),
          ),

          // Daftar Tugas / Empty State
          Expanded(
            child: filteredTugas.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Text(
                  'Terjadi kesalahan: $err',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
              ),
              data: (list) {
                if (list.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer
                                  .withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              Icons.assignment_turned_in_outlined,
                              size: 40,
                              color: colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Belum ada tugas',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tidak ada tugas pada kategori ini. Tekan tombol + untuk menambahkan tugas baru.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final item = list[index];
                    return _TugasItemCard(
                      item: item,
                      onTap: () =>
                          _showTugasForm(context, ref, existing: item.tugas),
                      onToggleSelesai: (val) => ref
                          .read(tugasRepositoryProvider)
                          .toggleSelesai(item.tugas.id, val),
                      onDelete: () async {
                        final deletedData = item.tugas;
                        await ref
                            .read(tugasRepositoryProvider)
                            .deleteTugas(deletedData.id);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).clearSnackBars();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                                Text('Tugas "${deletedData.judul}" dihapus'),
                            action: SnackBarAction(
                              label: 'Batalkan',
                              onPressed: () {
                                ref
                                    .read(tugasRepositoryProvider)
                                    .restoreTugas(deletedData);
                              },
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showTugasForm(BuildContext context, WidgetRef ref,
      {TugasData? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _FormTugasSheet(existing: existing),
    );
  }
}

class _CompactDropdown<T> extends StatelessWidget {
  final T value;
  final String hint;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  const _CompactDropdown({
    required this.value,
    required this.hint,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          isDense: true,
          hint: Text(
            hint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurface,
          ),
          dropdownColor: colorScheme.surfaceContainerHigh,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: colorScheme.onSurfaceVariant,
          ),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _TugasItemCard extends StatelessWidget {
  final TugasWithMatkul item;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggleSelesai;
  final VoidCallback onDelete;

  const _TugasItemCard({
    required this.item,
    required this.onTap,
    required this.onToggleSelesai,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final tugas = item.tugas;
    final matkul = item.matkul;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final now = DateTime.now();

    final isTerlambat = !tugas.selesai && tugas.deadline.isBefore(now);
    final isMendesak = !tugas.selesai &&
        !isTerlambat &&
        tugas.deadline.difference(now).inMinutes <= 24 * 60;

    final formattedDate =
        DateFormat('EEE, d MMM yyyy • HH:mm', 'id_ID').format(tugas.deadline);
    final accentColor = matkul != null
        ? Color(matkul.warna)
        : (isTerlambat ? colorScheme.error : colorScheme.primary);

    return Dismissible(
      key: ValueKey(tugas.id),
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.green.shade600,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerLeft,
        child: const Icon(Icons.check_circle_outline, color: Colors.white),
      ),
      secondaryBackground: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: colorScheme.error,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        child: Icon(Icons.delete_outline, color: colorScheme.onError),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          onToggleSelesai(!tugas.selesai);
          return false;
        }
        return true;
      },
      onDismissed: (direction) {
        if (direction == DismissDirection.endToStart) {
          onDelete();
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 14, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Garis aksen kiri gaya kartu Jadwal Kuliah
                Container(
                  width: 3.5,
                  height: 54,
                  margin: const EdgeInsets.only(top: 4, right: 4),
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Checkbox(
                  value: tugas.selesai,
                  onChanged: (val) {
                    if (val != null) onToggleSelesai(val);
                  },
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tugas.judul,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration: tugas.selesai
                              ? TextDecoration.lineThrough
                              : null,
                          color: tugas.selesai
                              ? colorScheme.onSurfaceVariant
                              : colorScheme.onSurface,
                        ),
                      ),
                      if (tugas.deskripsi != null &&
                          tugas.deskripsi!.trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          tugas.deskripsi!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule,
                            size: 14,
                            color: isTerlambat
                                ? colorScheme.error
                                : colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            formattedDate,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isTerlambat
                                  ? colorScheme.error
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (matkul != null)
                            _BadgeChip(
                              label: matkul.nama,
                              color: Color(matkul.warna),
                            ),
                          _PrioritasBadge(prioritas: tugas.prioritas),
                          if (isTerlambat)
                            _BadgeChip(
                              label: 'Terlambat',
                              color: colorScheme.error,
                            ),
                          if (isMendesak)
                            const _BadgeChip(
                              label: 'Mendesak',
                              color: Colors.orange,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  final String label;
  final Color color;

  const _BadgeChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
      ),
    );
  }
}

class _PrioritasBadge extends StatelessWidget {
  final int prioritas;
  const _PrioritasBadge({required this.prioritas});

  @override
  Widget build(BuildContext context) {
    switch (prioritas) {
      case 3:
        return const _BadgeChip(label: 'Tinggi', color: Colors.deepOrange);
      case 1:
        return const _BadgeChip(label: 'Rendah', color: Colors.blueGrey);
      default:
        return const _BadgeChip(label: 'Sedang', color: Colors.blue);
    }
  }
}

class _FormTugasSheet extends ConsumerStatefulWidget {
  final TugasData? existing;
  const _FormTugasSheet({this.existing});

  @override
  ConsumerState<_FormTugasSheet> createState() => _FormTugasSheetState();
}

class _FormTugasSheetState extends ConsumerState<_FormTugasSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulController;
  late final TextEditingController _deskripsiController;
  int? _selectedMatkulId;
  late DateTime _selectedDeadline;
  late int _selectedPrioritas;
  int? _selectedPengingatMenit;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _judulController = TextEditingController(text: e?.judul ?? '');
    _deskripsiController = TextEditingController(text: e?.deskripsi ?? '');
    _selectedMatkulId = e?.matkulId;
    _selectedDeadline =
        e?.deadline ?? DateTime.now().add(const Duration(days: 1));
    _selectedPrioritas = e?.prioritas ?? 2;
    _selectedPengingatMenit = e?.pengingatMenit;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDeadline,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDeadline),
    );
    if (time == null) return;

    setState(() {
      _selectedDeadline = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final repo = ref.read(tugasRepositoryProvider);
    final judul = _judulController.text.trim();
    final deskripsi = _deskripsiController.text.trim().isEmpty
        ? null
        : _deskripsiController.text.trim();

    if (widget.existing == null) {
      await repo.insertTugas(
        judul: judul,
        deskripsi: deskripsi,
        matkulId: _selectedMatkulId,
        deadline: _selectedDeadline,
        prioritas: _selectedPrioritas,
        pengingatMenit: _selectedPengingatMenit,
      );
    } else {
      await repo.updateTugas(
        widget.existing!.copyWith(
          judul: judul,
          deskripsi: Value(deskripsi),
          matkulId: Value(_selectedMatkulId),
          deadline: _selectedDeadline,
          prioritas: _selectedPrioritas,
          pengingatMenit: Value(_selectedPengingatMenit),
        ),
      );
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final matkulsAsync = ref.watch(allMatkulForTugasProvider);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.existing == null
                        ? 'Tambah Tugas Baru'
                        : 'Ubah Tugas',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _judulController,
                decoration: InputDecoration(
                  labelText: 'Judul Tugas *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Judul tugas wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _deskripsiController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Deskripsi (opsional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              matkulsAsync.when(
                data: (matkuls) => DropdownButtonFormField<int?>(
                  initialValue: matkuls.any((m) => m.id == _selectedMatkulId)
                      ? _selectedMatkulId
                      : null,
                  dropdownColor: colorScheme.surfaceContainerHigh,
                  decoration: InputDecoration(
                    labelText: 'Mata Kuliah',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Tanpa Mata Kuliah'),
                    ),
                    ...matkuls.map(
                      (m) => DropdownMenuItem<int?>(
                        value: m.id,
                        child: Text(m.nama),
                      ),
                    ),
                  ],
                  onChanged: (val) => setState(() => _selectedMatkulId = val),
                ),
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => const Text('Gagal memuat mata kuliah'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _pickDeadline,
                icon: const Icon(Icons.calendar_today, size: 18),
                label: Text(
                  'Deadline: ${DateFormat('EEEE, d MMM yyyy • HH:mm', 'id_ID').format(_selectedDeadline)}',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _selectedPrioritas,
                dropdownColor: colorScheme.surfaceContainerHigh,
                decoration: InputDecoration(
                  labelText: 'Tingkat Prioritas',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('Rendah')),
                  DropdownMenuItem(value: 2, child: Text('Sedang')),
                  DropdownMenuItem(value: 3, child: Text('Tinggi')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedPrioritas = val);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int?>(
                initialValue: _selectedPengingatMenit,
                dropdownColor: colorScheme.surfaceContainerHigh,
                decoration: InputDecoration(
                  labelText: 'Pengingat Tenggat',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: const [
                  DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Tanpa pengingat'),
                  ),
                  DropdownMenuItem<int?>(
                    value: 60,
                    child: Text('1 jam sebelum'),
                  ),
                  DropdownMenuItem<int?>(
                    value: 1440,
                    child: Text('1 hari sebelum'),
                  ),
                ],
                onChanged: (val) =>
                    setState(() => _selectedPengingatMenit = val),
              ),
              const SizedBox(height: 20),
              FilledButton(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _save,
                child: Text(
                  widget.existing == null
                      ? 'Simpan Tugas'
                      : 'Simpan Perubahan',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}