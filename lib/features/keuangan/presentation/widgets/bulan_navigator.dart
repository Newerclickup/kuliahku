import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/utils/formatters.dart';
import 'package:kuliahku/features/keuangan/application/keuangan_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Navigasi bulan (sebelumnya / berikutnya). Ketuk nama bulan untuk kembali ke bulan ini.
class BulanNavigator extends ConsumerWidget {
  const BulanNavigator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bulan = ref.watch(selectedBulanProvider);
    final notifier = ref.read(selectedBulanProvider.notifier);
    final theme = Theme.of(context);

    return Row(
      children: [
        IconButton(
          tooltip: 'Bulan sebelumnya',
          onPressed: notifier.bulanSebelumnya,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Tooltip(
            message: 'Kembali ke bulan ini',
            child: TextButton(
              onPressed: notifier.resetKeBulanIni,
              child: Text(
                AppFormatters.formatBulanTahun(bulan),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Bulan berikutnya',
          onPressed: notifier.bulanBerikutnya,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
