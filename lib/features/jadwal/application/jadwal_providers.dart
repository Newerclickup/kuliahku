import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/database/database_provider.dart';
import 'package:kuliahku/core/notifications/notification_provider.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_logic.dart';
import 'package:kuliahku/features/jadwal/data/matkul_repository.dart';
import 'package:kuliahku/features/jadwal/domain/jadwal_semester_logic.dart';
import 'package:kuliahku/features/jadwal/domain/jadwal_view_logic.dart';
import 'package:kuliahku/features/tugas/application/tugas_providers.dart';

/// Fungsi jam lokal yang dapat di-override pada pengujian agar deterministik.
typedef NowClock = DateTime Function();

final nowClockProvider = Provider<NowClock>((ref) => DateTime.now);

/// Provider tunggal untuk [MatkulRepository].
final matkulRepositoryProvider = Provider<MatkulRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return MatkulRepository(db);
});

/// Stream semester aktif (`1–14`) yang dibaca secara reaktif dari `app_settings`.
final activeSemesterStreamProvider = StreamProvider<int>((ref) {
  return ref.watch(matkulRepositoryProvider).watchActiveSemester();
});

/// Nilai semester aktif (`1–14`) secara sinkron (default `1` sebelum stream emit).
final activeSemesterProvider = Provider<int>((ref) {
  return ref.watch(activeSemesterStreamProvider).asData?.value ?? 1;
});

/// Single Source of Truth untuk tanggal kalender terpilih (tahun, bulan, hari).
/// Hari aktif (`1–7`) selalu diturunkan dari `selectedDate.weekday`.
class SelectedDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = ref.read(nowClockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  /// Memperbarui tanggal terpilih secara sinkron tanpa update redundan.
  void setDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    if (state == normalized) return;
    state = normalized;
  }

  /// Memindahkan hari aktif (`1–7`) di dalam minggu berjalan yang memuat `state`.
  void setHariDalamMingguAktif(int hari) {
    if (hari < 1 || hari > 7) return;
    final weekDates = getWeekDates(state);
    setDate(weekDates[hari - 1]);
  }

  /// Mengembalikan tanggal terpilih ke tanggal aktual hari ini (termasuk Minggu).
  void resetKeHariIni() {
    final now = ref.read(nowClockProvider)();
    setDate(now);
  }
}

final selectedDateProvider = NotifierProvider<SelectedDateNotifier, DateTime>(
  SelectedDateNotifier.new,
);

/// Derived provider hari aktif (`1=Senin..7=Minggu`) yang diturunkan langsung
/// dari [selectedDateProvider] tanpa menyimpan state independen.
final selectedHariProvider = Provider<int>((ref) {
  final selectedDate = ref.watch(selectedDateProvider);
  return getDefaultHari(selectedDate);
});

/// Stream seluruh mata kuliah dari semua semester (satu stream tunggal dari DB).
final allMatkulProvider = StreamProvider<List<MatkulData>>((ref) {
  final repository = ref.watch(matkulRepositoryProvider);
  return repository.watchAllMatkul();
});

/// Daftar mata kuliah yang sudah difilter otomatis berdasarkan [activeSemesterProvider].
final activeSemesterMatkulProvider = Provider<AsyncValue<List<MatkulData>>>((ref) {
  final activeSemester = ref.watch(activeSemesterProvider);
  return ref.watch(allMatkulProvider).whenData(
        (list) => list
            .where((m) => m.semester == activeSemester)
            .toList(growable: false),
      );
});

/// Stream daftar mata kuliah pada [hari] tertentu untuk semester aktif, urut ascending `jamMulai`.
final matkulByHariProvider =
    StreamProvider.family<List<MatkulData>, int>((ref, hari) {
  final activeSemester = ref.watch(activeSemesterProvider);
  final repository = ref.watch(matkulRepositoryProvider);
  return repository.watchMatkulByHari(hari, semester: activeSemester);
});

/// Agregasi jumlah mata kuliah per hari (`1–7`) untuk semester aktif
/// dari satu stream [allMatkulProvider].
final jadwalCountPerHariProvider = Provider<Map<int, int>>((ref) {
  final counts = <int, int>{
    for (var hari = 1; hari <= 7; hari++) hari: 0,
  };
  final matkulSemesterAktif =
      ref.watch(activeSemesterMatkulProvider).asData?.value;
  if (matkulSemesterAktif != null) {
    for (final matkul in matkulSemesterAktif) {
      if (matkul.hari >= 1 && matkul.hari <= 7) {
        counts[matkul.hari] = (counts[matkul.hari] ?? 0) + 1;
      }
    }
  }
  return counts;
});

/// Daftar warna titik (maksimal 3 paling pagi) per hari (`1–7`) untuk semester aktif.
final jadwalColorsPerHariProvider = Provider<Map<int, List<int>>>((ref) {
  final matkulSemesterAktif =
      ref.watch(activeSemesterMatkulProvider).asData?.value;
  if (matkulSemesterAktif == null) {
    return <int, List<int>>{
      for (var hari = 1; hari <= 7; hari++) hari: const <int>[],
    };
  }
  return ambilWarnaTitikPerHari(matkulSemesterAktif);
});

/// Ringkasan total SKS dan jumlah matkul untuk semester aktif.
final ringkasanSemesterAktifProvider = Provider<RingkasanSemester>((ref) {
  final matkulSemesterAktif =
      ref.watch(activeSemesterMatkulProvider).asData?.value ??
          const <MatkulData>[];
  return hitungRingkasanSemester(matkulSemesterAktif);
});

/// Ringkasan jumlah matkul & total SKS per semester (`1–14`) untuk pemilih arsip semester.
final ringkasanSemuaSemesterProvider =
    Provider<Map<int, RingkasanSemester>>((ref) {
  final allMatkul = ref.watch(allMatkulProvider).asData?.value ??
      const <MatkulData>[];
  final grouped = <int, List<MatkulData>>{
    for (var sem = 1; sem <= 14; sem++) sem: <MatkulData>[],
  };
  for (final matkul in allMatkul) {
    if (matkul.semester >= 1 && matkul.semester <= 14) {
      grouped[matkul.semester]!.add(matkul);
    }
  }
  return {
    for (var sem = 1; sem <= 14; sem++)
      sem: hitungRingkasanSemester(grouped[sem]!),
  };
});

class _CurrentTimeLifecycleObserver with WidgetsBindingObserver {
  _CurrentTimeLifecycleObserver(this._onResumed);

  final VoidCallback _onResumed;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _onResumed();
    }
  }
}

/// Notifier ticker waktu lokal dengan tepat satu `Timer` aktif yang tersinkron
/// ke pergantian menit berikutnya (`detik :00`) dan terhubung ke lifecycle aplikasi.
class CurrentTimeNotifier extends Notifier<DateTime> {
  Timer? _timer;
  _CurrentTimeLifecycleObserver? _lifecycleObserver;

  @override
  DateTime build() {
    final now = ref.read(nowClockProvider)();

    _scheduleNextMinuteTick(now);

    final binding = WidgetsBinding.instance;
    final observer = _CurrentTimeLifecycleObserver(refreshNow);
    _lifecycleObserver = observer;
    binding.addObserver(observer);

    ref.onDispose(() {
      _timer?.cancel();
      _timer = null;
      if (_lifecycleObserver != null) {
        WidgetsBinding.instance.removeObserver(_lifecycleObserver!);
        _lifecycleObserver = null;
      }
    });

    return now;
  }

  /// Segera memperbarui waktu lokal dan menjadwalkan ulang satu timer ke menit berikutnya.
  void refreshNow() {
    final now = ref.read(nowClockProvider)();
    state = now;
    _scheduleNextMinuteTick(now);
  }

  void _scheduleNextMinuteTick(DateTime from) {
    _timer?.cancel();
    final nextMinute = DateTime(
      from.year,
      from.month,
      from.day,
      from.hour,
      from.minute + 1,
    );
    final delay = nextMinute.difference(from);
    _timer = Timer(delay.isNegative ? Duration.zero : delay, () {
      refreshNow();
    });
  }
}

final currentTimeNotifierProvider =
    NotifierProvider<CurrentTimeNotifier, DateTime>(
  CurrentTimeNotifier.new,
);

/// Provider waktu lokal saat ini yang mudah di-override dengan waktu tetap pada test.
final currentTimeProvider = Provider<DateTime>((ref) {
  return ref.watch(currentTimeNotifierProvider);
});

/// Hasil operasi simpan jadwal (tambah/edit) beserta peringatan opsional
/// bila penyimpanan DB berhasil tetapi notifikasi gagal / izin ditolak.
class JadwalSaveResult {
  const JadwalSaveResult({
    required this.hari,
    required this.semester,
    this.warningMessage,
  });

  final int hari;
  final int semester;
  final String? warningMessage;
}

/// Notifier aksi CRUD asynchronous untuk modul Jadwal Kuliah
/// yang menyinkronkan pengingat notifikasi secara fail-safe antar semester.
class JadwalActionNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  Future<String?> _scheduleReminderFailSafe({
    required int matkulId,
    required String nama,
    String? ruangan,
    required int hari,
    required String jamMulai,
    required String jamSelesai,
    required int? pengingatMenit,
  }) async {
    if (pengingatMenit == null || pengingatMenit <= 0) {
      return null;
    }

    final notificationService = ref.read(notificationServiceProvider);
    try {
      final granted = await notificationService.requestPermissionIfNeeded();
      if (!granted) {
        return 'Jadwal tersimpan, tetapi pengingat tidak aktif karena izin notifikasi belum diberikan.';
      }

      final now = ref.read(nowClockProvider)();
      final scheduledDate = hitungJadwalPengingat(
        hari: hari,
        jamMulai: jamMulai,
        pengingatMenit: pengingatMenit,
        now: now,
      );
      if (scheduledDate == null) return null;

      await notificationService.scheduleJadwalReminder(
        matkulId: matkulId,
        title: buatJudulNotifikasiJadwal(
          namaMatkul: nama.trim(),
          pengingatMenit: pengingatMenit,
        ),
        body: buatIsiNotifikasiJadwal(
          jamMulai: jamMulai,
          jamSelesai: jamSelesai,
          ruangan: ruangan,
        ),
        scheduledDate: scheduledDate,
      );
      return null;
    } catch (_) {
      return 'Jadwal tersimpan, tetapi pengingat tidak dapat dijadwalkan.';
    }
  }

  Future<void> _cancelReminderFailSafe(int matkulId) async {
    try {
      await ref.read(notificationServiceProvider).cancelJadwalReminder(matkulId);
    } catch (_) {
      // Fail-safe: kegagalan pembatalan notifikasi tidak menggagalkan operasi DB.
    }
  }

  /// Berpindah semester aktif (`1–14`), membatalkan notifikasi semua matkul di
  /// semester lama, lalu menjadwalkan ulang notifikasi matkul aktif di semester baru.
  /// Mengembalikan pesan peringatan jika izin notifikasi ditolak / gagal (fail-safe).
  Future<String?> gantiSemesterAktif(int targetSemester) async {
    if (state) return null;
    state = true;
    try {
      final repo = ref.read(matkulRepositoryProvider);
      final oldSemester = await repo.getActiveSemester();
      if (oldSemester == targetSemester) {
        return null;
      }

      await repo.setActiveSemester(targetSemester);

      String? warning;
      // 1. Sinkronisasi notifikasi Jadwal dalam blok try-catch independen.
      try {
        final oldMatkulList = await repo.getMatkulBySemester(oldSemester);
        for (final matkul in oldMatkulList) {
          await _cancelReminderFailSafe(matkul.id);
        }

        final newMatkulList = await repo.getMatkulBySemester(targetSemester);
        for (final matkul in newMatkulList) {
          if (matkul.pengingatMenit != null && matkul.pengingatMenit! > 0) {
            final resultWarning = await _scheduleReminderFailSafe(
              matkulId: matkul.id,
              nama: matkul.nama,
              ruangan: matkul.ruangan,
              hari: matkul.hari,
              jamMulai: matkul.jamMulai,
              jamSelesai: matkul.jamSelesai,
              pengingatMenit: matkul.pengingatMenit,
            );
            if (resultWarning != null) {
              warning =
                  'Semester berhasil diubah, tetapi pengingat tidak aktif karena izin notifikasi belum diberikan.';
              break;
            }
          }
        }
      } catch (_) {
        // Isolasi modul: kegagalan sinkronisasi Jadwal tidak mengganggu Tugas.
      }

      // 2. Sinkronisasi notifikasi Tugas secara terpisah dalam blok try-catch independen.
      try {
        final tugasWarning = await ref
            .read(tugasActionProvider.notifier)
            .syncTugasRemindersForSemester(
              oldSemester: oldSemester,
              newSemester: targetSemester,
            );
        warning ??= tugasWarning;
      } catch (_) {
        // Isolasi modul: kegagalan sinkronisasi Tugas tidak mengganggu Jadwal.
      }

      return warning;
    } finally {
      state = false;
    }
  }

  Future<JadwalSaveResult> tambahMatkul({
    required String nama,
    String? dosen,
    String? ruangan,
    required int hari,
    required String jamMulai,
    required String jamSelesai,
    required int warna,
    int? pengingatMenit,
    int? semester,
    int sks = 3,
    int totalPertemuan = 16,
    int minKehadiranPersen = 75,
  }) async {
    final repo = ref.read(matkulRepositoryProvider);
    final activeSemester = await repo.getActiveSemester();
    final targetSemester = semester ?? activeSemester;

    if (state) {
      return JadwalSaveResult(hari: hari, semester: targetSemester);
    }
    state = true;
    try {
      final id = await repo.insertMatkul(
        nama: nama,
        dosen: dosen,
        ruangan: ruangan,
        hari: hari,
        jamMulai: jamMulai,
        jamSelesai: jamSelesai,
        warna: warna,
        pengingatMenit: pengingatMenit,
        semester: targetSemester,
        sks: sks,
        totalPertemuan: totalPertemuan,
        minKehadiranPersen: minKehadiranPersen,
      );

      String? warning;
      if (targetSemester == activeSemester) {
        warning = await _scheduleReminderFailSafe(
          matkulId: id,
          nama: nama,
          ruangan: ruangan,
          hari: hari,
          jamMulai: jamMulai,
          jamSelesai: jamSelesai,
          pengingatMenit: pengingatMenit,
        );
      }

      return JadwalSaveResult(
        hari: hari,
        semester: targetSemester,
        warningMessage: warning,
      );
    } finally {
      state = false;
    }
  }

  Future<JadwalSaveResult> ubahMatkul({
    required int id,
    required String nama,
    String? dosen,
    String? ruangan,
    required int hari,
    required String jamMulai,
    required String jamSelesai,
    required int warna,
    int? pengingatMenit,
    int? semester,
    int? sks,
    int? totalPertemuan,
    int? minKehadiranPersen,
  }) async {
    final repo = ref.read(matkulRepositoryProvider);
    final activeSemester = await repo.getActiveSemester();
    final targetSemester = semester ?? activeSemester;

    if (state) {
      return JadwalSaveResult(hari: hari, semester: targetSemester);
    }
    state = true;
    try {
      await repo.updateMatkul(
        id: id,
        nama: nama,
        dosen: dosen,
        ruangan: ruangan,
        hari: hari,
        jamMulai: jamMulai,
        jamSelesai: jamSelesai,
        warna: warna,
        pengingatMenit: pengingatMenit,
        semester: semester,
        sks: sks,
        totalPertemuan: totalPertemuan,
        minKehadiranPersen: minKehadiranPersen,
      );

      // Selalu batalkan notifikasi lama terlebih dahulu
      await _cancelReminderFailSafe(id);

      // Hanya jadwalkan ulang bila berada di semester aktif & pengingat aktif
      String? warning;
      if (targetSemester == activeSemester) {
        warning = await _scheduleReminderFailSafe(
          matkulId: id,
          nama: nama,
          ruangan: ruangan,
          hari: hari,
          jamMulai: jamMulai,
          jamSelesai: jamSelesai,
          pengingatMenit: pengingatMenit,
        );
      }

      return JadwalSaveResult(
        hari: hari,
        semester: targetSemester,
        warningMessage: warning,
      );
    } finally {
      state = false;
    }
  }

  Future<void> updateAbsensi({
    required int id,
    required int hadir,
    required int izin,
    required int sakit,
    required int alpa,
  }) async {
    await ref.read(matkulRepositoryProvider).updateAbsensi(
          id: id,
          hadir: hadir,
          izin: izin,
          sakit: sakit,
          alpa: alpa,
        );
  }

  Future<void> hapusMatkul(int id) async {
    if (state) return;
    state = true;
    try {
      await ref.read(matkulRepositoryProvider).deleteMatkul(id);
      await _cancelReminderFailSafe(id);
    } finally {
      state = false;
    }
  }
}

final jadwalActionProvider = NotifierProvider<JadwalActionNotifier, bool>(
  JadwalActionNotifier.new,
);
