import 'package:kuliahku/core/utils/formatters.dart';
import 'package:kuliahku/features/beranda/domain/beranda_logic.dart';
import 'package:kuliahku/features/profil/domain/profil_logic.dart';
import 'package:material_ui/material_ui.dart';

/// Header personal di puncak halaman Beranda:
/// sapaan dinamis, tanggal lokal `id_ID`, pemilih Semester aktif,
/// dan Avatar Inisial menuju tab Profil.
class BerandaHeader extends StatelessWidget {
  const BerandaHeader({
    super.key,
    required this.profil,
    required this.now,
    required this.activeSemester,
    required this.onTapSemester,
    required this.onTapProfil,
  });

  final ProfilMahasiswa profil;
  final DateTime now;
  final int activeSemester;
  final VoidCallback onTapSemester;
  final VoidCallback onTapProfil;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final sapaan = sapaanBerdasarkanJam(now);
    final namaTampil = formatNamaSapaan(profil.nama);
    final tanggalLengkap = AppFormatters.formatTanggalLengkap(now);
    final inisial = ambilInisialNama(profil.nama);
    final avatarColor = Color(profil.avatarColorValue);
    final avatarFg =
        ThemeData.estimateBrightnessForColor(avatarColor) == Brightness.dark
            ? Colors.white
            : Colors.black;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$sapaan, $namaTampil',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tanggalLengkap,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Tooltip(
              message: 'Buka Profil',
              child: InkWell(
                key: const ValueKey('beranda_avatar_button'),
                customBorder: const CircleBorder(),
                onTap: onTapProfil,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colorScheme.primary.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: avatarColor,
                    foregroundColor: avatarFg,
                    child: inisial.isNotEmpty
                        ? Text(
                            inisial,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: avatarFg,
                            ),
                          )
                        : Icon(Icons.person, size: 20, color: avatarFg),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        InkWell(
          key: const ValueKey('beranda_semester_chip'),
          borderRadius: BorderRadius.circular(999),
          onTap: onTapSemester,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'Semester $activeSemester ▾',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
