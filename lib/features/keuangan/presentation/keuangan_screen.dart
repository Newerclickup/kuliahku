import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/keuangan/application/keuangan_providers.dart';
import 'package:kuliahku/features/keuangan/presentation/widgets/budget_card.dart';
import 'package:kuliahku/features/keuangan/presentation/widgets/budget_form_sheet.dart';
import 'package:kuliahku/features/keuangan/presentation/widgets/bulan_navigator.dart';
import 'package:kuliahku/features/keuangan/presentation/widgets/grafik_kategori_card.dart';
import 'package:kuliahku/features/keuangan/presentation/widgets/ringkasan_card.dart';
import 'package:kuliahku/features/keuangan/presentation/widgets/transaksi_form_sheet.dart';
import 'package:kuliahku/features/keuangan/presentation/widgets/transaksi_list.dart';
import 'package:material_ui/material_ui.dart';

/// Halaman Keuangan (`/keuangan`).
class KeuanganScreen extends ConsumerWidget {
  const KeuanganScreen({super.key});

  void _showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
    SnackBarAction? action,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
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
          action: action,
        ),
      );
  }

  Future<void> _bukaForm(
    BuildContext context,
    WidgetRef ref, {
    TransaksiData? initial,
  }) async {
    final hasil = await showModalBottomSheet<TransaksiFormResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => TransaksiFormSheet(initial: initial),
    );
    if (!context.mounted || hasil == null) return;

    switch (hasil) {
      case TransaksiTersimpan(:final editMode):
        _showSnackBar(
          context,
          editMode ? 'Perubahan disimpan.' : 'Transaksi disimpan.',
        );
      case TransaksiDihapus(:final data):
        await _hapus(context, ref, data);
    }
  }

  Future<void> _hapus(
    BuildContext context,
    WidgetRef ref,
    TransaksiData data,
  ) async {
    final repo = ref.read(keuanganRepositoryProvider);
    try {
      await repo.hapusTransaksi(data.id);
    } catch (_) {
      if (context.mounted) {
        _showSnackBar(context, 'Transaksi gagal dihapus.', isError: true);
      }
      return;
    }
    if (!context.mounted) return;
    _showSnackBar(
      context,
      'Transaksi dihapus.',
      action: SnackBarAction(
        label: 'Urungkan',
        onPressed: () => repo.pulihkanTransaksi(data),
      ),
    );
  }

  Future<void> _bukaBudget(BuildContext context, WidgetRef ref) async {
    final pesan = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => BudgetFormSheet(
        bulan: ref.read(selectedBulanProvider),
        budgetSaatIni: ref.read(budgetBulanProvider).value,
      ),
    );
    if (!context.mounted || pesan == null) return;
    _showSnackBar(context, pesan);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final daftar = ref.watch(transaksiPerTanggalProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Keuangan'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          const BulanNavigator(),
          const SizedBox(height: 8),
          const RingkasanCard(),
          const SizedBox(height: 12),
          BudgetCard(onAtur: () => _bukaBudget(context, ref)),
          const SizedBox(height: 12),
          const GrafikKategoriCard(),
          daftar.when(
            skipLoadingOnReload: true,
            data: (kelompok) => kelompok.isEmpty
                ? const _EmptyState()
                : TransaksiList(
                    kelompok: kelompok,
                    onTap: (data) => _bukaForm(context, ref, initial: data),
                    onHapus: (data) => _hapus(context, ref, data),
                  ),
            loading: () => const SizedBox.shrink(),
            error: (error, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Gagal memuat transaksi: $error'),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Catat Transaksi',
        onPressed: () => _bukaForm(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 48,
            color: colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            'Belum ada transaksi bulan ini',
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'Ketuk tombol + untuk mencatat pemasukan atau pengeluaran.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
