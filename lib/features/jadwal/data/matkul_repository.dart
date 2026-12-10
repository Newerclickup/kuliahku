import 'package:drift/drift.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_exceptions.dart';
import 'package:kuliahku/features/jadwal/application/jadwal_logic.dart';
import 'package:kuliahku/features/jadwal/domain/jadwal_semester_logic.dart';

/// Repository khusus tabel `matkul` dan pengaturan semester aktif pada `app_settings`.
class MatkulRepository {
  MatkulRepository(this._db);

  static const String activeSemesterKey = 'semester_aktif';

  final AppDatabase _db;

  int _parseSemesterSetting(String? raw) {
    final parsed = int.tryParse(raw ?? '');
    if (parsed == null || parsed < 1 || parsed > 14) {
      return 1;
    }
    return parsed;
  }

  /// Stream semester aktif (`1–14`) dari tabel `app_settings`, default `1`.
  Stream<int> watchActiveSemester() {
    return _db
        .watchSetting(activeSemesterKey)
        .map(_parseSemesterSetting);
  }

  /// Mengambil semester aktif (`1–14`) satu kali dari tabel `app_settings`, default `1`.
  Future<int> getActiveSemester() async {
    final raw = await _db.getSetting(activeSemesterKey);
    return _parseSemesterSetting(raw);
  }

  /// Menyimpan semester aktif (`1–14`) pada tabel `app_settings`.
  Future<void> setActiveSemester(int semester) {
    if (semester < 1 || semester > 14) {
      throw const JadwalValidationException(
        'Semester harus di antara 1 sampai 14.',
      );
    }
    return _db.upsertSetting(activeSemesterKey, semester.toString());
  }

  /// Stream daftar mata kuliah pada [hari] tertentu (1=Senin..7=Minggu),
  /// opsional difilter berdasarkan [semester], diurutkan ascending berdasarkan `jamMulai`.
  Stream<List<MatkulData>> watchMatkulByHari(int hari, {int? semester}) {
    return (_db.select(_db.matkul)
          ..where((t) {
            final matchHari = t.hari.equals(hari);
            if (semester == null) return matchHari;
            return matchHari & t.semester.equals(semester);
          })
          ..orderBy([(t) => OrderingTerm.asc(t.jamMulai)]))
        .watch();
  }

  /// Stream seluruh data mata kuliah (juga dapat dipakai ulang di modul Tugas).
  Stream<List<MatkulData>> watchAllMatkul() {
    return _db.watchAllMatkul();
  }

  /// Mengambil daftar mata kuliah pada [hari] tertentu (opsional per [semester])
  /// satu kali dari database, diurutkan ascending berdasarkan `jamMulai`.
  Future<List<MatkulData>> getMatkulByHari(int hari, {int? semester}) {
    return (_db.select(_db.matkul)
          ..where((t) {
            final matchHari = t.hari.equals(hari);
            if (semester == null) return matchHari;
            return matchHari & t.semester.equals(semester);
          })
          ..orderBy([(t) => OrderingTerm.asc(t.jamMulai)]))
        .get();
  }

  /// Mengambil seluruh mata kuliah pada [semester] tertentu.
  Future<List<MatkulData>> getMatkulBySemester(int semester) {
    return (_db.select(_db.matkul)
          ..where((t) => t.semester.equals(semester))
          ..orderBy([
            (t) => OrderingTerm.asc(t.hari),
            (t) => OrderingTerm.asc(t.jamMulai),
          ]))
        .get();
  }

  /// Menyimpan mata kuliah baru secara aman di dalam satu transaksi database
  /// dengan validasi input, waktu, parameter akademik, dan deteksi bentrok
  /// khusus pada `semester` yang sama dan `hari` yang sama.
  Future<int> insertMatkul({
    required String nama,
    String? dosen,
    String? ruangan,
    required int hari,
    required String jamMulai,
    required String jamSelesai,
    required int warna,
    int? pengingatMenit,
    int semester = 1,
    int sks = 3,
    int totalPertemuan = 16,
    int minKehadiranPersen = 75,
  }) async {
    final trimmedNama = validasiInputMatkul(
      nama: nama,
      hari: hari,
      jamMulai: jamMulai,
      jamSelesai: jamSelesai,
    );
    validasiParameterAkademik(
      semester: semester,
      sks: sks,
      totalPertemuan: totalPertemuan,
      minKehadiranPersen: minKehadiranPersen,
    );
    final normalizedDosen = normalizeOptionalText(dosen);
    final normalizedRuangan = normalizeOptionalText(ruangan);

    return _db.transaction(() async {
      final existing = await getMatkulByHari(hari, semester: semester);
      final bentrok = cariMatkulBentrok(
        jadwalExisting: existing,
        jamMulaiBaru: jamMulai,
        jamSelesaiBaru: jamSelesai,
      );
      if (bentrok != null) {
        throw JadwalBentrokException(
          namaMatkulBentrok: bentrok.nama,
          jamMulaiBentrok: bentrok.jamMulai,
          jamSelesaiBentrok: bentrok.jamSelesai,
        );
      }

      return _db.into(_db.matkul).insert(
            MatkulCompanion.insert(
              nama: trimmedNama,
              dosen: Value(normalizedDosen),
              ruangan: Value(normalizedRuangan),
              hari: hari,
              jamMulai: jamMulai,
              jamSelesai: jamSelesai,
              warna: warna,
              pengingatMenit: Value(pengingatMenit),
              semester: Value(semester),
              sks: Value(sks),
              totalPertemuan: Value(totalPertemuan),
              minKehadiranPersen: Value(minKehadiranPersen),
            ),
          );
    });
  }

  /// Memperbarui baris mata kuliah berdasarkan [id] secara aman di dalam satu
  /// transaksi database tanpa membuat duplikasi, dengan pengecualian [id] pada
  /// pemeriksaan bentrok di `semester` yang sama.
  Future<bool> updateMatkul({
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
    final trimmedNama = validasiInputMatkul(
      nama: nama,
      hari: hari,
      jamMulai: jamMulai,
      jamSelesai: jamSelesai,
    );
    final normalizedDosen = normalizeOptionalText(dosen);
    final normalizedRuangan = normalizeOptionalText(ruangan);

    return _db.transaction(() async {
      final current = await (_db.select(_db.matkul)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (current == null) {
        throw const JadwalValidationException(
          'Mata kuliah yang dipilih tidak ditemukan.',
        );
      }

      final targetSemester = semester ?? current.semester;
      final targetSks = sks ?? current.sks;
      final targetTotalPertemuan = totalPertemuan ?? current.totalPertemuan;
      final targetMinPersen = minKehadiranPersen ?? current.minKehadiranPersen;

      validasiParameterAkademik(
        semester: targetSemester,
        sks: targetSks,
        totalPertemuan: targetTotalPertemuan,
        minKehadiranPersen: targetMinPersen,
      );

      final totalTercatat =
          current.hadir + current.izin + current.sakit + current.alpa;
      if (totalTercatat > targetTotalPertemuan) {
        throw JadwalValidationException(
          'Total pertemuan ($targetTotalPertemuan) tidak boleh lebih kecil dari '
          'pertemuan yang sudah tercatat ($totalTercatat).',
        );
      }

      final existing = await getMatkulByHari(hari, semester: targetSemester);
      final bentrok = cariMatkulBentrok(
        jadwalExisting: existing,
        jamMulaiBaru: jamMulai,
        jamSelesaiBaru: jamSelesai,
        excludeId: id,
      );
      if (bentrok != null) {
        throw JadwalBentrokException(
          namaMatkulBentrok: bentrok.nama,
          jamMulaiBentrok: bentrok.jamMulai,
          jamSelesaiBentrok: bentrok.jamSelesai,
        );
      }

      final updatedRows = await (_db.update(_db.matkul)
            ..where((t) => t.id.equals(id)))
          .write(
        MatkulCompanion(
          nama: Value(trimmedNama),
          dosen: Value(normalizedDosen),
          ruangan: Value(normalizedRuangan),
          hari: Value(hari),
          jamMulai: Value(jamMulai),
          jamSelesai: Value(jamSelesai),
          warna: Value(warna),
          pengingatMenit: Value(pengingatMenit),
          semester: Value(targetSemester),
          sks: Value(targetSks),
          totalPertemuan: Value(targetTotalPertemuan),
          minKehadiranPersen: Value(targetMinPersen),
        ),
      );

      return updatedRows > 0;
    });
  }

  /// Memperbarui counter absensi (`hadir`, `izin`, `sakit`, `alpa`) secara aman
  /// dengan validasi setiap nilai >= 0 dan total tercatat <= `totalPertemuan`.
  Future<bool> updateAbsensi({
    required int id,
    required int hadir,
    required int izin,
    required int sakit,
    required int alpa,
  }) async {
    return _db.transaction(() async {
      final current = await (_db.select(_db.matkul)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (current == null) {
        throw const JadwalValidationException(
          'Mata kuliah yang dipilih tidak ditemukan.',
        );
      }

      validasiCounterAbsensi(
        totalPertemuan: current.totalPertemuan,
        hadir: hadir,
        izin: izin,
        sakit: sakit,
        alpa: alpa,
      );

      final updatedRows = await (_db.update(_db.matkul)
            ..where((t) => t.id.equals(id)))
          .write(
        MatkulCompanion(
          hadir: Value(hadir),
          izin: Value(izin),
          sakit: Value(sakit),
          alpa: Value(alpa),
        ),
      );
      return updatedRows > 0;
    });
  }

  /// Menghapus mata kuliah berdasarkan [id].
  /// Relasi `tugas.matkulId` otomatis menjadi `NULL` (`ON DELETE SET NULL`).
  Future<int> deleteMatkul(int id) {
    return (_db.delete(_db.matkul)..where((t) => t.id.equals(id))).go();
  }
}
