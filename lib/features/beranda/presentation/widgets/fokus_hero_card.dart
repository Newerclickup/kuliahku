import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/beranda/domain/beranda_logic.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_logic.dart';
import 'package:kuliahku/features/tugas/domain/tugas_models.dart';
import 'package:material_ui/material_ui.dart';

/// Hero Card dinamis "Fokus Saat Ini" di halaman Beranda.
class FokusHeroCard extends StatelessWidget {
  const FokusHeroCard({
    super.key,
    required this.fokus,
    required this.ringkasanTugas,
    required this.onTap,
  });

  final FokusJadwalBeranda fokus;
  final RingkasanTugas ringkasanTugas;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    switch (fokus.kondisi) {
      case KondisiFokusJadwal.sedangBerlangsung:
        return _LiveHeroCard(
          matkul: fokus.matkul!,
          sisaMenit: fokus.sisaMenit ?? 1,
          onTap: onTap,
        );
      case KondisiFokusJadwal.kelasBerikutnya:
        return _BerikutnyaHeroCard(
          matkul: fokus.matkul!,
          menitMenujuMulai: fokus.menitMenujuMulai ?? 1,
          onTap: onTap,
        );
      case KondisiFokusJadwal.selesaiHariIniAdaBesok:
        return _TenangHeroCard(
          hariIniAdaKelas: fokus.hariIniAdaKelas,
          matkulBesok: fokus.matkul,
          ringkasanTugas: ringkasanTugas,
          onTap: onTap,
        );
      case KondisiFokusJadwal.tidakAdaJadwal:
        return _TenangHeroCard(
          hariIniAdaKelas: fokus.hariIniAdaKelas,
          matkulBesok: null,
          ringkasanTugas: ringkasanTugas,
          onTap: onTap,
        );
    }
  }
}

class _LiveHeroCard extends StatelessWidget {
  const _LiveHeroCard({
    required this.matkul,
    required this.sisaMenit,
    required this.onTap,
  });

  final MatkulData matkul;
  final int sisaMenit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accent = Color(matkul.warna);
    final surfaceTint = Color.alphaBlend(
      accent.withValues(alpha: isDark ? 0.24 : 0.12),
      colorScheme.surface,
    );
    final ruangan = normalizeOptionalText(matkul.ruangan);

    return Card(
      color: surfaceTint,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: accent.withValues(alpha: isDark ? 0.7 : 0.55),
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('beranda_hero_card'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.error,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: colorScheme.onError,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'LIVE',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colorScheme.onError,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Berakhir dalam ${formatDurasiMenit(sisaMenit)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 4,
                    height: 44,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          matkul.nama,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.schedule,
                              size: 14,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                ruangan != null
                                    ? '${matkul.jamMulai} – ${matkul.jamSelesai} • $ruangan'
                                    : '${matkul.jamMulai} – ${matkul.jamSelesai}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BerikutnyaHeroCard extends StatelessWidget {
  const _BerikutnyaHeroCard({
    required this.matkul,
    required this.menitMenujuMulai,
    required this.onTap,
  });

  final MatkulData matkul;
  final int menitMenujuMulai;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accent = Color(matkul.warna);
    final cardColor = Color.alphaBlend(
      colorScheme.primary.withValues(alpha: isDark ? 0.18 : 0.08),
      colorScheme.surface,
    );
    final ruangan = normalizeOptionalText(matkul.ruangan);

    return Card(
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: colorScheme.primary.withValues(alpha: 0.4),
          width: 1.2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('beranda_hero_card'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Berikutnya',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Mulai dalam ${formatDurasiMenit(menitMenujuMulai)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 4,
                    height: 44,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          matkul.nama,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.schedule,
                              size: 14,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                ruangan != null
                                    ? '${matkul.jamMulai} – ${matkul.jamSelesai} • $ruangan'
                                    : '${matkul.jamMulai} – ${matkul.jamSelesai}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TenangHeroCard extends StatelessWidget {
  const _TenangHeroCard({
    required this.hariIniAdaKelas,
    required this.matkulBesok,
    required this.ringkasanTugas,
    required this.onTap,
  });

  final bool hariIniAdaKelas;
  final MatkulData? matkulBesok;
  final RingkasanTugas ringkasanTugas;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final judul = hariIniAdaKelas
        ? 'Jadwal hari ini selesai'
        : 'Tidak ada kelas hari ini';

    final String subteks;
    if (matkulBesok != null) {
      subteks = 'Besok: ${matkulBesok!.nama} • ${matkulBesok!.jamMulai}';
    } else if (ringkasanTugas.aktif > 0) {
      subteks =
          'Ada ${ringkasanTugas.aktif} tugas aktif yang bisa kamu cicil hari ini.';
    } else {
      subteks = 'Besok juga kosong. Nikmati waktu istirahatmu!';
    }

    return Card(
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('beranda_hero_card'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  hariIniAdaKelas
                      ? Icons.task_alt_rounded
                      : Icons.wb_sunny_outlined,
                  color: colorScheme.onSecondaryContainer,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      judul,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subteks,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (matkulBesok != null && ringkasanTugas.aktif > 0) ...[
                      const SizedBox(height: 6),
                      Text(
                        '${ringkasanTugas.aktif} tugas aktif siap dicicil',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
