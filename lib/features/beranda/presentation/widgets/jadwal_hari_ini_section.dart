import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/beranda/domain/beranda_logic.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_logic.dart';
import 'package:material_ui/material_ui.dart';

/// Cuplikan "Jadwal Hari Ini" (maksimal 3 item) di halaman Beranda.
class JadwalHariIniSection extends StatelessWidget {
  const JadwalHariIniSection({
    super.key,
    required this.jadwalHariIni,
    required this.now,
    required this.onLihatSemua,
  });

  final List<MatkulData> jadwalHariIni;
  final DateTime now;
  final VoidCallback onLihatSemua;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final previewItems = jadwalHariIni.take(3).toList(growable: false);
    final sisaLainnya = jadwalHariIni.length - previewItems.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Jadwal Hari Ini',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton(
              key: const ValueKey('beranda_lihat_semua_jadwal'),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: onLihatSemua,
              child: const Text('Lihat Semua'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (previewItems.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: [
                  Icon(
                    Icons.event_available_outlined,
                    size: 20,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Tidak ada jadwal kuliah hari ini.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else ...[
          for (var i = 0; i < previewItems.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _JadwalPreviewCard(
              matkul: previewItems[i],
              status: tentukanStatusKelasHariIni(
                jamMulai: previewItems[i].jamMulai,
                jamSelesai: previewItems[i].jamSelesai,
                now: now,
              ),
              onTap: onLihatSemua,
            ),
          ],
          if (sisaLainnya > 0) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: onLihatSemua,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: Text(
                    '+$sisaLainnya kelas lainnya',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _JadwalPreviewCard extends StatelessWidget {
  const _JadwalPreviewCard({
    required this.matkul,
    required this.status,
    required this.onTap,
  });

  final MatkulData matkul;
  final StatusKelasHariIni status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final ruangan = normalizeOptionalText(matkul.ruangan);

    final ({String label, Color bg, Color fg}) badge = switch (status) {
      StatusKelasHariIni.sedangBerlangsung => (
          label: 'LIVE',
          bg: colorScheme.errorContainer,
          fg: colorScheme.onErrorContainer,
        ),
      StatusKelasHariIni.akanDatang => (
          label: 'Akan datang',
          bg: colorScheme.secondaryContainer,
          fg: colorScheme.onSecondaryContainer,
        ),
      StatusKelasHariIni.selesai => (
          label: 'Selesai',
          bg: colorScheme.surfaceContainerHighest,
          fg: colorScheme.onSurfaceVariant,
        ),
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 38,
                decoration: BoxDecoration(
                  color: Color(matkul.warna),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      matkul.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: status == StatusKelasHariIni.selesai
                            ? colorScheme.onSurfaceVariant
                            : colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ruangan != null
                          ? '${matkul.jamMulai} – ${matkul.jamSelesai} • $ruangan'
                          : '${matkul.jamMulai} – ${matkul.jamSelesai}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badge.bg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badge.label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: badge.fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
