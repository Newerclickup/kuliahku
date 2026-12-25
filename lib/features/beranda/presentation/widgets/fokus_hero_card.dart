import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/theme/app_theme.dart';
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

class _HeroGradientShell extends StatelessWidget {
  const _HeroGradientShell({
    required this.onTap,
    required this.child,
  });

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      radius: 20,
      gradient: AppTheme.emeraldHeroGradient,
      onTap: onTap,
      tapKey: const ValueKey('beranda_hero_card'),
      child: Stack(
        children: [
          // Aksen lingkaran dekoratif transparan halus
          Positioned(
            right: -28,
            top: -32,
            child: IgnorePointer(
              child: Container(
                width: 124,
                height: 124,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.10),
                ),
              ),
            ),
          ),
          Positioned(
            right: 26,
            bottom: -44,
            child: IgnorePointer(
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.07),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: child,
          ),
        ],
      ),
    );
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
    final ruangan = normalizeOptionalText(matkul.ruangan);

    return _HeroGradientShell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444),
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFEF4444).withValues(alpha: 0.45),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'LIVE',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Berakhir dalam ${formatDurasiMenit(sisaMenit)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.92),
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 4,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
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
                        letterSpacing: -0.3,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 14,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            ruangan != null
                                ? '${matkul.jamMulai} – ${matkul.jamSelesai} • $ruangan'
                                : '${matkul.jamMulai} – ${matkul.jamSelesai}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.88),
                              fontWeight: FontWeight.w600,
                              fontFeatures: AppTheme.tabularFigures,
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
    final ruangan = normalizeOptionalText(matkul.ruangan);

    return _HeroGradientShell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.28),
                  ),
                ),
                child: Text(
                  'Berikutnya',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Mulai dalam ${formatDurasiMenit(menitMenujuMulai)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.92),
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 4,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.88),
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
                        letterSpacing: -0.3,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 14,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            ruangan != null
                                ? '${matkul.jamMulai} – ${matkul.jamSelesai} • $ruangan'
                                : '${matkul.jamMulai} – ${matkul.jamSelesai}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.88),
                              fontWeight: FontWeight.w600,
                              fontFeatures: AppTheme.tabularFigures,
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
    final isDark = theme.brightness == Brightness.dark;

    final tintBg = Color.alphaBlend(
      colorScheme.primary.withValues(alpha: isDark ? 0.14 : 0.08),
      colorScheme.surface,
    );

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

    return AppSurfaceCard(
      radius: 20,
      color: tintBg,
      borderColor: colorScheme.primary.withValues(alpha: isDark ? 0.28 : 0.18),
      onTap: onTap,
      tapKey: const ValueKey('beranda_hero_card'),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              hariIniAdaKelas
                  ? Icons.task_alt_rounded
                  : Icons.wb_sunny_outlined,
              color: colorScheme.onPrimaryContainer,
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
                    fontFeatures: AppTheme.tabularFigures,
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
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(
            Icons.chevron_right_rounded,
            color: colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
