import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/utils/formatters.dart';
import 'package:kuliahku/features/keuangan/application/keuangan_exceptions.dart';
import 'package:kuliahku/features/keuangan/application/keuangan_providers.dart';
import 'package:kuliahku/features/keuangan/presentation/widgets/rupiah_input_formatter.dart';
import 'package:material_ui/material_ui.dart';

/// ModalBottomSheet untuk mengatur budget bulanan (K-05).
/// Mengembalikan pesan hasil (`String`) jika disimpan/dihapus, atau `null` jika dibatalkan.
class BudgetFormSheet extends ConsumerStatefulWidget {
  const BudgetFormSheet({
    super.key,
    required this.bulan,
    required this.budgetSaatIni,
  });

  final DateTime bulan;

  /// `null` atau 0 jika budget bulan ini belum diatur.
  final int? budgetSaatIni;

  @override
  ConsumerState<BudgetFormSheet> createState() => _BudgetFormSheetState();
}

class _BudgetFormSheetState extends ConsumerState<BudgetFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _jumlahController;

  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _sudahAda =>
      widget.budgetSaatIni != null && widget.budgetSaatIni! > 0;

  @override
  void initState() {
    super.initState();
    _jumlahController = TextEditingController(
      text: _sudahAda ? RupiahInputFormatter.format(widget.budgetSaatIni!) : '',
    );
  }

  @override
  void dispose() {
    _jumlahController.dispose();
    super.dispose();
  }

  Future<void> _jalankan(
    Future<void> Function() aksi,
    String pesanBerhasil,
  ) async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      await aksi();
      if (!mounted) return;
      Navigator.of(context).pop(pesanBerhasil);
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
        _errorMessage = 'Budget gagal disimpan. Coba lagi.';
      });
    }
  }

  Future<void> _simpan() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final jumlah = RupiahInputFormatter.parse(_jumlahController.text)!;
    await _jalankan(
      () => ref.read(keuanganRepositoryProvider).setBudget(widget.bulan, jumlah),
      'Budget disimpan.',
    );
  }

  Future<void> _hapus() {
    return _jalankan(
      () => ref.read(keuanganRepositoryProvider).hapusBudget(widget.bulan),
      'Budget dihapus.',
    );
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
                      'Budget ${AppFormatters.formatBulanTahun(widget.bulan)}',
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
                  child: Text(
                    _errorMessage!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              TextFormField(
                controller: _jumlahController,
                enabled: !_isSubmitting,
                autofocus: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: const [RupiahInputFormatter()],
                onFieldSubmitted: (_) => _simpan(),
                decoration: const InputDecoration(
                  labelText: 'Batas pengeluaran *',
                  prefixText: 'Rp ',
                  prefixIcon: Icon(Icons.savings_outlined),
                ),
                validator: (value) {
                  final jumlah = RupiahInputFormatter.parse(value ?? '');
                  if (jumlah == null) return 'Jumlah budget wajib diisi.';
                  if (jumlah <= 0) return 'Budget harus lebih dari Rp 0.';
                  return null;
                },
              ),
              const SizedBox(height: 16),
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
                    : const Text('Simpan Budget'),
              ),
              if (_sudahAda) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _isSubmitting ? null : _hapus,
                  style: TextButton.styleFrom(
                    foregroundColor: colorScheme.error,
                  ),
                  child: const Text('Hapus Budget'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
