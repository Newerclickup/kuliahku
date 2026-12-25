import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/constants/app_constants.dart';
import 'package:kuliahku/core/theme/app_theme.dart';
import 'package:kuliahku/core/theme/theme_provider.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_providers.dart';
import 'package:kuliahku/features/jadwal/presentation/widgets/semester_picker_sheet.dart';
import 'package:kuliahku/features/profil/application/profil_providers.dart';
import 'package:kuliahku/features/profil/domain/profil_logic.dart';
import 'package:kuliahku/features/profil/presentation/widgets/edit_profil_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Halaman Tab Profil (`/profil`).
class ProfilScreen extends ConsumerWidget {
  const ProfilScreen({super.key});

  void _showSnackBar(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _openEditProfil(
    BuildContext context,
    ProfilMahasiswa profil,
  ) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => EditProfilSheet(initialProfil: profil),
    );

    if (saved == true && context.mounted) {
      _showSnackBar(context, 'Profil berhasil diperbarui.');
    }
  }

  Future<void> _openSemesterPicker(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const SemesterPickerSheet(),
    );

    if (picked == null || !context.mounted) return;
    final current = ref.read(activeSemesterProvider);
    if (picked == current) return;

    final warning = await ref
        .read(jadwalActionProvider.notifier)
        .gantiSemesterAktif(picked);
    if (!context.mounted) return;

    _showSnackBar(
      context,
      warning ?? 'Beralih ke Semester $picked.',
    );
  }

  Future<void> _kirimTesNotifikasi(BuildContext context, WidgetRef ref) async {
    final success =
        await ref.read(profilActionProvider.notifier).kirimTesNotifikasi();
    if (!context.mounted) return;
    _showSnackBar(
      context,
      success
          ? 'Notifikasi tes berhasil dikirim'
          : 'Izin notifikasi belum diaktifkan di perangkat ini',
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.verified_user_outlined,
          color: colorScheme.primary,
        ),
        title: const Text('Privasi Data (100% Offline)'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'KuliahKu dirancang 100% offline untuk menjaga privasi penuh Anda:',
              ),
              SizedBox(height: 12),
              Text(
                '• Seluruh data (profil, jadwal kuliah, kehadiran, tugas, dan keuangan) disimpan secara lokal di perangkat Anda.',
              ),
              SizedBox(height: 6),
              Text(
                '• Tidak ada pembuatan akun, tidak ada pengiriman data ke server eksternal, tidak ada iklan, dan tidak ada pelacakan aktivitas.',
              ),
              SizedBox(height: 6),
              Text(
                '• Aplikasi hanya meminta izin notifikasi opsional untuk menampilkan pengingat jadwal kuliah lokal.',
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final profil = ref.watch(profilMahasiswaProvider);
    final themeMode = ref.watch(themeModeProvider);
    final defaultReminder = ref.watch(defaultReminderProvider);
    final activeSemester = ref.watch(activeSemesterProvider);
    final ringkasanSemester = ref.watch(ringkasanSemesterAktifProvider);

    final inisial = ambilInisialNama(profil.nama);
    final avatarColor = Color(profil.avatarColorValue);
    final avatarFg =
        ThemeData.estimateBrightnessForColor(avatarColor) == Brightness.dark
            ? Colors.white
            : Colors.black;

    final displayName = profil.nama.isNotEmpty ? profil.nama : 'Mahasiswa';
    final subParts = <String>[
      if (profil.prodi.isNotEmpty) profil.prodi,
      if (profil.kampus.isNotEmpty) profil.kampus,
    ];
    final displaySubtitle = subParts.isNotEmpty
        ? subParts.join(' • ')
        : 'Ketuk edit untuk melengkapi profil';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Profil',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // 1. Kartu Identitas Mahasiswa
          AppSurfaceCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colorScheme.primary.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 29,
                    backgroundColor: avatarColor,
                    foregroundColor: avatarFg,
                    child: inisial.isNotEmpty
                        ? Text(
                            inisial,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: avatarFg,
                            ),
                          )
                        : Icon(Icons.person, size: 29, color: avatarFg),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        displaySubtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (profil.nim.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'NIM: ${profil.nim}',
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
                const SizedBox(width: 8),
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    backgroundColor: colorScheme.primaryContainer,
                    foregroundColor: colorScheme.onPrimaryContainer,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => _openEditProfil(context, profil),
                  child: const Text('Edit Profil'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          // 2. Ringkasan Akademik (Sinkron Modul Jadwal)
          const _SectionHeader(title: 'Ringkasan Akademik'),
          const SizedBox(height: 8),
          AppSurfaceCard(
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.school_outlined,
                  size: 20,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              title: Text(
                'Semester Aktif',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                'Semester $activeSemester • ${ringkasanSemester.totalSks} SKS • ${ringkasanSemester.totalMatkul} Matkul',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontFeatures: AppTheme.tabularFigures,
                ),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _openSemesterPicker(context, ref),
            ),
          ),

          const SizedBox(height: 20),
          // 3. Preferensi Aplikasi
          const _SectionHeader(title: 'Preferensi Aplikasi'),
          const SizedBox(height: 8),
          AppSurfaceCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Tema Tampilan',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.system,
                      label: Text(
                        'Sistem',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.light,
                      label: Text(
                        'Terang',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.dark,
                      label: Text(
                        'Gelap',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (selection) {
                    final picked = selection.first;
                    ref
                        .read(profilActionProvider.notifier)
                        .setThemeMode(picked);
                  },
                ),
                const SizedBox(height: 18),
                Text(
                  'Pengingat Default Kelas Baru',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AppConstants.opsiPengingatJadwal.map((menit) {
                    final isSelected = defaultReminder == menit;
                    final label = menit == null ? 'Mati' : '$menit menit';
                    return ChoiceChip(
                      label: Text(label),
                      selected: isSelected,
                      selectedColor: colorScheme.primary,
                      backgroundColor: colorScheme.surfaceContainer,
                      side: BorderSide(
                        color: isSelected
                            ? colorScheme.primary
                            : colorScheme.outlineVariant
                                .withValues(alpha: 0.55),
                      ),
                      labelStyle: theme.textTheme.labelMedium?.copyWith(
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: isSelected
                            ? colorScheme.onPrimary
                            : colorScheme.onSurfaceVariant,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                      onSelected: (_) {
                        ref
                            .read(profilActionProvider.notifier)
                            .setDefaultReminder(menit);
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          AppSurfaceCard(
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.notifications_active_outlined,
                  size: 20,
                  color: colorScheme.onSecondaryContainer,
                ),
              ),
              title: Text(
                'Tes Notifikasi',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: const Text(
                'Kirim notifikasi percobaan untuk memastikan pengingat aktif',
              ),
              trailing: Icon(
                Icons.send_outlined,
                size: 20,
                color: colorScheme.primary,
              ),
              onTap: () => _kirimTesNotifikasi(context, ref),
            ),
          ),

          const SizedBox(height: 20),
          // 4. Privasi & Tentang Aplikasi
          const _SectionHeader(title: 'Privasi & Tentang Aplikasi'),
          const SizedBox(height: 8),
          AppSurfaceCard(
            child: Column(
              children: [
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.privacy_tip_outlined,
                      size: 20,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  title: Text(
                    'Privasi Data (100% Offline)',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: const Text(
                    'Data tersimpan lokal di perangkat tanpa akun atau server',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showPrivacyDialog(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.info_outline,
                      size: 20,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  title: Text(
                    'Tentang ${AppConstants.appName}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: const Text(
                    'Versi 1.0.0 • Asisten perkuliahan offline untuk mahasiswa Indonesia',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.description_outlined,
                      size: 20,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  title: Text(
                    'Lisensi Open-Source',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    showLicensePage(
                      context: context,
                      applicationName: AppConstants.appName,
                      applicationVersion: '1.0.0',
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        title,
        style: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}
