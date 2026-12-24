import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuliahku/features/beranda/application/beranda_providers.dart';
import 'package:kuliahku/features/beranda/presentation/widgets/bento_ringkasan_section.dart';
import 'package:kuliahku/features/beranda/presentation/widgets/beranda_header.dart';
import 'package:kuliahku/features/beranda/presentation/widgets/deadline_terdekat_section.dart';
import 'package:kuliahku/features/beranda/presentation/widgets/fokus_hero_card.dart';
import 'package:kuliahku/features/beranda/presentation/widgets/jadwal_hari_ini_section.dart';
import 'package:kuliahku/features/beranda/presentation/widgets/peringatan_absen_banner.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_providers.dart';
import 'package:kuliahku/features/jadwal/presentation/widgets/semester_picker_sheet.dart';
import 'package:kuliahku/features/tugas/application/tugas_providers.dart';
import 'package:kuliahku/features/tugas/domain/tugas_models.dart';
import 'package:kuliahku/features/tugas/presentation/widgets/tugas_detail_sheet.dart';
import 'package:kuliahku/features/tugas/presentation/widgets/tugas_form_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Halaman utama Smart Dashboard Terpadu Beranda (`/beranda`).
class BerandaScreen extends ConsumerWidget {
  const BerandaScreen({
    super.key,
    this.onNavigateTab,
  });

  /// Callback opsional untuk pengujian terisolasi tanpa `GoRouter`.
  final ValueChanged<BerandaTabTarget>? onNavigateTab;

  void _pindahTab(BuildContext context, BerandaTabTarget target) {
    if (onNavigateTab != null) {
      onNavigateTab!(target);
      return;
    }
    final shell = StatefulNavigationShell.maybeOf(context);
    if (shell != null) {
      shell.goBranch(target.branchIndex);
      return;
    }
    GoRouter.maybeOf(context)?.go(target.routePath);
  }

  void _showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style:
                isError ? TextStyle(color: colorScheme.onErrorContainer) : null,
          ),
          backgroundColor: isError ? colorScheme.errorContainer : null,
          behavior: SnackBarBehavior.floating,
        ),
      );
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

    try {
      final warning = await ref
          .read(jadwalActionProvider.notifier)
          .gantiSemesterAktif(picked);
      if (!context.mounted) return;
      _showSnackBar(
        context,
        warning ?? 'Beralih ke Semester $picked.',
      );
    } catch (_) {
      if (context.mounted) {
        _showSnackBar(
          context,
          'Gagal mengganti semester. Silakan coba lagi.',
          isError: true,
        );
      }
    }
  }

  Future<void> _openEditTugasSheet(
    BuildContext context,
    WidgetRef ref,
    Tugas tugas,
  ) async {
    final activeSemester = ref.read(activeSemesterProvider);
    final result = await showModalBottomSheet<TugasSaveResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => TugasFormSheet(
        defaultSemester: activeSemester,
        initialTugas: tugas,
      ),
    );

    if (result != null && context.mounted) {
      _showSnackBar(
        context,
        result.warningMessage ?? 'Tugas berhasil diperbarui.',
      );
    }
  }

  Future<void> _openDetailTugas(
    BuildContext context,
    WidgetRef ref,
    Tugas tugas,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => TugasDetailSheet(
        initialTugas: tugas,
        onEdit: (latest) => _openEditTugasSheet(context, ref, latest),
        onDeleteConfirmed: (target) async {
          try {
            await ref.read(tugasActionProvider.notifier).hapusTugas(target.id);
            if (context.mounted) {
              _showSnackBar(
                context,
                'Tugas "${target.judul}" berhasil dihapus.',
              );
            }
          } catch (_) {
            if (context.mounted) {
              _showSnackBar(
                context,
                'Gagal menghapus tugas. Silakan coba lagi.',
                isError: true,
              );
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(berandaDashboardProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          key: const ValueKey('beranda_scroll_view'),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            // 1. Header Sapaan Personal + Pemilih Semester + Pengaturan + Avatar Profil
            BerandaHeader(
              profil: dashboard.profil,
              now: dashboard.now,
              activeSemester: dashboard.activeSemester,
              onTapSemester: () => _openSemesterPicker(context, ref),
              onTapProfil: () => _pindahTab(context, BerandaTabTarget.profil),
              onTapPengaturan: () => GoRouter.maybeOf(context)?.push('/pengaturan'),
            ),
            const SizedBox(height: 16),

            // 2. Hero Card "Fokus Saat Ini" (Dinamis)
            FokusHeroCard(
              fokus: dashboard.fokusJadwal,
              ringkasanTugas: dashboard.ringkasanTugas,
              onTap: () => _pindahTab(context, BerandaTabTarget.jadwal),
            ),

            // 3. Banner Peringatan Kehadiran (Kondisional)
            if (dashboard.peringatanAbsen.adaPeringatan) ...[
              const SizedBox(height: 12),
              PeringatanAbsenBanner(
                peringatan: dashboard.peringatanAbsen,
                onTap: () => _pindahTab(context, BerandaTabTarget.jadwal),
              ),
            ],
            const SizedBox(height: 16),

            // 4. Bento Ringkasan (Keuangan Read-Only + 2 Kartu Mini Akademik)
            BentoRingkasanSection(
              now: dashboard.now,
              activeSemester: dashboard.activeSemester,
              ringkasanKeuangan: dashboard.ringkasanKeuangan,
              hideSaldo: dashboard.hideSaldo,
              jumlahKelasHariIni: dashboard.jadwalHariIni.length,
              ringkasanSemester: dashboard.ringkasanSemester,
              ringkasanTugas: dashboard.ringkasanTugas,
              onToggleHideSaldo: () =>
                  ref.read(hideSaldoBerandaProvider.notifier).toggle(),
              onTapKeuangan: () =>
                  _pindahTab(context, BerandaTabTarget.keuangan),
              onTapJadwal: () => _pindahTab(context, BerandaTabTarget.jadwal),
              onTapTugas: () => _pindahTab(context, BerandaTabTarget.tugas),
            ),
            const SizedBox(height: 22),

            // 5. Cuplikan "Jadwal Hari Ini" (Maksimal 3 Item)
            JadwalHariIniSection(
              jadwalHariIni: dashboard.jadwalHariIni,
              now: dashboard.now,
              onLihatSemua: () => _pindahTab(context, BerandaTabTarget.jadwal),
            ),
            const SizedBox(height: 22),

            // 6. Cuplikan "Deadline Terdekat" (Maksimal 3 Item)
            DeadlineTerdekatSection(
              tugasMendesak: dashboard.tugasMendesak,
              now: dashboard.now,
              onLihatSemua: () => _pindahTab(context, BerandaTabTarget.tugas),
              onTapTugas: (tugas) => _openDetailTugas(context, ref, tugas),
            ),
          ],
        ),
      ),
    );
  }
}
