import 'package:kuliahku/core/constants/app_constants.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/theme/app_theme.dart';
import 'package:kuliahku/core/utils/formatters.dart';
import 'package:kuliahku/features/keuangan/domain/keuangan_logic.dart';
import 'package:kuliahku/features/keuangan/presentation/widgets/keuangan_warna.dart';
import 'package:material_ui/material_ui.dart';

/// Daftar transaksi dikelompokkan per tanggal (K-02).
/// Geser ke kiri untuk menghapus, ketuk untuk mengubah.
class TransaksiList extends StatelessWidget {
  const TransaksiList({
    super.key,
    required this.kelompok,
    required this.onTap,
    required this.onHapus,
  });

  final List<TransaksiHarian> kelompok;
  final void Function(TransaksiData) onTap;
  final Future<void> Function(TransaksiData) onHapus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final hari in kelompok) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 14, 4, 6),
              child: Text(
                AppFormatters.formatTanggalLengkap(hari.tanggal),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            AppSurfaceCard(
              child: Column(
                children: [
                  for (var i = 0; i < hari.transaksi.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _TransaksiItem(
                      data: hari.transaksi[i],
                      onTap: () => onTap(hari.transaksi[i]),
                      onHapus: () => onHapus(hari.transaksi[i]),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TransaksiItem extends StatelessWidget {
  const _TransaksiItem({
    required this.data,
    required this.onTap,
    required this.onHapus,
  });

  final TransaksiData data;
  final VoidCallback onTap;
  final Future<void> Function() onHapus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isMasuk = data.jenis == AppConstants.jenisMasuk;
    final warna =
        isMasuk ? KeuanganWarna.masuk(context) : KeuanganWarna.keluar(context);
    final catatan = data.catatan;

    return Dismissible(
      key: ValueKey('transaksi-${data.id}'),
      direction: DismissDirection.endToStart,
      // Mengembalikan false: baris hilang saat stream database memperbarui daftar.
      confirmDismiss: (_) async {
        await onHapus();
        return false;
      },
      background: Container(
        color: colorScheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Icon(Icons.delete_outline, color: colorScheme.onErrorContainer),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: warna.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            isMasuk ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
            size: 20,
            color: warna,
          ),
        ),
        title: Text(
          data.kategori,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: (catatan == null || catatan.isEmpty)
            ? null
            : Text(catatan, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Text(
          '${isMasuk ? '+' : '-'}${AppFormatters.formatRupiah(data.jumlah)}',
          style: theme.textTheme.titleSmall?.copyWith(
            color: warna,
            fontWeight: FontWeight.w700,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
      ),
    );
  }
}
