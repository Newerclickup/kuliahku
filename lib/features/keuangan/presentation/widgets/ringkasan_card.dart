import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/theme/app_theme.dart';
import 'package:kuliahku/core/utils/formatters.dart';
import 'package:kuliahku/features/keuangan/application/keuangan_providers.dart';
import 'package:kuliahku/features/keuangan/domain/keuangan_logic.dart';
import 'package:material_ui/material_ui.dart';

/// Ringkasan bulanan: saldo, total pemasukan, dan total pengeluaran (K-03).
class RingkasanCard extends ConsumerWidget {
  const RingkasanCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ringkasan = ref.watch(ringkasanBulananProvider);

    return AppSurfaceCard(
      radius: 20,
      gradient: AppTheme.emeraldSaldoGradient,
      child: Stack(
        children: [
          Positioned(
            right: -24,
            top: -30,
            child: IgnorePointer(
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.10),
                ),
              ),
            ),
          ),
          Positioned(
            left: -20,
            bottom: -44,
            child: IgnorePointer(
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: ringkasan.when(
              skipLoadingOnReload: true,
              data: (data) => _Isi(ringkasan: data),
              loading: () => const SizedBox(
                height: 96,
                child: Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
              error: (error, _) => Text(
                'Gagal memuat ringkasan: $error',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Saldo bulan ini',
          style: theme.textTheme.labelLarge?.copyWith(
            color: Colors.white.withValues(alpha: 0.85),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          AppFormatters.formatRupiah(ringkasan.saldo),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            fontFeatures: AppTheme.tabularFigures,
            color: ringkasan.saldo < 0
                ? const Color(0xFFFECACA)
                : Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _Angka(
                label: 'Pemasukan',
                nilai: ringkasan.pemasukan,
                ikonBg: const Color(0xFFD1FAE5),
                ikonFg: const Color(0xFF047857),
                ikon: Icons.arrow_downward_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Angka(
                label: 'Pengeluaran',
                nilai: ringkasan.pengeluaran,
                ikonBg: const Color(0xFFFEE2E2),
                ikonFg: const Color(0xFFDC2626),
                ikon: Icons.arrow_upward_rounded,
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
    required this.ikonBg,
    required this.ikonFg,
    required this.ikon,
  });

  final String label;
  final int nilai;
  final Color ikonBg;
  final Color ikonFg;
  final IconData ikon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: ikonBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(ikon, size: 17, color: ikonFg),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  AppFormatters.formatRupiah(nilai),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
