import 'package:drift/drift.dart';
import 'package:kuliahku/core/database/app_database.dart';

class TugasWithMatkul {
  final TugasData tugas;
  final MatkulData? matkul;

  const TugasWithMatkul({
    required this.tugas,
    this.matkul,
  });
}

class TugasRepository {
  final AppDatabase _db;

  TugasRepository(this._db);

  Stream<List<TugasWithMatkul>> watchAllTugas() {
    final query = _db.select(_db.tugas).join([
      leftOuterJoin(_db.matkul, _db.matkul.id.equalsExp(_db.tugas.matkulId)),
    ]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return TugasWithMatkul(
          tugas: row.readTable(_db.tugas),
          matkul: row.readTableOrNull(_db.matkul),
        );
      }).toList();
    });
  }

  Future<int> insertTugas({
    required String judul,
    String? deskripsi,
    int? matkulId,
    required DateTime deadline,
    required int prioritas,
    int? pengingatMenit,
  }) {
    return _db.into(_db.tugas).insert(
          TugasCompanion.insert(
            judul: judul,
            deskripsi: Value(deskripsi),
            matkulId: Value(matkulId),
            deadline: deadline,
            prioritas: prioritas,
            pengingatMenit: Value(pengingatMenit),
          ),
        );
  }

  Future<int> restoreTugas(TugasData data) {
    return _db.into(_db.tugas).insert(data.toCompanion(false));
  }

  Future<bool> updateTugas(TugasData data) {
    return _db.update(_db.tugas).replace(data);
  }

  Future<void> toggleSelesai(int id, bool selesai) {
    return (_db.update(_db.tugas)..where((t) => t.id.equals(id)))
        .write(TugasCompanion(selesai: Value(selesai)));
  }

  Future<int> deleteTugas(int id) {
    return (_db.delete(_db.tugas)..where((t) => t.id.equals(id))).go();
  }
}