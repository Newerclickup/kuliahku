import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/constants/app_constants.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/utils/formatters.dart';
import 'package:kuliahku/features/keuangan/application/keuangan_exceptions.dart';
import 'package:kuliahku/features/keuangan/application/keuangan_providers.dart';
import 'package:kuliahku/features/keuangan/domain/keuangan_logic.dart';
import 'package:kuliahku/features/keuangan/presentation/widgets/rupiah_input_formatter.dart';
import 'package:material_ui/material_ui.dart';

/// Hasil dari [TransaksiFormSheet].
sealed class TransaksiFormResult {
  const TransaksiFormResult();
}

/// Transaksi berhasil ditambah ([editMode] false) atau diubah ([editMode] true).
final class TransaksiTersimpan extends TransaksiFormResult {
  const TransaksiTersimpan({required this.editMode});

  final bool editMode;
}

/// Pengguna meminta menghapus [data]; penghapusan dilakukan oleh pemanggil.
final class TransaksiDihapus extends TransaksiFormResult {
  const TransaksiDihapus(this.data);

  final TransaksiData data;
}

/// ModalBottomSheet untuk mencatat atau mengubah transaksi (K-01, K-06).
class TransaksiFormSheet extends ConsumerStatefulWidget {
  const TransaksiFormSheet({super.key, this.initial});

  final TransaksiData? initial;

  bool get isEditMode => initial != null;

  @override
  ConsumerState<TransaksiFormSheet> createState() => _TransaksiFormSheetState();
}

class _TransaksiFormSheetState extends ConsumerState<TransaksiFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _jumlahController;
  late final TextEditingController _catatanController;

  late String _jenis;
  String? _kategori;
  late DateTime _tanggal;

  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _jumlahController = TextEditingController(
      text: initial != null ? RupiahInputFormatter.format(initial.jumlah) : '',
    );
    _catatanController = TextEditingController(text: initial?.catatan ?? '');
    _jenis = initial?.jenis ?? AppConstants.jenisKeluar;
    _kategori = initial?.kategori;

    final basis = initial?.tanggal ?? ref.read(keuanganClockProvider)();
    _tanggal = KeuanganLogic.awalHari(basis);
  }

  @override
  void dispose() {
    _jumlahController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    if (_isSubmitting) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Pilih Tanggal',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (picked != null && mounted) {
      setState(() => _tanggal = picked);
    }
  }

  Future<void> _simpan() async {
    if (_isSubmitting) return;
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final jumlah = RupiahInputFormatter.parse(_jumlahController.text)!;
    // Jam mengikuti data asli (edit) atau saat ini (baru) agar urutan dalam sehari wajar.
    final jam = widget.initial?.tanggal ?? ref.read(keuanganClockProvider)();
    final tanggal = DateTime(
      _tanggal.year,
      _tanggal.month,
      _tanggal.day,
      jam.hour,
      jam.minute,
      jam.second,
    );

    setState(() => _isSubmitting = true);
    try {
      final repo = ref.read(keuanganRepositoryProvider);
      if (widget.isEditMode) {
        await repo.ubahTransaksi(
          id: widget.initial!.id,
          jenis: _jenis,
          jumlah: jumlah,
          kategori: _kategori!,
          catatan: _catatanController.text,
          tanggal: tanggal,
        );
      } else {
        await repo.tambahTransaksi(
          jenis: _jenis,
          jumlah: jumlah,
          kategori: _kategori!,
          catatan: _catatanController.text,
          tanggal: tanggal,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(
        TransaksiTersimpan(editMode: widget.isEditMode),
      );
    } on KeuanganValidationException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = 'Transaksi gagal disimpan. Coba lagi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;
    final kategoriList = KeuanganLogic.kategoriUntuk(_jenis);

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
                      widget.isEditMode ? 'Edit Transaksi' : 'Catat Transaksi',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (widget.isEditMode)
                    IconButton(
                      tooltip: 'Hapus',
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(
                                TransaksiDihapus(widget.initial!),
                              ),
                      icon: Icon(
                        Icons.delete_outline,
                        color: colorScheme.error,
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
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: AppConstants.jenisKeluar,
                    label: Text('Pengeluaran'),
                    icon: Icon(Icons.arrow_upward),
                  ),
                  ButtonSegment(
                    value: AppConstants.jenisMasuk,
                    label: Text('Pemasukan'),
                    icon: Icon(Icons.arrow_downward),
                  ),
                ],
                selected: {_jenis},
                onSelectionChanged: _isSubmitting
                    ? null
                    : (selection) {
                        setState(() {
                          _jenis = selection.first;
                          if (!KeuanganLogic.kategoriUntuk(_jenis)
                              .contains(_kategori)) {
                            _kategori = null;
                          }
                        });
                      },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _jumlahController,
                enabled: !_isSubmitting,
                autofocus: !widget.isEditMode,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: const [RupiahInputFormatter()],
                decoration: const InputDecoration(
                  labelText: 'Jumlah *',
                  prefixText: 'Rp ',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                validator: (value) {
                  final jumlah = RupiahInputFormatter.parse(value ?? '');
                  if (jumlah == null) return 'Jumlah wajib diisi.';
                  if (jumlah <= 0) return 'Jumlah harus lebih dari Rp 0.';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: ValueKey('kategori-$_jenis'),
                initialValue: _kategori,
                decoration: const InputDecoration(
                  labelText: 'Kategori *',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: [
                  for (final kategori in kategoriList)
                    DropdownMenuItem<String>(
                      value: kategori,
                      child: Text(kategori),
                    ),
                ],
                onChanged: _isSubmitting
                    ? null
                    : (value) => setState(() => _kategori = value),
                validator: (value) => value == null ? 'Pilih kategori.' : null,
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pilihTanggal,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  child: Text(
                    AppFormatters.formatTanggalLengkap(_tanggal),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _catatanController,
                enabled: !_isSubmitting,
                textInputAction: TextInputAction.done,
                textCapitalization: TextCapitalization.sentences,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Catatan',
                  hintText: 'Contoh: makan siang',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _isSubmitting ? null : _simpan,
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
                            : 'Simpan Transaksi',
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
