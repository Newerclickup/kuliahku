import 'package:kuliahku/core/utils/formatters.dart';
import 'package:kuliahku/features/beranda/domain/beranda_logic.dart';
import 'package:kuliahku/features/jadwal/domain/jadwal_semester_logic.dart';
import 'package:kuliahku/features/keuangan/domain/keuangan_logic.dart';
import 'package:kuliahku/features/tugas/domain/tugas_models.dart';
import 'package:material_ui/material_ui.dart';

/// Bagian Bento Ringkasan Beranda:
/// 1. Kartu Ringkasan Keuangan (Read-Only) dengan tombol sensor saldo (`Rp ••••••`).
/// 2. 2 Kartu Mini sejajar sama tinggi: Jadwal Hari Ini & Tugas Kuliah.
class BentoRingkasanSection extends StatelessWidget {
  const BentoRingkasanSection({
    super.key,
    required this.now,
    required this.activeSemester,
    required this.ringkasanKeuangan,
    required this.hideSaldo,
    required this.jumlahKelasHariIni,
    required this.ringkasanSemester,
    required this.ringkasanTugas,
    required this.onToggleHideSaldo,
    required this.onTapKeuangan,
    required this.onTapJadwal,
    required this.onTapTugas,
  });

  final DateTime now;
  final int activeSemester;
  final RingkasanBulanan ringkasanKeuangan;
  final bool hideSaldo;
  final int jumlahKelasHariIni;
  final RingkasanSemester ringkasanSemester;
  final RingkasanTugas ringkasanTugas;
  final VoidCallback onToggleHideSaldo;
  final VoidCallback onTapKeuangan;
  final VoidCallback onTapJadwal;
  final VoidCallback onTapTugas;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _KeuanganSummaryCard(
          now: now,
          ringkasan: ringkasanKeuangan,
          hideSaldo: hideSaldo,
          onToggleHideSaldo: onToggleHideSaldo,
          onTap: onTapKeuangan,
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _MiniJadwalCard(
                  jumlahKelasHariIni: jumlahKelasHariIni,
                  totalSks: ringkasanSemester.totalSks,
                  activeSemester: activeSemester,
                  onTap: onTapJadwal,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniTugasCard(
                  ringkasanTugas: ringkasanTugas,
                  onTap: onTapTugas,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KeuanganSummaryCard extends StatelessWidget {
  const _KeuanganSummaryCard({
    required this.now,
    required this.ringkasan,
    required this.hideSaldo,
    required this.onToggleHideSaldo,
    required this.onTap,
  });

  final DateTime now;
  final RingkasanBulanan ringkasan;
  final bool hideSaldo;
  final VoidCallback onToggleHideSaldo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final masukColor =
        isDark ? const Color(0xFF4ADE80) : const Color(0xFF15803D);
    final keluarColor = colorScheme.error;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('beranda_keuangan_card'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 10, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 16,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ringkasan Keuangan',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          AppFormatters.formatBulanTahun(now),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('beranda_toggle_hide_saldo'),
                    tooltip:
                        hideSaldo ? 'Tampilkan saldo' : 'Sembunyikan saldo',
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      hideSaldo
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    onPressed: onToggleHideSaldo,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Saldo bulan ini',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                formatRupiahBeranda(ringkasan.saldo, sembunyikan: hideSaldo),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: !hideSaldo && ringkasan.saldo < 0
                      ? keluarColor
                      : colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: _ArusKasMini(
                        label: 'Pemasukan',
                        nilaiText: formatRupiahBeranda(
                          ringkasan.pemasukan,
                          sembunyikan: hideSaldo,
                        ),
                        warna: masukColor,
                        ikon: Icons.arrow_downward_rounded,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ArusKasMini(
                        label: 'Pengeluaran',
                        nilaiText: formatRupiahBeranda(
                          ringkasan.pengeluaran,
                          sembunyikan: hideSaldo,
                        ),
                        warna: keluarColor,
                        ikon: Icons.arrow_upward_rounded,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArusKasMini extends StatelessWidget {
  const _ArusKasMini({
    required this.label,
    required this.nilaiText,
    required this.warna,
    required this.ikon,
  });

  final String label;
  final String nilaiText;
  final Color warna;
  final IconData ikon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        CircleAvatar(
          radius: 13,
          backgroundColor: warna.withValues(alpha: 0.14),
          child: Icon(ikon, size: 15, color: warna),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                nilaiText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MiniJadwalCard extends StatelessWidget {
  const _MiniJadwalCard({
    required this.jumlahKelasHariIni,
    required this.totalSks,
    required this.activeSemester,
    required this.onTap,
  });

  final int jumlahKelasHariIni;
  final int totalSks;
  final int activeSemester;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('beranda_mini_jadwal_card'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.calendar_month_outlined,
                  size: 18,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Jadwal Hari Ini',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '$jumlahKelasHariIni Kelas • $totalSks SKS',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Semester $activeSemester',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniTugasCard extends StatelessWidget {
  const _MiniTugasCard({
    required this.ringkasanTugas,
    required this.onTap,
  });

  final RingkasanTugas ringkasanTugas;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final adaTerlambat = ringkasanTugas.terlambat > 0;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('beranda_mini_tugas_card'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: adaTerlambat
                      ? colorScheme.errorContainer
                      : colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.assignment_outlined,
                  size: 18,
                  color: adaTerlambat
                      ? colorScheme.onErrorContainer
                      : colorScheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Tugas Kuliah',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${ringkasanTugas.aktif} Tugas Aktif',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                adaTerlambat
                    ? '${ringkasanTugas.terlambat} terlambat'
                    : 'Semua tepat waktu',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: adaTerlambat
                      ? colorScheme.error
                      : colorScheme.onSurfaceVariant,
                  fontWeight: adaTerlambat ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
