import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/constants/app_constants.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/utils/formatters.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_providers.dart';
import 'package:kuliahku/features/tugas/application/tugas_exceptions.dart';
import 'package:kuliahku/features/tugas/application/tugas_providers.dart';
import 'package:kuliahku/features/tugas/domain/tugas_logic.dart';
import 'package:kuliahku/features/tugas/domain/tugas_models.dart';
import 'package:material_ui/material_ui.dart';

/// ModalBottomSheet Form Tambah & Edit Tugas Kuliah.
class TugasFormSheet extends ConsumerStatefulWidget {
  const TugasFormSheet({
    super.key,
    required this.defaultSemester,
    this.initialTugas,
  });

  final int defaultSemester;
  final Tugas? initialTugas;

  bool get isEditMode => initialTugas != null;

  @override
  ConsumerState<TugasFormSheet> createState() => _TugasFormSheetState();
}

class _TugasFormSheetState extends ConsumerState<TugasFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulController;
  late final TextEditingController _deskripsiController;

  late int _selectedSemester;
  late int? _selectedMatkulId;
  late JenisTugas _selectedJenis;
  late PrioritasTugas _selectedPrioritas;
  late StatusTugas _selectedStatus;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late int? _selectedPengingatMenit;

  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialTugas;
    final now = ref.read(nowClockProvider)();
    final initialDeadline = initial?.deadline ?? defaultDeadlineTugas(now);

    _judulController = TextEditingController(text: initial?.judul ?? '');
    _deskripsiController =
        TextEditingController(text: initial?.deskripsi ?? '');

    _selectedSemester = initial?.semester ?? widget.defaultSemester;
    _selectedMatkulId = initial?.matkulId;
    _selectedJenis = initial?.jenis ?? JenisTugas.tugas;
    _selectedPrioritas = initial?.prioritas ?? PrioritasTugas.sedang;
    _selectedStatus = initial?.status ?? StatusTugas.belumMulai;
    _selectedDate = DateTime(
      initialDeadline.year,
      initialDeadline.month,
      initialDeadline.day,
    );
    _selectedTime = TimeOfDay(
      hour: initialDeadline.hour,
      minute: initialDeadline.minute,
    );
    // Default saat Tambah: H-1 (1440 menit); saat Edit: mengikuti nilai DB.
    _selectedPengingatMenit = initial != null ? initial.pengingatMenit : 1440;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  DateTime get _combinedDeadline => DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

  Future<void> _pickDate() async {
    if (_isSubmitting) return;
    final firstDate = DateTime(2020);
    final lastDate = DateTime(2035);
    final initialDate = _selectedDate.isBefore(firstDate)
        ? firstDate
        : (_selectedDate.isAfter(lastDate) ? lastDate : _selectedDate);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      locale: const Locale('id', 'ID'),
      helpText: 'Pilih Tanggal Deadline',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _pickTime() async {
    if (_isSubmitting) return;
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      helpText: 'Pilih Jam Deadline',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(alwaysUse24HourFormat: true),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    setState(() {
      _errorMessage = null;
    });

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final controller = ref.read(tugasActionProvider.notifier);
      final TugasSaveResult result;
      if (widget.isEditMode) {
        result = await controller.ubahTugas(
          id: widget.initialTugas!.id,
          semester: _selectedSemester,
          matkulId: _selectedMatkulId,
          judul: _judulController.text,
          deskripsi: _deskripsiController.text,
          jenis: _selectedJenis,
          prioritas: _selectedPrioritas,
          status: _selectedStatus,
          deadline: _combinedDeadline,
          pengingatMenit: _selectedPengingatMenit,
        );
      } else {
        result = await controller.tambahTugas(
          semester: _selectedSemester,
          matkulId: _selectedMatkulId,
          judul: _judulController.text,
          deskripsi: _deskripsiController.text,
          jenis: _selectedJenis,
          prioritas: _selectedPrioritas,
          status: _selectedStatus,
          deadline: _combinedDeadline,
          pengingatMenit: _selectedPengingatMenit,
        );
      }

      if (mounted) {
        Navigator.of(context).pop(result);
      }
    } on TugasValidationException catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Gagal menyimpan tugas. Silakan coba lagi.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;

    final allMatkul =
        ref.watch(allMatkulProvider).asData?.value ?? const <MatkulData>[];
    final semesterMatkul = allMatkul
        .where((m) => m.semester == _selectedSemester)
        .toList(growable: false);
    final validMatkulIds = semesterMatkul.map((m) => m.id).toSet();
    final effectiveMatkulId =
        (_selectedMatkulId != null && validMatkulIds.contains(_selectedMatkulId))
            ? _selectedMatkulId
            : null;

    final dateText = AppFormatters.formatTanggalSingkat(_selectedDate);
    final timeText =
        AppFormatters.formatJamPad(_selectedTime.hour, _selectedTime.minute);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 10, 20, 20 + viewInsetsBottom),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.isEditMode ? 'Edit Tugas' : 'Tambah Tugas',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    onPressed: _isSubmitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 20,
                        color: colorScheme.onErrorContainer,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              // Judul Tugas
              TextFormField(
                controller: _judulController,
                enabled: !_isSubmitting,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Judul Tugas *',
                  hintText: 'Contoh: Laporan Praktikum Basis Data',
                  prefixIcon: Icon(Icons.assignment_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Judul tugas wajib diisi.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              // Mata Kuliah dropdown (di semester terpilih + opsi Umum)
              DropdownButtonFormField<int?>(
                key: ValueKey('matkul_dropdown_sem_$_selectedSemester'),
                initialValue: effectiveMatkulId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Mata Kuliah',
                  prefixIcon: Icon(Icons.book_outlined),
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text(
                      'Tanpa Mata Kuliah (Umum)',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ...semesterMatkul.map(
                    (matkul) => DropdownMenuItem<int?>(
                      value: matkul.id,
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Color(matkul.warna),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              matkul.nama,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                onChanged: _isSubmitting
                    ? null
                    : (value) {
                        setState(() {
                          _selectedMatkulId = value;
                        });
                      },
              ),
              const SizedBox(height: 14),
              // Deadline (Tanggal + Jam)
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: _PickerTile(
                      label: 'Tanggal Deadline',
                      icon: Icons.calendar_today_outlined,
                      value: dateText,
                      onTap: _isSubmitting ? null : _pickDate,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: _PickerTile(
                      label: 'Jam',
                      icon: Icons.access_time_outlined,
                      value: timeText,
                      onTap: _isSubmitting ? null : _pickTime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Jenis Tugas
              Text(
                'Jenis Tugas',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: JenisTugas.values.map((jenis) {
                  return ChoiceChip(
                    label: Text(jenis.label),
                    selected: _selectedJenis == jenis,
                    onSelected: _isSubmitting
                        ? null
                        : (_) {
                            setState(() {
                              _selectedJenis = jenis;
                            });
                          },
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              // Prioritas
              Text(
                'Prioritas',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: PrioritasTugas.values.map((prioritas) {
                  return ChoiceChip(
                    label: Text(prioritas.label),
                    selected: _selectedPrioritas == prioritas,
                    onSelected: _isSubmitting
                        ? null
                        : (_) {
                            setState(() {
                              _selectedPrioritas = prioritas;
                            });
                          },
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              // Pengingat Deadline
              Text(
                'Pengingat Deadline',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.opsiPengingatTugas.map((menit) {
                  return ChoiceChip(
                    label: Text(formatLabelPengingatTugas(menit)),
                    selected: _selectedPengingatMenit == menit,
                    onSelected: _isSubmitting
                        ? null
                        : (_) {
                            setState(() {
                              _selectedPengingatMenit = menit;
                            });
                          },
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              // Status
              Text(
                'Status',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: StatusTugas.values.map((status) {
                  return ChoiceChip(
                    label: Text(status.label),
                    selected: _selectedStatus == status,
                    onSelected: _isSubmitting
                        ? null
                        : (_) {
                            setState(() {
                              _selectedStatus = status;
                            });
                          },
                  );
                }).toList(),
              ),
              if (widget.isEditMode) ...[
                const SizedBox(height: 14),
                DropdownButtonFormField<int>(
                  initialValue: _selectedSemester,
                  decoration: const InputDecoration(
                    labelText: 'Semester',
                    prefixIcon: Icon(Icons.school_outlined),
                  ),
                  items: List.generate(
                    14,
                    (index) => DropdownMenuItem<int>(
                      value: index + 1,
                      child: Text('Semester ${index + 1}'),
                    ),
                  ),
                  onChanged: _isSubmitting
                      ? null
                      : (value) {
                          if (value != null && value != _selectedSemester) {
                            setState(() {
                              _selectedSemester = value;
                              _selectedMatkulId = null;
                            });
                          }
                        },
                ),
              ],
              const SizedBox(height: 14),
              // Deskripsi (Opsional)
              TextFormField(
                controller: _deskripsiController,
                enabled: !_isSubmitting,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi (Opsional)',
                  hintText: 'Catatan tambahan, link referensi, format file...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 22),
              FilledButton(
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.onPrimary,
                        ),
                      )
                    : Text(
                        widget.isEditMode
                            ? 'Simpan Perubahan'
                            : 'Simpan Tugas',
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.label,
    required this.icon,
    required this.value,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 18),
        ),
        child: Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
