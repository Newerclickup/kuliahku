import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/theme/app_theme.dart';
import 'package:kuliahku/core/utils/formatters.dart';
import 'package:kuliahku/features/keuangan/application/keuangan_providers.dart';
import 'package:kuliahku/features/keuangan/domain/keuangan_logic.dart';
import 'package:kuliahku/features/keuangan/presentation/widgets/keuangan_warna.dart';
import 'package:material_ui/material_ui.dart';

/// Indikator budget bulanan dengan peringatan di 80% dan 100% (K-05).
class BudgetCard extends ConsumerWidget {
  const BudgetCard({super.key, required this.onAtur});

  /// Membuka form atur budget.
  final VoidCallback onAtur;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(budgetInfoProvider);

    return AppSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: info.when(
        skipLoadingOnReload: true,
        data: (data) => data.status == BudgetStatus.tanpaBudget
            ? _TanpaBudget(onAtur: onAtur)
            : _DenganBudget(info: data, onAtur: onAtur),
        loading: () => const SizedBox(
          height: 64,
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (error, _) => Text('Gagal memuat budget: $error'),
      ),
    );
  }
}

class _TanpaBudget extends StatelessWidget {
  const _TanpaBudget({required this.onAtur});

  final VoidCallback onAtur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.savings_outlined,
            size: 20,
            color: colorScheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Budget bulan ini belum diatur.',
            style: theme.textTheme.bodyMedium,
          ),
        ),
        OutlinedButton(
          onPressed: onAtur,
          child: const Text('Atur Budget'),
        ),
      ],
    );
  }
}

class _DenganBudget extends StatelessWidget {
  const _DenganBudget({required this.info, required this.onAtur});

  final BudgetInfo info;
  final VoidCallback onAtur;

  Color _warnaStatus(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return switch (info.status) {
      BudgetStatus.habis => colorScheme.error,
      BudgetStatus.hampirHabis => KeuanganWarna.peringatan,
      _ => colorScheme.primary,
    };
  }

  String? _pesanPeringatan() {
    return switch (info.status) {
      BudgetStatus.habis => 'Pemakaian sudah mencapai 100% dari budget.',
      BudgetStatus.hampirHabis => 'Pemakaian sudah mencapai 80% dari budget.',
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final warna = _warnaStatus(context);
    final peringatan = _pesanPeringatan();
    final sisa = info.sisa ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Budget bulan ini',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Ubah budget',
              visualDensity: VisualDensity.compact,
              onPressed: onAtur,
              icon: const Icon(Icons.edit_outlined, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: (info.persen / 100).clamp(0.0, 1.0),
            minHeight: 10,
            color: warna,
            backgroundColor: colorScheme.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${AppFormatters.formatRupiah(info.pengeluaran)} dari '
          '${AppFormatters.formatRupiah(info.budget!)} '
          '(${info.persen.floor()}%)',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          sisa >= 0
              ? 'Sisa ${AppFormatters.formatRupiah(sisa)}'
              : 'Melebihi ${AppFormatters.formatRupiah(-sisa)}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: warna,
            fontWeight: FontWeight.w700,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
        if (peringatan != null) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, size: 18, color: warna),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  peringatan,
                  style: theme.textTheme.bodySmall?.copyWith(color: warna),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
