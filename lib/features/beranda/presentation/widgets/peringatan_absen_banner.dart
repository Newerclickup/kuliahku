import 'package:kuliahku/features/beranda/domain/beranda_logic.dart';
import 'package:material_ui/material_ui.dart';

/// Banner kondisional peringatan batas absen UAS.
/// Hanya ditampilkan oleh parent jika `peringatan.adaPeringatan == true`.
class PeringatanAbsenBanner extends StatelessWidget {
  const PeringatanAbsenBanner({
    super.key,
    required this.peringatan,
    required this.onTap,
  });

  final RingkasanPeringatanAbsen peringatan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isBahaya = peringatan.jumlahBahaya > 0;

    final bgColor =
        isBahaya ? colorScheme.errorContainer : colorScheme.tertiaryContainer;
    final fgColor = isBahaya
        ? colorScheme.onErrorContainer
        : colorScheme.onTertiaryContainer;
    final borderColor = (isBahaya ? colorScheme.error : colorScheme.tertiary)
        .withValues(alpha: 0.45);

    return Card(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('beranda_peringatan_absen_banner'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(
                isBahaya
                    ? Icons.warning_amber_rounded
                    : Icons.info_outline_rounded,
                color: fgColor,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      peringatan.pesanRingkas,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: fgColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Ketuk untuk cek rekap kehadiran di Jadwal',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: fgColor.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right,
                color: fgColor,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
