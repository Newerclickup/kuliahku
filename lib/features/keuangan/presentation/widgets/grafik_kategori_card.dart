import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/theme/app_theme.dart';
import 'package:kuliahku/core/utils/formatters.dart';
import 'package:kuliahku/features/keuangan/application/keuangan_providers.dart';
import 'package:kuliahku/features/keuangan/domain/keuangan_logic.dart';
import 'package:kuliahku/features/keuangan/presentation/widgets/keuangan_warna.dart';
import 'package:material_ui/material_ui.dart';

/// Grafik pie pengeluaran per kategori bulan terpilih (K-04).
/// Tidak menampilkan apa pun jika belum ada pengeluaran.
class GrafikKategoriCard extends ConsumerWidget {
  const GrafikKategoriCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(pengeluaranPerKategoriProvider);
    final daftar = data.value;
    if (daftar == null || daftar.isEmpty) return const SizedBox.shrink();

    final total = daftar.fold<int>(0, (sum, e) => sum + e.total);
    final theme = Theme.of(context);

    return AppSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pengeluaran per kategori',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 180,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 56,
                    sections: [
                      for (final item in daftar)
                        PieChartSectionData(
                          value: item.total.toDouble(),
                          color: KeuanganWarna.untukKategori(item.kategori),
                          radius: 34,
                          showTitle: false,
                        ),
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Total',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      AppFormatters.formatRupiah(total),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (final item in daftar) _BarisLegenda(item: item),
        ],
      ),
    );
  }
}

class _BarisLegenda extends StatelessWidget {
  const _BarisLegenda({required this.item});

  final KategoriTotal item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: KeuanganWarna.untukKategori(item.kategori),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(item.kategori)),
          Text(
            AppFormatters.formatRupiah(item.total),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
          SizedBox(
            width: 48,
            child: Text(
              '${item.persen.round()}%',
              textAlign: TextAlign.end,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontFeatures: AppTheme.tabularFigures,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
