import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/utils/formatters.dart';
import 'package:kuliahku/features/keuangan/application/keuangan_providers.dart';
import 'package:kuliahku/features/keuangan/domain/keuangan_logic.dart';
import 'package:kuliahku/features/keuangan/presentation/widgets/keuangan_warna.dart';
import 'package:material_ui/material_ui.dart';

/// Ringkasan bulanan: saldo, total pemasukan, dan total pengeluaran (K-03).
class RingkasanCard extends ConsumerWidget {
  const RingkasanCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ringkasan = ref.watch(ringkasanBulananProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ringkasan.when(
          skipLoadingOnReload: true,
          data: (data) => _Isi(ringkasan: data),
          loading: () => const SizedBox(
            height: 96,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Text('Gagal memuat ringkasan: $error'),
        ),
      ),
    );
  }
}

class _Isi extends StatelessWidget {
  const _Isi({required this.ringkasan});

  final RingkasanBulanan ringkasan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Saldo bulan ini',
          style: theme.textTheme.labelLarge?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          AppFormatters.formatRupiah(ringkasan.saldo),
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: ringkasan.saldo < 0 ? KeuanganWarna.keluar(context) : null,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _Angka(
                label: 'Pemasukan',
                nilai: ringkasan.pemasukan,
                warna: KeuanganWarna.masuk(context),
                ikon: Icons.arrow_downward,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Angka(
                label: 'Pengeluaran',
                nilai: ringkasan.pengeluaran,
                warna: KeuanganWarna.keluar(context),
                ikon: Icons.arrow_upward,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Angka extends StatelessWidget {
  const _Angka({
    required this.label,
    required this.nilai,
    required this.warna,
    required this.ikon,
  });

  final String label;
  final int nilai;
  final Color warna;
  final IconData ikon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: warna.withValues(alpha: 0.15),
          child: Icon(ikon, size: 18, color: warna),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                AppFormatters.formatRupiah(nilai),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
