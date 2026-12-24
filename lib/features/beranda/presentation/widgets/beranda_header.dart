import 'package:kuliahku/core/utils/formatters.dart';
import 'package:kuliahku/features/beranda/domain/beranda_logic.dart';
import 'package:kuliahku/features/profil/domain/profil_logic.dart';
import 'package:material_ui/material_ui.dart';

/// Header personal di puncak halaman Beranda:
/// sapaan dinamis, tanggal lokal `id_ID`, pemilih Semester aktif,
/// tombol Pengaturan, dan Avatar Inisial menuju tab Profil.
class BerandaHeader extends StatelessWidget {
  const BerandaHeader({
    super.key,
    required this.profil,
    required this.now,
    required this.activeSemester,
    required this.onTapSemester,
    required this.onTapProfil,
    required this.onTapPengaturan,
  });

  final ProfilMahasiswa profil;
  final DateTime now;
  final int activeSemester;
  final VoidCallback onTapSemester;
  final VoidCallback onTapProfil;
  final VoidCallback onTapPengaturan;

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
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Pengaturan',
              visualDensity: VisualDensity.compact,
              icon: Icon(
                Icons.settings_outlined,
                color: colorScheme.onSurfaceVariant,
              ),
              onPressed: onTapPengaturan,
            ),
            const SizedBox(width: 2),
            Tooltip(
              message: 'Buka Profil',
              child: InkWell(
                key: const ValueKey('beranda_avatar_button'),
                customBorder: const CircleBorder(),
                onTap: onTapProfil,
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
          ],
        ),
        const SizedBox(height: 10),
        InkWell(
          key: const ValueKey('beranda_semester_chip'),
          borderRadius: BorderRadius.circular(10),
          onTap: onTapSemester,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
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
