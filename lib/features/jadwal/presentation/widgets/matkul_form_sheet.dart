import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/constants/app_constants.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/utils/formatters.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_exceptions.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_logic.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_providers.dart';
import 'package:kuliahku/features/profil/application/profil_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Palet warna preset harmonis untuk kartu mata kuliah (nyaman di Light & Dark mode).
const List<Color> matkulColorPalette = [
  Color(0xFF1D4ED8), // Biru
  Color(0xFF0F766E), // Teal
  Color(0xFF15803D), // Hijau
  Color(0xFFD97706), // Amber
  Color(0xFFDC2626), // Merah
  Color(0xFF7C3AED), // Ungu
  Color(0xFF4338CA), // Indigo
  Color(0xFFBE185D), // Rose
];

/// ModalBottomSheet untuk menambah atau mengedit mata kuliah.
/// Mengembalikan [JadwalSaveResult] jika berhasil disimpan, atau `null` jika dibatalkan.
class MatkulFormSheet extends ConsumerStatefulWidget {
  const MatkulFormSheet({
    super.key,
    required this.defaultHari,
    required this.defaultSemester,
    this.initialMatkul,
  });

  final int defaultHari;
  final int defaultSemester;
  final MatkulData? initialMatkul;

  bool get isEditMode => initialMatkul != null;

  @override
  ConsumerState<MatkulFormSheet> createState() => _MatkulFormSheetState();
}

class _MatkulFormSheetState extends ConsumerState<MatkulFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _dosenController;
  late final TextEditingController _ruanganController;
  late final TextEditingController _totalPertemuanController;
  late final TextEditingController _minKehadiranController;

  late int _selectedHari;
  late int _selectedSemester;
  late int _selectedSks;
  late TimeOfDay _jamMulai;
  late TimeOfDay _jamSelesai;
  late int _selectedWarnaArgb;
  late int? _selectedPengingatMenit;

  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialMatkul;
    _namaController = TextEditingController(text: initial?.nama ?? '');
    _dosenController = TextEditingController(text: initial?.dosen ?? '');
    _ruanganController = TextEditingController(text: initial?.ruangan ?? '');
    _totalPertemuanController = TextEditingController(
      text: '${initial?.totalPertemuan ?? 16}',
    );
    _minKehadiranController = TextEditingController(
      text: '${initial?.minKehadiranPersen ?? 75}',
    );

    _selectedHari = initial?.hari ?? widget.defaultHari;
    _selectedSemester = initial?.semester ?? widget.defaultSemester;
    _selectedSks = initial?.sks ?? 3;
    _jamMulai = initial != null
        ? _parseTimeOfDay(initial.jamMulai)
        : const TimeOfDay(hour: 8, minute: 0);
    _jamSelesai = initial != null
        ? _parseTimeOfDay(initial.jamSelesai)
        : const TimeOfDay(hour: 9, minute: 40);
    _selectedWarnaArgb = initial?.warna ?? matkulColorPalette.first.toARGB32();
    // Default saat Tambah: mengikuti preferensi profil; saat Edit: sesuai data database (null = Mati).
    _selectedPengingatMenit = initial != null
        ? initial.pengingatMenit
        : ref.read(defaultReminderProvider);
  }

  @override
  void dispose() {
    _namaController.dispose();
    _dosenController.dispose();
    _ruanganController.dispose();
    _totalPertemuanController.dispose();
    _minKehadiranController.dispose();
    super.dispose();
  }

  TimeOfDay _parseTimeOfDay(String hhmm) {
    final totalMenit = parseJamKeMenit(hhmm);
    return TimeOfDay(hour: totalMenit ~/ 60, minute: totalMenit % 60);
  }

  String _formatTimeOfDay(TimeOfDay time) {
    return AppFormatters.formatJamPad(time.hour, time.minute);
  }

  Future<void> _pickTime({required bool isMulai}) async {
    if (_isSubmitting) return;
    final initialTime = isMulai ? _jamMulai : _jamSelesai;

    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      helpText: isMulai ? 'Pilih Jam Mulai' : 'Pilih Jam Selesai',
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
        if (isMulai) {
          _jamMulai = picked;
        } else {
          _jamSelesai = picked;
        }
        _errorMessage = null;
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

    final totalPertemuan = int.tryParse(_totalPertemuanController.text.trim());
    final minKehadiran = int.tryParse(_minKehadiranController.text.trim());
    if (totalPertemuan == null || minKehadiran == null) {
      setState(() {
        _errorMessage = 'Total pertemuan dan minimal kehadiran harus berupa angka.';
      });
      return;
    }

    final jamMulaiStr = _formatTimeOfDay(_jamMulai);
    final jamSelesaiStr = _formatTimeOfDay(_jamSelesai);

    setState(() {
      _isSubmitting = true;
    });

    try {
      final controller = ref.read(jadwalActionProvider.notifier);
      final JadwalSaveResult result;
      if (widget.isEditMode) {
        result = await controller.ubahMatkul(
          id: widget.initialMatkul!.id,
          nama: _namaController.text,
          dosen: _dosenController.text,
          ruangan: _ruanganController.text,
          hari: _selectedHari,
          jamMulai: jamMulaiStr,
          jamSelesai: jamSelesaiStr,
          warna: _selectedWarnaArgb,
          pengingatMenit: _selectedPengingatMenit,
          semester: _selectedSemester,
          sks: _selectedSks,
          totalPertemuan: totalPertemuan,
          minKehadiranPersen: minKehadiran,
        );
      } else {
        result = await controller.tambahMatkul(
          nama: _namaController.text,
          dosen: _dosenController.text,
          ruangan: _ruanganController.text,
          hari: _selectedHari,
          jamMulai: jamMulaiStr,
          jamSelesai: jamSelesaiStr,
          warna: _selectedWarnaArgb,
          pengingatMenit: _selectedPengingatMenit,
          semester: _selectedSemester,
          sks: _selectedSks,
          totalPertemuan: totalPertemuan,
          minKehadiranPersen: minKehadiran,
        );
      }

      if (mounted) {
        Navigator.of(context).pop(result);
      }
    } on JadwalValidationException catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Gagal menyimpan jadwal kuliah. Silakan coba lagi.';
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

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + viewInsetsBottom),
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
                      widget.isEditMode
                          ? 'Edit Mata Kuliah'
                          : 'Tambah Mata Kuliah',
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
              TextFormField(
                controller: _namaController,
                enabled: !_isSubmitting,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama Mata Kuliah *',
                  hintText: 'Contoh: Pemrograman Aplikasi Mobile',
                  prefixIcon: Icon(Icons.book_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama mata kuliah wajib diisi.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dosenController,
                enabled: !_isSubmitting,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Dosen (Opsional)',
                  hintText: 'Contoh: Dr. Budi Santoso',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ruanganController,
                enabled: !_isSubmitting,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Ruangan (Opsional)',
                  hintText: 'Contoh: Lab R.302',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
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
                              if (value != null) {
                                setState(() {
                                  _selectedSemester = value;
                                  _errorMessage = null;
                                });
                              }
                            },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: _selectedSks,
                      decoration: const InputDecoration(
                        labelText: 'SKS',
                        prefixIcon: Icon(Icons.auto_stories_outlined),
                      ),
                      items: List.generate(
                        6,
                        (index) => DropdownMenuItem<int>(
                          value: index + 1,
                          child: Text('${index + 1} SKS'),
                        ),
                      ),
                      onChanged: _isSubmitting
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedSks = value;
                                });
                              }
                            },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _selectedHari,
                decoration: const InputDecoration(
                  labelText: 'Hari Kuliah',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
                items: AppConstants.namaHari.entries
                    .map(
                      (entry) => DropdownMenuItem<int>(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                    )
                    .toList(),
                onChanged: _isSubmitting
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() {
                            _selectedHari = value;
                            _errorMessage = null;
                          });
                        }
                      },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _TimePickerTile(
                      label: 'Jam Mulai',
                      value: _formatTimeOfDay(_jamMulai),
                      onTap:
                          _isSubmitting ? null : () => _pickTime(isMulai: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TimePickerTile(
                      label: 'Jam Selesai',
                      value: _formatTimeOfDay(_jamSelesai),
                      onTap: _isSubmitting
                          ? null
                          : () => _pickTime(isMulai: false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _totalPertemuanController,
                      enabled: !_isSubmitting,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Total Pertemuan',
                        hintText: '16',
                      ),
                      validator: (value) {
                        final parsed = int.tryParse(value?.trim() ?? '');
                        if (parsed == null || parsed < 1 || parsed > 32) {
                          return '1–32';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _minKehadiranController,
                      enabled: !_isSubmitting,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Min. Kehadiran (%)',
                        hintText: '75',
                        suffixText: '%',
                      ),
                      validator: (value) {
                        final parsed = int.tryParse(value?.trim() ?? '');
                        if (parsed == null || parsed < 1 || parsed > 100) {
                          return '1–100%';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Pengingat Sebelum Kelas',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.opsiPengingatJadwal.map((menit) {
                  final isSelected = _selectedPengingatMenit == menit;
                  final label = menit == null ? 'Mati' : '$menit mnt';
                  return ChoiceChip(
                    label: Text(label),
                    selected: isSelected,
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
              const SizedBox(height: 16),
              Text(
                'Warna Penanda',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: matkulColorPalette.map((color) {
                  final argb = color.toARGB32();
                  final isSelected = _selectedWarnaArgb == argb;
                  final checkColor =
                      ThemeData.estimateBrightnessForColor(color) ==
                              Brightness.dark
                          ? Colors.white
                          : Colors.black;

                  return InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: _isSubmitting
                        ? null
                        : () {
                            setState(() {
                              _selectedWarnaArgb = argb;
                            });
                          },
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(
                                color: colorScheme.onSurface,
                                width: 2.5,
                              )
                            : null,
                      ),
                      child: isSelected
                          ? Icon(Icons.check, size: 20, color: checkColor)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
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
                            : 'Simpan Mata Kuliah',
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimePickerTile extends StatelessWidget {
  const _TimePickerTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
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
          prefixIcon: const Icon(Icons.access_time_outlined, size: 20),
        ),
        child: Text(
          value,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
