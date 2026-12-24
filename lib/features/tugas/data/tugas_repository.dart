import 'package:drift/drift.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/features/tugas/application/tugas_exceptions.dart';
import 'package:kuliahku/features/tugas/domain/tugas_models.dart';

/// Repository khusus tabel `tugas` dan `sub_tugas` beserta relasi `matkul`.
class TugasRepository {
  TugasRepository(this._db);

  final AppDatabase _db;

  String _validasiJudul(String judul, {String label = 'Judul tugas'}) {
    final trimmed = judul.trim();
    if (trimmed.isEmpty) {
      throw TugasValidationException('$label wajib diisi.');
    }
    return trimmed;
  }

  void _validasiSemester(int semester) {
    if (semester < 1 || semester > 14) {
      throw const TugasValidationException(
        'Semester harus di antara 1 sampai 14.',
      );
    }
  }

  List<Tugas> _mapJoinedRows(List<TypedResult> rows) {
    final grouped = <int, _TugasRowBuilder>{};

    for (final row in rows) {
      final tugasData = row.readTable(_db.tugas);
      final matkulData = row.readTableOrNull(_db.matkul);
      final subTugasData = row.readTableOrNull(_db.subTugas);

      final builder = grouped.putIfAbsent(
        tugasData.id,
        () => _TugasRowBuilder(
          tugasData: tugasData,
          matkulData: matkulData,
        ),
      );

      if (subTugasData != null) {
        builder.subTugasList.add(
          SubTugas(
            id: subTugasData.id,
            tugasId: subTugasData.tugasId,
            judul: subTugasData.judul,
            isSelesai: subTugasData.isSelesai,
            urutan: subTugasData.urutan,
          ),
        );
      }
    }

    return grouped.values.map((b) => b.build()).toList(growable: false);
  }

  JoinedSelectStatement<HasResultSet, dynamic> _baseJoinedQuery() {
    return _db.select(_db.tugas).join([
      leftOuterJoin(
        _db.matkul,
        _db.matkul.id.equalsExp(_db.tugas.matkulId),
      ),
      leftOuterJoin(
        _db.subTugas,
        _db.subTugas.tugasId.equalsExp(_db.tugas.id),
      ),
    ]);
  }

  /// Stream daftar tugas untuk [semester] tertentu, sudah dilengkapi data
  /// mata kuliah (`nama`, `warna`) dan daftar `sub_tugas` secara efisien.
  Stream<List<Tugas>> watchTugasBySemester(int semester) {
    final query = _baseJoinedQuery()
      ..where(_db.tugas.semester.equals(semester))
      ..orderBy([
        OrderingTerm.asc(_db.tugas.deadline),
        OrderingTerm.asc(_db.tugas.id),
        OrderingTerm.asc(_db.subTugas.urutan),
        OrderingTerm.asc(_db.subTugas.id),
      ]);

    return query.watch().map(_mapJoinedRows);
  }

  /// Stream satu tugas lengkap berdasarkan [id] secara reaktif.
  Stream<Tugas?> watchTugasById(int id) {
    final query = _baseJoinedQuery()
      ..where(_db.tugas.id.equals(id))
      ..orderBy([
        OrderingTerm.asc(_db.subTugas.urutan),
        OrderingTerm.asc(_db.subTugas.id),
      ]);

    return query.watch().map((rows) {
      final mapped = _mapJoinedRows(rows);
      return mapped.isEmpty ? null : mapped.first;
    });
  }

  /// Mengambil seluruh tugas pada [semester] tertentu satu kali dari DB.
  Future<List<Tugas>> getTugasBySemester(int semester) async {
    final query = _baseJoinedQuery()
      ..where(_db.tugas.semester.equals(semester))
      ..orderBy([
        OrderingTerm.asc(_db.tugas.deadline),
        OrderingTerm.asc(_db.tugas.id),
        OrderingTerm.asc(_db.subTugas.urutan),
        OrderingTerm.asc(_db.subTugas.id),
      ]);

    final rows = await query.get();
    return _mapJoinedRows(rows);
  }

  /// Mengambil satu tugas lengkap berdasarkan [id] satu kali dari DB.
  Future<Tugas?> getTugasById(int id) async {
    final query = _baseJoinedQuery()
      ..where(_db.tugas.id.equals(id))
      ..orderBy([
        OrderingTerm.asc(_db.subTugas.urutan),
        OrderingTerm.asc(_db.subTugas.id),
      ]);

    final rows = await query.get();
    final mapped = _mapJoinedRows(rows);
    return mapped.isEmpty ? null : mapped.first;
  }

  /// Menyimpan tugas baru ke database.
  Future<int> insertTugas({
    required int semester,
    int? matkulId,
    required String judul,
    String deskripsi = '',
    JenisTugas jenis = JenisTugas.tugas,
    PrioritasTugas prioritas = PrioritasTugas.sedang,
    StatusTugas status = StatusTugas.belumMulai,
    required DateTime deadline,
    int? pengingatMenit,
    DateTime? now,
  }) async {
    final trimmedJudul = _validasiJudul(judul);
    _validasiSemester(semester);
    final timestamp = now ?? DateTime.now();

    return _db.into(_db.tugas).insert(
          TugasCompanion.insert(
            semester: Value(semester),
            matkulId: Value(matkulId),
            judul: trimmedJudul,
            deskripsi: Value(deskripsi.trim()),
            jenis: Value(jenis.dbValue),
            prioritas: Value(prioritas.dbValue),
            status: Value(status.dbValue),
            deadline: deadline,
            pengingatMenit: Value(pengingatMenit),
            createdAt: Value(timestamp),
            completedAt: Value(
              status == StatusTugas.selesai ? timestamp : null,
            ),
          ),
        );
  }

  /// Memperbarui tugas berdasarkan [id] sambil menjaga konsistensi `completedAt`.
  Future<bool> updateTugas({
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
    DateTime? now,
  }) async {
    final trimmedJudul = _validasiJudul(judul);
    _validasiSemester(semester);
    final timestamp = now ?? DateTime.now();

    return _db.transaction(() async {
      final current = await (_db.select(_db.tugas)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (current == null) {
        throw const TugasValidationException(
          'Tugas yang dipilih tidak ditemukan.',
        );
      }

      final DateTime? nextCompletedAt;
      if (status == StatusTugas.selesai) {
        nextCompletedAt = current.completedAt ?? timestamp;
      } else {
        nextCompletedAt = null;
      }

      final updatedRows = await (_db.update(_db.tugas)
            ..where((t) => t.id.equals(id)))
          .write(
        TugasCompanion(
          semester: Value(semester),
          matkulId: Value(matkulId),
          judul: Value(trimmedJudul),
          deskripsi: Value(deskripsi.trim()),
          jenis: Value(jenis.dbValue),
          prioritas: Value(prioritas.dbValue),
          status: Value(status.dbValue),
          deadline: Value(deadline),
          pengingatMenit: Value(pengingatMenit),
          completedAt: Value(nextCompletedAt),
        ),
      );

      return updatedRows > 0;
    });
  }

  /// Memperbarui status tugas (3 tahap) secara atomik beserta `completedAt`.
  Future<bool> updateStatusTugas({
    required int id,
    required StatusTugas status,
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();

    return _db.transaction(() async {
      final current = await (_db.select(_db.tugas)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (current == null) {
        throw const TugasValidationException(
          'Tugas yang dipilih tidak ditemukan.',
        );
      }

      final DateTime? nextCompletedAt;
      if (status == StatusTugas.selesai) {
        nextCompletedAt = current.completedAt ?? timestamp;
      } else {
        nextCompletedAt = null;
      }

      final updatedRows = await (_db.update(_db.tugas)
            ..where((t) => t.id.equals(id)))
          .write(
        TugasCompanion(
          status: Value(status.dbValue),
          completedAt: Value(nextCompletedAt),
        ),
      );
      return updatedRows > 0;
    });
  }

  /// Menghapus tugas berdasarkan [id].
  /// Seluruh `sub_tugas` terkait otomatis ikut terhapus (`ON DELETE CASCADE`).
  Future<int> deleteTugas(int id) {
    return (_db.delete(_db.tugas)..where((t) => t.id.equals(id))).go();
  }

  /// Menambahkan satu langkah checklist sub-tugas baru pada [tugasId].
  Future<int> insertSubTugas({
    required int tugasId,
    required String judul,
  }) async {
    final trimmedJudul = _validasiJudul(judul, label: 'Judul sub-tugas');

    return _db.transaction(() async {
      final existing = await (_db.select(_db.subTugas)
            ..where((t) => t.tugasId.equals(tugasId))
            ..orderBy([(t) => OrderingTerm.desc(t.urutan)])
            ..limit(1))
          .getSingleOrNull();

      final nextUrutan = existing == null ? 0 : existing.urutan + 1;

      return _db.into(_db.subTugas).insert(
            SubTugasCompanion.insert(
              tugasId: tugasId,
              judul: trimmedJudul,
              urutan: Value(nextUrutan),
            ),
          );
    });
  }

  /// Mengubah status centang satu sub-tugas.
  /// Jika semua sub-tugas telah dicentang dan status induk masih `belum_mulai`,
  /// status induk otomatis dinaikkan ke `dikerjakan`.
  /// Mengembalikan `true` jika status tugas induk ikut dinaikkan ke `dikerjakan`.
  Future<bool> toggleSubTugas({
    required int subTugasId,
    required bool isSelesai,
  }) async {
    return _db.transaction(() async {
      final item = await (_db.select(_db.subTugas)
            ..where((t) => t.id.equals(subTugasId)))
          .getSingleOrNull();
      if (item == null) {
        return false;
      }

      await (_db.update(_db.subTugas)..where((t) => t.id.equals(subTugasId)))
          .write(
        SubTugasCompanion(isSelesai: Value(isSelesai)),
      );

      if (!isSelesai) {
        return false;
      }

      final allItems = await (_db.select(_db.subTugas)
            ..where((t) => t.tugasId.equals(item.tugasId)))
          .get();
      final allChecked =
          allItems.isNotEmpty && allItems.every((e) => e.isSelesai);
      if (!allChecked) {
        return false;
      }

      final parent = await (_db.select(_db.tugas)
            ..where((t) => t.id.equals(item.tugasId)))
          .getSingleOrNull();
      if (parent != null &&
          StatusTugas.fromDbValue(parent.status) == StatusTugas.belumMulai) {
        await (_db.update(_db.tugas)..where((t) => t.id.equals(parent.id)))
            .write(
          TugasCompanion(
            status: Value(StatusTugas.dikerjakan.dbValue),
          ),
        );
        return true;
      }

      return false;
    });
  }

  /// Menghapus satu sub-tugas berdasarkan [subTugasId].
  Future<int> deleteSubTugas(int subTugasId) {
    return (_db.delete(_db.subTugas)..where((t) => t.id.equals(subTugasId)))
        .go();
  }
}

class _TugasRowBuilder {
  _TugasRowBuilder({
    required this.tugasData,
    required this.matkulData,
  });

  final TugasData tugasData;
  final MatkulData? matkulData;
  final List<SubTugas> subTugasList = <SubTugas>[];

  Tugas build() {
    return Tugas(
      id: tugasData.id,
      semester: tugasData.semester,
      matkulId: tugasData.matkulId,
      namaMatkul: matkulData?.nama,
      warnaMatkul: matkulData?.warna,
      judul: tugasData.judul,
      deskripsi: tugasData.deskripsi,
      jenis: JenisTugas.fromDbValue(tugasData.jenis),
      prioritas: PrioritasTugas.fromDbValue(tugasData.prioritas),
      status: StatusTugas.fromDbValue(tugasData.status),
      deadline: tugasData.deadline,
      pengingatMenit: tugasData.pengingatMenit,
      createdAt: tugasData.createdAt,
      completedAt: tugasData.completedAt,
      subTugas: List<SubTugas>.unmodifiable(subTugasList),
    );
  }
}
