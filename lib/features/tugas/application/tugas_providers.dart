import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/database/database_provider.dart';
import 'package:kuliahku/core/notifications/notification_provider.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_providers.dart';
import 'package:kuliahku/features/tugas/data/tugas_repository.dart';
import 'package:kuliahku/features/tugas/domain/tugas_logic.dart';
import 'package:kuliahku/features/tugas/domain/tugas_models.dart';

/// Provider tunggal untuk [TugasRepository].
final tugasRepositoryProvider = Provider<TugasRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return TugasRepository(db);
});

/// Stream daftar tugas pada semester aktif (`activeSemesterProvider`),
/// sudah tergabung dengan data mata kuliah dan checklist sub-tugas.
final activeSemesterTugasProvider = StreamProvider<List<Tugas>>((ref) {
  final activeSemester = ref.watch(activeSemesterProvider);
  final repository = ref.watch(tugasRepositoryProvider);
  return repository.watchTugasBySemester(activeSemester);
});

/// Stream reaktif satu tugas lengkap berdasarkan [id] (untuk BottomSheet Detail).
final tugasByIdProvider = StreamProvider.family<Tugas?, int>((ref, id) {
  final repository = ref.watch(tugasRepositoryProvider);
  return repository.watchTugasById(id);
});

/// Ringkasan statistik tugas (`aktif`, `terlambat`, `selesai`) pada semester aktif.
final tugasRingkasanProvider = Provider<RingkasanTugas>((ref) {
  final daftarTugas =
      ref.watch(activeSemesterTugasProvider).asData?.value ?? const <Tugas>[];
  final now = ref.watch(currentTimeProvider);
  return hitungRingkasanTugas(daftarTugas, now);
});

/// State filter & pencarian pada halaman Daftar Tugas.
class TugasFilterState {
  const TugasFilterState({
    this.query = '',
    this.status,
    this.matkulId,
    this.hanyaUmum = false,
    this.prioritas,
  });

  final String query;
  final StatusTugas? status;
  final int? matkulId;
  final bool hanyaUmum;
  final PrioritasTugas? prioritas;

  /// Menandakan apakah ada filter lanjutan (Mata Kuliah / Prioritas) yang aktif
  /// untuk menampilkan titik/badge indikator pada ikon Filter AppBar.
  bool get hasAdvancedFilter =>
      matkulId != null || hanyaUmum || prioritas != null;

  /// Menandakan apakah ada filter atau query pencarian apapun yang aktif.
  bool get hasAnyFilter =>
      query.trim().isNotEmpty || status != null || hasAdvancedFilter;

  TugasFilterState copyWith({
    String? query,
    StatusTugas? status,
    bool clearStatus = false,
    int? matkulId,
    bool clearMatkulId = false,
    bool? hanyaUmum,
    PrioritasTugas? prioritas,
    bool clearPrioritas = false,
  }) {
    return TugasFilterState(
      query: query ?? this.query,
      status: clearStatus ? null : (status ?? this.status),
      matkulId: clearMatkulId ? null : (matkulId ?? this.matkulId),
      hanyaUmum: hanyaUmum ?? this.hanyaUmum,
      prioritas: clearPrioritas ? null : (prioritas ?? this.prioritas),
    );
  }
}

/// Notifier filter & pencarian untuk halaman Daftar Tugas.
class TugasFilterNotifier extends Notifier<TugasFilterState> {
  @override
  TugasFilterState build() {
    // Saat berpindah semester aktif, reset filter matkul agar tidak menyaring
    // ke ID mata kuliah dari semester lama.
    ref.listen<int>(activeSemesterProvider, (previous, next) {
      if (previous != null && previous != next) {
        if (state.matkulId != null || state.hanyaUmum) {
          state = state.copyWith(clearMatkulId: true, hanyaUmum: false);
        }
      }
    });
    return const TugasFilterState();
  }

  void setQuery(String value) {
    if (state.query == value) return;
    state = state.copyWith(query: value);
  }

  void setStatus(StatusTugas? status) {
    if (status == null) {
      state = state.copyWith(clearStatus: true);
    } else {
      state = state.copyWith(status: status);
    }
  }

  void setAdvancedFilter({
    int? matkulId,
    bool hanyaUmum = false,
    PrioritasTugas? prioritas,
  }) {
    state = state.copyWith(
      matkulId: hanyaUmum ? null : matkulId,
      clearMatkulId: hanyaUmum || matkulId == null,
      hanyaUmum: hanyaUmum,
      prioritas: prioritas,
      clearPrioritas: prioritas == null,
    );
  }

  void resetAdvancedFilter() {
    state = state.copyWith(
      clearMatkulId: true,
      hanyaUmum: false,
      clearPrioritas: true,
    );
  }

  void resetAll() {
    state = const TugasFilterState();
  }
}

final tugasFilterProvider =
    NotifierProvider<TugasFilterNotifier, TugasFilterState>(
  TugasFilterNotifier.new,
);

/// Daftar tugas pada semester aktif yang sudah difilter & diurutkan secara deterministik.
final filteredTugasProvider = Provider<List<Tugas>>((ref) {
  final daftarTugas =
      ref.watch(activeSemesterTugasProvider).asData?.value ?? const <Tugas>[];
  final filter = ref.watch(tugasFilterProvider);
  return filterDanUrutkanTugas(
    daftarTugas,
    query: filter.query,
    status: filter.status,
    matkulId: filter.matkulId,
    hanyaUmum: filter.hanyaUmum,
    prioritas: filter.prioritas,
  );
});

/// Daftar tugas terfilter yang dikelompokkan dalam Smart Grouping berdasarkan [currentTimeProvider].
final groupedTugasProvider = Provider<Map<GrupWaktuTugas, List<Tugas>>>((ref) {
  final filtered = ref.watch(filteredTugasProvider);
  final now = ref.watch(currentTimeProvider);
  return kelompokkanTugasPerGrup(filtered, now);
});

/// Hasil operasi simpan tugas (tambah/edit) beserta peringatan opsional
/// bila penyimpanan DB berhasil tetapi notifikasi gagal / izin ditolak.
class TugasSaveResult {
  const TugasSaveResult({
    required this.id,
    required this.semester,
    this.warningMessage,
  });

  final int id;
  final int semester;
  final String? warningMessage;
}

/// Notifier aksi CRUD asynchronous untuk modul Daftar Tugas Kuliah
/// yang menyinkronkan pengingat deadline secara terisolasi pada namespace `200000 + id`.
class TugasActionNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  Future<String?> _scheduleReminderFailSafe({
    required int tugasId,
    required int semester,
    required int activeSemester,
    required String judul,
    String? namaMatkul,
    required StatusTugas status,
    required DateTime deadline,
    required int? pengingatMenit,
  }) async {
    if (semester != activeSemester) return null;
    final now = ref.read(nowClockProvider)();
    final triggerTime = hitungWaktuPengingatTugas(
      deadline: deadline,
      status: status,
      pengingatMenit: pengingatMenit,
      now: now,
    );
    if (triggerTime == null || pengingatMenit == null) return null;

    final notificationService = ref.read(notificationServiceProvider);
    try {
      final granted = await notificationService.requestPermissionIfNeeded();
      if (!granted) {
        return 'Tugas tersimpan, tetapi pengingat tidak aktif karena izin notifikasi belum diberikan.';
      }

      await notificationService.scheduleTugasReminder(
        tugasId: tugasId,
        title: buatJudulNotifikasiTugas(
          judulTugas: judul,
          pengingatMenit: pengingatMenit,
        ),
        body: buatIsiNotifikasiTugas(
          deadline: deadline,
          namaMatkul: namaMatkul,
        ),
        scheduledDate: triggerTime,
      );
      return null;
    } catch (_) {
      return 'Tugas tersimpan, tetapi pengingat tidak dapat dijadwalkan.';
    }
  }

  Future<void> _cancelReminderFailSafe(int tugasId) async {
    try {
      await ref.read(notificationServiceProvider).cancelTugasReminder(tugasId);
    } catch (_) {
      // Fail-safe: kegagalan pembatalan notifikasi tidak menggagalkan operasi DB.
    }
  }

  /// Sinkronisasi notifikasi pengingat Tugas saat perpindahan semester aktif.
  /// Membatalkan pengingat tugas di [oldSemester] satu per satu (`200000 + id`)
  /// dan menjadwalkan ulang tugas aktif yang masih di masa depan di [newSemester].
  /// TIDAK PERNAH memanggil `cancelAll()` ataupun menyentuh namespace Jadwal (`100000+`).
  Future<String?> syncTugasRemindersForSemester({
    required int oldSemester,
    required int newSemester,
  }) async {
    final repo = ref.read(tugasRepositoryProvider);

    final oldTugasList = await repo.getTugasBySemester(oldSemester);
    for (final tugas in oldTugasList) {
      await _cancelReminderFailSafe(tugas.id);
    }

    final newTugasList = await repo.getTugasBySemester(newSemester);
    String? warning;
    for (final tugas in newTugasList) {
      if (tugas.status == StatusTugas.selesai || tugas.pengingatMenit == null) {
        continue;
      }
      final resultWarning = await _scheduleReminderFailSafe(
        tugasId: tugas.id,
        semester: tugas.semester,
        activeSemester: newSemester,
        judul: tugas.judul,
        namaMatkul: tugas.namaMatkul,
        status: tugas.status,
        deadline: tugas.deadline,
        pengingatMenit: tugas.pengingatMenit,
      );
      if (resultWarning != null) {
        warning =
            'Semester berhasil diubah, tetapi pengingat tugas tidak aktif karena izin notifikasi belum diberikan.';
        break;
      }
    }

    return warning;
  }

  Future<TugasSaveResult> tambahTugas({
    int? semester,
    int? matkulId,
    required String judul,
    String deskripsi = '',
    JenisTugas jenis = JenisTugas.tugas,
    PrioritasTugas prioritas = PrioritasTugas.sedang,
    StatusTugas status = StatusTugas.belumMulai,
    required DateTime deadline,
    int? pengingatMenit = 1440,
  }) async {
    final matkulRepo = ref.read(matkulRepositoryProvider);
    final tugasRepo = ref.read(tugasRepositoryProvider);
    final activeSemester = await matkulRepo.getActiveSemester();
    final targetSemester = semester ?? activeSemester;

    if (state) {
      return TugasSaveResult(id: -1, semester: targetSemester);
    }
    state = true;
    try {
      final now = ref.read(nowClockProvider)();
      final id = await tugasRepo.insertTugas(
        semester: targetSemester,
        matkulId: matkulId,
        judul: judul,
        deskripsi: deskripsi,
        jenis: jenis,
        prioritas: prioritas,
        status: status,
        deadline: deadline,
        pengingatMenit: pengingatMenit,
        now: now,
      );

      final saved = await tugasRepo.getTugasById(id);
      final warning = await _scheduleReminderFailSafe(
        tugasId: id,
        semester: targetSemester,
        activeSemester: activeSemester,
        judul: saved?.judul ?? judul,
        namaMatkul: saved?.namaMatkul,
        status: status,
        deadline: deadline,
        pengingatMenit: pengingatMenit,
      );

      return TugasSaveResult(
        id: id,
        semester: targetSemester,
        warningMessage: warning,
      );
    } finally {
      state = false;
    }
  }

  Future<TugasSaveResult> ubahTugas({
    required int id,
    required int semester,
    int? matkulId,
    required String judul,
    String deskripsi = '',
    required JenisTugas jenis,
    required PrioritasTugas prioritas,
    required StatusTugas status,
    required DateTime deadline,
    int? pengingatMenit,
  }) async {
    final matkulRepo = ref.read(matkulRepositoryProvider);
    final tugasRepo = ref.read(tugasRepositoryProvider);
    final activeSemester = await matkulRepo.getActiveSemester();

    if (state) {
      return TugasSaveResult(id: id, semester: semester);
    }
    state = true;
    try {
      final now = ref.read(nowClockProvider)();
      await tugasRepo.updateTugas(
        id: id,
        semester: semester,
        matkulId: matkulId,
        judul: judul,
        deskripsi: deskripsi,
        jenis: jenis,
        prioritas: prioritas,
        status: status,
        deadline: deadline,
        pengingatMenit: pengingatMenit,
        now: now,
      );

      // Selalu batalkan notifikasi lama pada namespace 200000 + id terlebih dahulu.
      await _cancelReminderFailSafe(id);

      // Jadwalkan ulang hanya jika di semester aktif, belum selesai, dan masih di masa depan.
      final saved = await tugasRepo.getTugasById(id);
      final warning = await _scheduleReminderFailSafe(
        tugasId: id,
        semester: semester,
        activeSemester: activeSemester,
        judul: saved?.judul ?? judul,
        namaMatkul: saved?.namaMatkul,
        status: status,
        deadline: deadline,
        pengingatMenit: pengingatMenit,
      );

      return TugasSaveResult(
        id: id,
        semester: semester,
        warningMessage: warning,
      );
    } finally {
      state = false;
    }
  }

  Future<String?> ubahStatusTugas({
    required int id,
    required StatusTugas status,
  }) async {
    final matkulRepo = ref.read(matkulRepositoryProvider);
    final tugasRepo = ref.read(tugasRepositoryProvider);
    final now = ref.read(nowClockProvider)();

    await tugasRepo.updateStatusTugas(
      id: id,
      status: status,
      now: now,
    );

    if (status == StatusTugas.selesai) {
      await _cancelReminderFailSafe(id);
      return null;
    }

    final saved = await tugasRepo.getTugasById(id);
    if (saved == null) return null;

    await _cancelReminderFailSafe(id);
    final activeSemester = await matkulRepo.getActiveSemester();
    return _scheduleReminderFailSafe(
      tugasId: saved.id,
      semester: saved.semester,
      activeSemester: activeSemester,
      judul: saved.judul,
      namaMatkul: saved.namaMatkul,
      status: saved.status,
      deadline: saved.deadline,
      pengingatMenit: saved.pengingatMenit,
    );
  }

  Future<void> hapusTugas(int id) async {
    if (state) return;
    state = true;
    try {
      await ref.read(tugasRepositoryProvider).deleteTugas(id);
      await _cancelReminderFailSafe(id);
    } finally {
      state = false;
    }
  }

  Future<int> tambahSubTugas({
    required int tugasId,
    required String judul,
  }) {
    return ref.read(tugasRepositoryProvider).insertSubTugas(
          tugasId: tugasId,
          judul: judul,
        );
  }

  Future<bool> toggleSubTugas({
    required int subTugasId,
    required bool isSelesai,
  }) {
    return ref.read(tugasRepositoryProvider).toggleSubTugas(
          subTugasId: subTugasId,
          isSelesai: isSelesai,
        );
  }

  Future<void> hapusSubTugas(int subTugasId) async {
    await ref.read(tugasRepositoryProvider).deleteSubTugas(subTugasId);
  }
}

final tugasActionProvider = NotifierProvider<TugasActionNotifier, bool>(
  TugasActionNotifier.new,
);
