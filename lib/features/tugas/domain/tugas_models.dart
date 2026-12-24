/// Status progres tugas kuliah (3 tahap).
enum StatusTugas {
  belumMulai('belum_mulai', 'Belum Mulai'),
  dikerjakan('dikerjakan', 'Dikerjakan'),
  selesai('selesai', 'Selesai');

  const StatusTugas(this.dbValue, this.label);

  final String dbValue;
  final String label;

  /// Mengonversi nilai kolom SQLite `status` ke [StatusTugas].
  static StatusTugas fromDbValue(String raw) {
    for (final item in StatusTugas.values) {
      if (item.dbValue == raw) return item;
    }
    return StatusTugas.belumMulai;
  }

  /// Status berikutnya saat pengguna mengetuk chip status cepat pada kartu.
  StatusTugas get nextStatus {
    switch (this) {
      case StatusTugas.belumMulai:
        return StatusTugas.dikerjakan;
      case StatusTugas.dikerjakan:
        return StatusTugas.selesai;
      case StatusTugas.selesai:
        return StatusTugas.belumMulai;
    }
  }
}

/// Tingkat prioritas tugas kuliah.
enum PrioritasTugas {
  rendah('rendah', 'Rendah', 1),
  sedang('sedang', 'Sedang', 2),
  tinggi('tinggi', 'Tinggi', 3);

  const PrioritasTugas(this.dbValue, this.label, this.bobot);

  final String dbValue;
  final String label;
  final int bobot;

  /// Mengonversi nilai kolom SQLite `prioritas` ke [PrioritasTugas].
  static PrioritasTugas fromDbValue(String raw) {
    for (final item in PrioritasTugas.values) {
      if (item.dbValue == raw) return item;
    }
    return PrioritasTugas.sedang;
  }
}

/// Jenis tugas kuliah.
enum JenisTugas {
  tugas('tugas', 'Tugas'),
  praktikum('praktikum', 'Praktikum'),
  proyek('proyek', 'Proyek'),
  ujian('ujian', 'Ujian');

  const JenisTugas(this.dbValue, this.label);

  final String dbValue;
  final String label;

  /// Mengonversi nilai kolom SQLite `jenis` ke [JenisTugas].
  static JenisTugas fromDbValue(String raw) {
    for (final item in JenisTugas.values) {
      if (item.dbValue == raw) return item;
    }
    return JenisTugas.tugas;
  }
}

/// Kategori Smart Grouping berdasarkan waktu deadline & status tugas.
enum GrupWaktuTugas {
  terlambat('Terlambat'),
  hariIni('Hari Ini'),
  mingguIni('Minggu Ini'),
  mendatang('Mendatang'),
  selesai('Selesai');

  const GrupWaktuTugas(this.label);

  final String label;
}

/// Model domain satu langkah sub-tugas (checklist).
class SubTugas {
  const SubTugas({
    required this.id,
    required this.tugasId,
    required this.judul,
    this.isSelesai = false,
    this.urutan = 0,
  });

  final int id;
  final int tugasId;
  final String judul;
  final bool isSelesai;
  final int urutan;

  SubTugas copyWith({
    int? id,
    int? tugasId,
    String? judul,
    bool? isSelesai,
    int? urutan,
  }) {
    return SubTugas(
      id: id ?? this.id,
      tugasId: tugasId ?? this.tugasId,
      judul: judul ?? this.judul,
      isSelesai: isSelesai ?? this.isSelesai,
      urutan: urutan ?? this.urutan,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SubTugas &&
        other.id == id &&
        other.tugasId == tugasId &&
        other.judul == judul &&
        other.isSelesai == isSelesai &&
        other.urutan == urutan;
  }

  @override
  int get hashCode => Object.hash(id, tugasId, judul, isSelesai, urutan);
}

/// Model domain tugas kuliah lengkap dengan relasi mata kuliah dan daftar sub-tugas.
class Tugas {
  const Tugas({
    required this.id,
    this.semester = 1,
    this.matkulId,
    this.namaMatkul,
    this.warnaMatkul,
    required this.judul,
    this.deskripsi = '',
    this.jenis = JenisTugas.tugas,
    this.prioritas = PrioritasTugas.sedang,
    this.status = StatusTugas.belumMulai,
    required this.deadline,
    this.pengingatMenit,
    required this.createdAt,
    this.completedAt,
    this.subTugas = const <SubTugas>[],
  });

  final int id;
  final int semester;
  final int? matkulId;
  final String? namaMatkul;
  final int? warnaMatkul;
  final String judul;
  final String deskripsi;
  final JenisTugas jenis;
  final PrioritasTugas prioritas;
  final StatusTugas status;
  final DateTime deadline;
  final int? pengingatMenit;
  final DateTime createdAt;
  final DateTime? completedAt;
  final List<SubTugas> subTugas;

  bool get isSelesai => status == StatusTugas.selesai;

  Tugas copyWith({
    int? id,
    int? semester,
    int? matkulId,
    bool clearMatkul = false,
    String? namaMatkul,
    int? warnaMatkul,
    String? judul,
    String? deskripsi,
    JenisTugas? jenis,
    PrioritasTugas? prioritas,
    StatusTugas? status,
    DateTime? deadline,
    int? pengingatMenit,
    bool clearPengingat = false,
    DateTime? createdAt,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    List<SubTugas>? subTugas,
  }) {
    return Tugas(
      id: id ?? this.id,
      semester: semester ?? this.semester,
      matkulId: clearMatkul ? null : (matkulId ?? this.matkulId),
      namaMatkul: clearMatkul ? null : (namaMatkul ?? this.namaMatkul),
      warnaMatkul: clearMatkul ? null : (warnaMatkul ?? this.warnaMatkul),
      judul: judul ?? this.judul,
      deskripsi: deskripsi ?? this.deskripsi,
      jenis: jenis ?? this.jenis,
      prioritas: prioritas ?? this.prioritas,
      status: status ?? this.status,
      deadline: deadline ?? this.deadline,
      pengingatMenit:
          clearPengingat ? null : (pengingatMenit ?? this.pengingatMenit),
      createdAt: createdAt ?? this.createdAt,
      completedAt:
          clearCompletedAt ? null : (completedAt ?? this.completedAt),
      subTugas: subTugas ?? this.subTugas,
    );
  }
}

/// Hasil perhitungan progres checklist sub-tugas.
class ProgresSubTugas {
  const ProgresSubTugas({
    required this.selesai,
    required this.total,
    required this.rasio,
  });

  final int selesai;
  final int total;
  final double rasio;

  bool get adaSubTugas => total > 0;
  bool get semuaSelesai => total > 0 && selesai == total;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProgresSubTugas &&
        other.selesai == selesai &&
        other.total == total &&
        other.rasio == rasio;
  }

  @override
  int get hashCode => Object.hash(selesai, total, rasio);
}

/// Ringkasan statistik tugas pada semester aktif.
class RingkasanTugas {
  const RingkasanTugas({
    required this.aktif,
    required this.terlambat,
    required this.selesai,
  });

  final int aktif;
  final int terlambat;
  final int selesai;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RingkasanTugas &&
        other.aktif == aktif &&
        other.terlambat == terlambat &&
        other.selesai == selesai;
  }

  @override
  int get hashCode => Object.hash(aktif, terlambat, selesai);
}
