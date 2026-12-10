import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_logic.dart';
import 'package:kuliahku/features/jadwal/domain/jadwal_view_logic.dart';
import 'package:material_ui/material_ui.dart';

/// Tampilan Grid 1 Minggu (*Timetable View*) yang bersih dan proporsional.
class TimetableGridView extends StatelessWidget {
  const TimetableGridView({
    super.key,
    required this.semuaMatkul,
    required this.onTapMatkul,
  });

  final List<MatkulData> semuaMatkul;
  final ValueChanged<MatkulData> onTapMatkul;

  static const double _hourHeight = 64;
  static const double _timeAxisWidth = 44;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    if (semuaMatkul.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 16, 28, 88),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.grid_view_outlined,
                  size: 40,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Belum ada jadwal kuliah',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'Tambahkan mata kuliah dengan tombol + untuk melihat tampilan jadwal 1 minggu.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final config = hitungKonfigurasiGridMingguan(semuaMatkul);
    final totalHeight = config.totalJam * _hourHeight;
    final dayCount = config.kolomHariTampil.length;

    return Column(
      children: [
        // Header nama hari
        Container(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            border: Border(
              bottom: BorderSide(color: colorScheme.outlineVariant),
            ),
          ),
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              const SizedBox(width: _timeAxisWidth),
              ...config.kolomHariTampil.map(
                (hari) => Expanded(
                  child: Text(
                    singkatanHariJadwal[hari - 1],
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.fade,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Grid jam + blok mata kuliah
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: 8, bottom: 96),
            child: SizedBox(
              height: totalHeight + 16,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sumbu jam di kiri
                  SizedBox(
                    width: _timeAxisWidth,
                    height: totalHeight + 16,
                    child: Stack(
                      children: List.generate(config.totalJam + 1, (index) {
                        final jam = config.jamMulaiMin + index;
                        final label = '${jam.toString().padLeft(2, '0')}:00';
                        return Positioned(
                          top: index * _hourHeight,
                          left: 0,
                          right: 4,
                          child: Text(
                            label,
                            textAlign: TextAlign.right,
                            maxLines: 1,
                            softWrap: false,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  // Kolom hari & blok matkul
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final colWidth = constraints.maxWidth / dayCount;
                        return SizedBox(
                          height: totalHeight + 16,
                          child: Stack(
                            children: [
                              // Garis bantu horizontal tiap jam
                              for (var i = 0; i <= config.totalJam; i++)
                                Positioned(
                                  top: i * _hourHeight + 6,
                                  left: 0,
                                  right: 0,
                                  child: Divider(
                                    height: 1,
                                    thickness: 0.7,
                                    color: colorScheme.outlineVariant
                                        .withValues(alpha: 0.65),
                                  ),
                                ),
                              // Garis vertikal pemisah kolom hari
                              for (var c = 0; c < dayCount; c++)
                                Positioned(
                                  top: 6,
                                  bottom: 10,
                                  left: c * colWidth,
                                  child: Container(
                                    width: 0.7,
                                    color: colorScheme.outlineVariant
                                        .withValues(alpha: 0.45),
                                  ),
                                ),
                              // Blok mata kuliah
                              for (final matkul in semuaMatkul)
                                if (config.kolomHariTampil
                                    .contains(matkul.hari))
                                  _buildMatkulBlock(
                                    context: context,
                                    matkul: matkul,
                                    config: config,
                                    colWidth: colWidth,
                                    totalHeight: totalHeight,
                                    isDark: isDark,
                                  ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMatkulBlock({
    required BuildContext context,
    required MatkulData matkul,
    required GridMingguanConfig config,
    required double colWidth,
    required double totalHeight,
    required bool isDark,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colIndex = config.kolomHariTampil.indexOf(matkul.hari);

    final startMenit = parseJamKeMenit(matkul.jamMulai);
    final endMenit = parseJamKeMenit(matkul.jamSelesai);
    final minMenit = config.jamMulaiMin * 60;

    final topOffset = ((startMenit - minMenit) / 60.0) * _hourHeight + 6;
    final rawHeight = ((endMenit - startMenit) / 60.0) * _hourHeight;
    final maxAllowedHeight = (totalHeight + 6 - topOffset).clamp(24.0, totalHeight);
    final blockHeight = rawHeight.clamp(24.0, maxAllowedHeight);

    final baseColor = Color(matkul.warna);
    final backgroundColor = Color.alphaBlend(
      baseColor.withValues(alpha: isDark ? 0.30 : 0.16),
      colorScheme.surface,
    );
    final hasRuangan =
        matkul.ruangan != null && matkul.ruangan!.trim().isNotEmpty;
    final showRuangan = hasRuangan && blockHeight >= 48;

    return Positioned(
      top: topOffset,
      left: colIndex * colWidth + 2,
      width: (colWidth - 4).clamp(20.0, colWidth),
      height: blockHeight,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onTapMatkul(matkul),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: baseColor.withValues(alpha: isDark ? 0.65 : 0.45),
                width: 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 3, color: baseColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 3,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            matkul.nama,
                            maxLines: showRuangan ? 2 : 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 10.5,
                              height: 1.15,
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                        if (showRuangan) ...[
                          const SizedBox(height: 2),
                          Text(
                            matkul.ruangan!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 9.5,
                              height: 1.1,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
