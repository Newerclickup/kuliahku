// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $MatkulTable extends Matkul with TableInfo<$MatkulTable, MatkulData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatkulTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dosenMeta = const VerificationMeta('dosen');
  @override
  late final GeneratedColumn<String> dosen = GeneratedColumn<String>(
    'dosen',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ruanganMeta = const VerificationMeta(
    'ruangan',
  );
  @override
  late final GeneratedColumn<String> ruangan = GeneratedColumn<String>(
    'ruangan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hariMeta = const VerificationMeta('hari');
  @override
  late final GeneratedColumn<int> hari = GeneratedColumn<int>(
    'hari',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jamMulaiMeta = const VerificationMeta(
    'jamMulai',
  );
  @override
  late final GeneratedColumn<String> jamMulai = GeneratedColumn<String>(
    'jam_mulai',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 5,
      maxTextLength: 5,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jamSelesaiMeta = const VerificationMeta(
    'jamSelesai',
  );
  @override
  late final GeneratedColumn<String> jamSelesai = GeneratedColumn<String>(
    'jam_selesai',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 5,
      maxTextLength: 5,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _warnaMeta = const VerificationMeta('warna');
  @override
  late final GeneratedColumn<int> warna = GeneratedColumn<int>(
    'warna',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pengingatMenitMeta = const VerificationMeta(
    'pengingatMenit',
  );
  @override
  late final GeneratedColumn<int> pengingatMenit = GeneratedColumn<int>(
    'pengingat_menit',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _semesterMeta = const VerificationMeta(
    'semester',
  );
  @override
  late final GeneratedColumn<int> semester = GeneratedColumn<int>(
    'semester',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _sksMeta = const VerificationMeta('sks');
  @override
  late final GeneratedColumn<int> sks = GeneratedColumn<int>(
    'sks',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _totalPertemuanMeta = const VerificationMeta(
    'totalPertemuan',
  );
  @override
  late final GeneratedColumn<int> totalPertemuan = GeneratedColumn<int>(
    'total_pertemuan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(16),
  );
  static const VerificationMeta _minKehadiranPersenMeta =
      const VerificationMeta('minKehadiranPersen');
  @override
  late final GeneratedColumn<int> minKehadiranPersen = GeneratedColumn<int>(
    'min_kehadiran_persen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(75),
  );
  static const VerificationMeta _hadirMeta = const VerificationMeta('hadir');
  @override
  late final GeneratedColumn<int> hadir = GeneratedColumn<int>(
    'hadir',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _izinMeta = const VerificationMeta('izin');
  @override
  late final GeneratedColumn<int> izin = GeneratedColumn<int>(
    'izin',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sakitMeta = const VerificationMeta('sakit');
  @override
  late final GeneratedColumn<int> sakit = GeneratedColumn<int>(
    'sakit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _alpaMeta = const VerificationMeta('alpa');
  @override
  late final GeneratedColumn<int> alpa = GeneratedColumn<int>(
    'alpa',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nama,
    dosen,
    ruangan,
    hari,
    jamMulai,
    jamSelesai,
    warna,
    pengingatMenit,
    semester,
    sks,
    totalPertemuan,
    minKehadiranPersen,
    hadir,
    izin,
    sakit,
    alpa,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'matkul';
  @override
  VerificationContext validateIntegrity(
    Insertable<MatkulData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('dosen')) {
      context.handle(
        _dosenMeta,
        dosen.isAcceptableOrUnknown(data['dosen']!, _dosenMeta),
      );
    }
    if (data.containsKey('ruangan')) {
      context.handle(
        _ruanganMeta,
        ruangan.isAcceptableOrUnknown(data['ruangan']!, _ruanganMeta),
      );
    }
    if (data.containsKey('hari')) {
      context.handle(
        _hariMeta,
        hari.isAcceptableOrUnknown(data['hari']!, _hariMeta),
      );
    } else if (isInserting) {
      context.missing(_hariMeta);
    }
    if (data.containsKey('jam_mulai')) {
      context.handle(
        _jamMulaiMeta,
        jamMulai.isAcceptableOrUnknown(data['jam_mulai']!, _jamMulaiMeta),
      );
    } else if (isInserting) {
      context.missing(_jamMulaiMeta);
    }
    if (data.containsKey('jam_selesai')) {
      context.handle(
        _jamSelesaiMeta,
        jamSelesai.isAcceptableOrUnknown(data['jam_selesai']!, _jamSelesaiMeta),
      );
    } else if (isInserting) {
      context.missing(_jamSelesaiMeta);
    }
    if (data.containsKey('warna')) {
      context.handle(
        _warnaMeta,
        warna.isAcceptableOrUnknown(data['warna']!, _warnaMeta),
      );
    } else if (isInserting) {
      context.missing(_warnaMeta);
    }
    if (data.containsKey('pengingat_menit')) {
      context.handle(
        _pengingatMenitMeta,
        pengingatMenit.isAcceptableOrUnknown(
          data['pengingat_menit']!,
          _pengingatMenitMeta,
        ),
      );
    }
    if (data.containsKey('semester')) {
      context.handle(
        _semesterMeta,
        semester.isAcceptableOrUnknown(data['semester']!, _semesterMeta),
      );
    }
    if (data.containsKey('sks')) {
      context.handle(
        _sksMeta,
        sks.isAcceptableOrUnknown(data['sks']!, _sksMeta),
      );
    }
    if (data.containsKey('total_pertemuan')) {
      context.handle(
        _totalPertemuanMeta,
        totalPertemuan.isAcceptableOrUnknown(
          data['total_pertemuan']!,
          _totalPertemuanMeta,
        ),
      );
    }
    if (data.containsKey('min_kehadiran_persen')) {
      context.handle(
        _minKehadiranPersenMeta,
        minKehadiranPersen.isAcceptableOrUnknown(
          data['min_kehadiran_persen']!,
          _minKehadiranPersenMeta,
        ),
      );
    }
    if (data.containsKey('hadir')) {
      context.handle(
        _hadirMeta,
        hadir.isAcceptableOrUnknown(data['hadir']!, _hadirMeta),
      );
    }
    if (data.containsKey('izin')) {
      context.handle(
        _izinMeta,
        izin.isAcceptableOrUnknown(data['izin']!, _izinMeta),
      );
    }
    if (data.containsKey('sakit')) {
      context.handle(
        _sakitMeta,
        sakit.isAcceptableOrUnknown(data['sakit']!, _sakitMeta),
      );
    }
    if (data.containsKey('alpa')) {
      context.handle(
        _alpaMeta,
        alpa.isAcceptableOrUnknown(data['alpa']!, _alpaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MatkulData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MatkulData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      dosen: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dosen'],
      ),
      ruangan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ruangan'],
      ),
      hari: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hari'],
      )!,
      jamMulai: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jam_mulai'],
      )!,
      jamSelesai: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jam_selesai'],
      )!,
      warna: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}warna'],
      )!,
      pengingatMenit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pengingat_menit'],
      ),
      semester: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}semester'],
      )!,
      sks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sks'],
      )!,
      totalPertemuan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_pertemuan'],
      )!,
      minKehadiranPersen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_kehadiran_persen'],
      )!,
      hadir: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hadir'],
      )!,
      izin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}izin'],
      )!,
      sakit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sakit'],
      )!,
      alpa: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}alpa'],
      )!,
    );
  }

  @override
  $MatkulTable createAlias(String alias) {
    return $MatkulTable(attachedDatabase, alias);
  }
}

class MatkulData extends DataClass implements Insertable<MatkulData> {
  final int id;
  final String nama;
  final String? dosen;
  final String? ruangan;
  final int hari;
  final String jamMulai;
  final String jamSelesai;
  final int warna;
  final int? pengingatMenit;
  final int semester;
  final int sks;
  final int totalPertemuan;
  final int minKehadiranPersen;
  final int hadir;
  final int izin;
  final int sakit;
  final int alpa;
  const MatkulData({
    required this.id,
    required this.nama,
    this.dosen,
    this.ruangan,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
    required this.warna,
    this.pengingatMenit,
    required this.semester,
    required this.sks,
    required this.totalPertemuan,
    required this.minKehadiranPersen,
    required this.hadir,
    required this.izin,
    required this.sakit,
    required this.alpa,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nama'] = Variable<String>(nama);
    if (!nullToAbsent || dosen != null) {
      map['dosen'] = Variable<String>(dosen);
    }
    if (!nullToAbsent || ruangan != null) {
      map['ruangan'] = Variable<String>(ruangan);
    }
    map['hari'] = Variable<int>(hari);
    map['jam_mulai'] = Variable<String>(jamMulai);
    map['jam_selesai'] = Variable<String>(jamSelesai);
    map['warna'] = Variable<int>(warna);
    if (!nullToAbsent || pengingatMenit != null) {
      map['pengingat_menit'] = Variable<int>(pengingatMenit);
    }
    map['semester'] = Variable<int>(semester);
    map['sks'] = Variable<int>(sks);
    map['total_pertemuan'] = Variable<int>(totalPertemuan);
    map['min_kehadiran_persen'] = Variable<int>(minKehadiranPersen);
    map['hadir'] = Variable<int>(hadir);
    map['izin'] = Variable<int>(izin);
    map['sakit'] = Variable<int>(sakit);
    map['alpa'] = Variable<int>(alpa);
    return map;
  }

  MatkulCompanion toCompanion(bool nullToAbsent) {
    return MatkulCompanion(
      id: Value(id),
      nama: Value(nama),
      dosen: dosen == null && nullToAbsent
          ? const Value.absent()
          : Value(dosen),
      ruangan: ruangan == null && nullToAbsent
          ? const Value.absent()
          : Value(ruangan),
      hari: Value(hari),
      jamMulai: Value(jamMulai),
      jamSelesai: Value(jamSelesai),
      warna: Value(warna),
      pengingatMenit: pengingatMenit == null && nullToAbsent
          ? const Value.absent()
          : Value(pengingatMenit),
      semester: Value(semester),
      sks: Value(sks),
      totalPertemuan: Value(totalPertemuan),
      minKehadiranPersen: Value(minKehadiranPersen),
      hadir: Value(hadir),
      izin: Value(izin),
      sakit: Value(sakit),
      alpa: Value(alpa),
    );
  }

  factory MatkulData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MatkulData(
      id: serializer.fromJson<int>(json['id']),
      nama: serializer.fromJson<String>(json['nama']),
      dosen: serializer.fromJson<String?>(json['dosen']),
      ruangan: serializer.fromJson<String?>(json['ruangan']),
      hari: serializer.fromJson<int>(json['hari']),
      jamMulai: serializer.fromJson<String>(json['jamMulai']),
      jamSelesai: serializer.fromJson<String>(json['jamSelesai']),
      warna: serializer.fromJson<int>(json['warna']),
      pengingatMenit: serializer.fromJson<int?>(json['pengingatMenit']),
      semester: serializer.fromJson<int>(json['semester']),
      sks: serializer.fromJson<int>(json['sks']),
      totalPertemuan: serializer.fromJson<int>(json['totalPertemuan']),
      minKehadiranPersen: serializer.fromJson<int>(json['minKehadiranPersen']),
      hadir: serializer.fromJson<int>(json['hadir']),
      izin: serializer.fromJson<int>(json['izin']),
      sakit: serializer.fromJson<int>(json['sakit']),
      alpa: serializer.fromJson<int>(json['alpa']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nama': serializer.toJson<String>(nama),
      'dosen': serializer.toJson<String?>(dosen),
      'ruangan': serializer.toJson<String?>(ruangan),
      'hari': serializer.toJson<int>(hari),
      'jamMulai': serializer.toJson<String>(jamMulai),
      'jamSelesai': serializer.toJson<String>(jamSelesai),
      'warna': serializer.toJson<int>(warna),
      'pengingatMenit': serializer.toJson<int?>(pengingatMenit),
      'semester': serializer.toJson<int>(semester),
      'sks': serializer.toJson<int>(sks),
      'totalPertemuan': serializer.toJson<int>(totalPertemuan),
      'minKehadiranPersen': serializer.toJson<int>(minKehadiranPersen),
      'hadir': serializer.toJson<int>(hadir),
      'izin': serializer.toJson<int>(izin),
      'sakit': serializer.toJson<int>(sakit),
      'alpa': serializer.toJson<int>(alpa),
    };
  }

  MatkulData copyWith({
    int? id,
    String? nama,
    Value<String?> dosen = const Value.absent(),
    Value<String?> ruangan = const Value.absent(),
    int? hari,
    String? jamMulai,
    String? jamSelesai,
    int? warna,
    Value<int?> pengingatMenit = const Value.absent(),
    int? semester,
    int? sks,
    int? totalPertemuan,
    int? minKehadiranPersen,
    int? hadir,
    int? izin,
    int? sakit,
    int? alpa,
  }) => MatkulData(
    id: id ?? this.id,
    nama: nama ?? this.nama,
    dosen: dosen.present ? dosen.value : this.dosen,
    ruangan: ruangan.present ? ruangan.value : this.ruangan,
    hari: hari ?? this.hari,
    jamMulai: jamMulai ?? this.jamMulai,
    jamSelesai: jamSelesai ?? this.jamSelesai,
    warna: warna ?? this.warna,
    pengingatMenit: pengingatMenit.present
        ? pengingatMenit.value
        : this.pengingatMenit,
    semester: semester ?? this.semester,
    sks: sks ?? this.sks,
    totalPertemuan: totalPertemuan ?? this.totalPertemuan,
    minKehadiranPersen: minKehadiranPersen ?? this.minKehadiranPersen,
    hadir: hadir ?? this.hadir,
    izin: izin ?? this.izin,
    sakit: sakit ?? this.sakit,
    alpa: alpa ?? this.alpa,
  );
  MatkulData copyWithCompanion(MatkulCompanion data) {
    return MatkulData(
      id: data.id.present ? data.id.value : this.id,
      nama: data.nama.present ? data.nama.value : this.nama,
      dosen: data.dosen.present ? data.dosen.value : this.dosen,
      ruangan: data.ruangan.present ? data.ruangan.value : this.ruangan,
      hari: data.hari.present ? data.hari.value : this.hari,
      jamMulai: data.jamMulai.present ? data.jamMulai.value : this.jamMulai,
      jamSelesai: data.jamSelesai.present
          ? data.jamSelesai.value
          : this.jamSelesai,
      warna: data.warna.present ? data.warna.value : this.warna,
      pengingatMenit: data.pengingatMenit.present
          ? data.pengingatMenit.value
          : this.pengingatMenit,
      semester: data.semester.present ? data.semester.value : this.semester,
      sks: data.sks.present ? data.sks.value : this.sks,
      totalPertemuan: data.totalPertemuan.present
          ? data.totalPertemuan.value
          : this.totalPertemuan,
      minKehadiranPersen: data.minKehadiranPersen.present
          ? data.minKehadiranPersen.value
          : this.minKehadiranPersen,
      hadir: data.hadir.present ? data.hadir.value : this.hadir,
      izin: data.izin.present ? data.izin.value : this.izin,
      sakit: data.sakit.present ? data.sakit.value : this.sakit,
      alpa: data.alpa.present ? data.alpa.value : this.alpa,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MatkulData(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('dosen: $dosen, ')
          ..write('ruangan: $ruangan, ')
          ..write('hari: $hari, ')
          ..write('jamMulai: $jamMulai, ')
          ..write('jamSelesai: $jamSelesai, ')
          ..write('warna: $warna, ')
          ..write('pengingatMenit: $pengingatMenit, ')
          ..write('semester: $semester, ')
          ..write('sks: $sks, ')
          ..write('totalPertemuan: $totalPertemuan, ')
          ..write('minKehadiranPersen: $minKehadiranPersen, ')
          ..write('hadir: $hadir, ')
          ..write('izin: $izin, ')
          ..write('sakit: $sakit, ')
          ..write('alpa: $alpa')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nama,
    dosen,
    ruangan,
    hari,
    jamMulai,
    jamSelesai,
    warna,
    pengingatMenit,
    semester,
    sks,
    totalPertemuan,
    minKehadiranPersen,
    hadir,
    izin,
    sakit,
    alpa,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MatkulData &&
          other.id == this.id &&
          other.nama == this.nama &&
          other.dosen == this.dosen &&
          other.ruangan == this.ruangan &&
          other.hari == this.hari &&
          other.jamMulai == this.jamMulai &&
          other.jamSelesai == this.jamSelesai &&
          other.warna == this.warna &&
          other.pengingatMenit == this.pengingatMenit &&
          other.semester == this.semester &&
          other.sks == this.sks &&
          other.totalPertemuan == this.totalPertemuan &&
          other.minKehadiranPersen == this.minKehadiranPersen &&
          other.hadir == this.hadir &&
          other.izin == this.izin &&
          other.sakit == this.sakit &&
          other.alpa == this.alpa);
}

class MatkulCompanion extends UpdateCompanion<MatkulData> {
  final Value<int> id;
  final Value<String> nama;
  final Value<String?> dosen;
  final Value<String?> ruangan;
  final Value<int> hari;
  final Value<String> jamMulai;
  final Value<String> jamSelesai;
  final Value<int> warna;
  final Value<int?> pengingatMenit;
  final Value<int> semester;
  final Value<int> sks;
  final Value<int> totalPertemuan;
  final Value<int> minKehadiranPersen;
  final Value<int> hadir;
  final Value<int> izin;
  final Value<int> sakit;
  final Value<int> alpa;
  const MatkulCompanion({
    this.id = const Value.absent(),
    this.nama = const Value.absent(),
    this.dosen = const Value.absent(),
    this.ruangan = const Value.absent(),
    this.hari = const Value.absent(),
    this.jamMulai = const Value.absent(),
    this.jamSelesai = const Value.absent(),
    this.warna = const Value.absent(),
    this.pengingatMenit = const Value.absent(),
    this.semester = const Value.absent(),
    this.sks = const Value.absent(),
    this.totalPertemuan = const Value.absent(),
    this.minKehadiranPersen = const Value.absent(),
    this.hadir = const Value.absent(),
    this.izin = const Value.absent(),
    this.sakit = const Value.absent(),
    this.alpa = const Value.absent(),
  });
  MatkulCompanion.insert({
    this.id = const Value.absent(),
    required String nama,
    this.dosen = const Value.absent(),
    this.ruangan = const Value.absent(),
    required int hari,
    required String jamMulai,
    required String jamSelesai,
    required int warna,
    this.pengingatMenit = const Value.absent(),
    this.semester = const Value.absent(),
    this.sks = const Value.absent(),
    this.totalPertemuan = const Value.absent(),
    this.minKehadiranPersen = const Value.absent(),
    this.hadir = const Value.absent(),
    this.izin = const Value.absent(),
    this.sakit = const Value.absent(),
    this.alpa = const Value.absent(),
  }) : nama = Value(nama),
       hari = Value(hari),
       jamMulai = Value(jamMulai),
       jamSelesai = Value(jamSelesai),
       warna = Value(warna);
  static Insertable<MatkulData> custom({
    Expression<int>? id,
    Expression<String>? nama,
    Expression<String>? dosen,
    Expression<String>? ruangan,
    Expression<int>? hari,
    Expression<String>? jamMulai,
    Expression<String>? jamSelesai,
    Expression<int>? warna,
    Expression<int>? pengingatMenit,
    Expression<int>? semester,
    Expression<int>? sks,
    Expression<int>? totalPertemuan,
    Expression<int>? minKehadiranPersen,
    Expression<int>? hadir,
    Expression<int>? izin,
    Expression<int>? sakit,
    Expression<int>? alpa,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nama != null) 'nama': nama,
      if (dosen != null) 'dosen': dosen,
      if (ruangan != null) 'ruangan': ruangan,
      if (hari != null) 'hari': hari,
      if (jamMulai != null) 'jam_mulai': jamMulai,
      if (jamSelesai != null) 'jam_selesai': jamSelesai,
      if (warna != null) 'warna': warna,
      if (pengingatMenit != null) 'pengingat_menit': pengingatMenit,
      if (semester != null) 'semester': semester,
      if (sks != null) 'sks': sks,
      if (totalPertemuan != null) 'total_pertemuan': totalPertemuan,
      if (minKehadiranPersen != null)
        'min_kehadiran_persen': minKehadiranPersen,
      if (hadir != null) 'hadir': hadir,
      if (izin != null) 'izin': izin,
      if (sakit != null) 'sakit': sakit,
      if (alpa != null) 'alpa': alpa,
    });
  }

  MatkulCompanion copyWith({
    Value<int>? id,
    Value<String>? nama,
    Value<String?>? dosen,
    Value<String?>? ruangan,
    Value<int>? hari,
    Value<String>? jamMulai,
    Value<String>? jamSelesai,
    Value<int>? warna,
    Value<int?>? pengingatMenit,
    Value<int>? semester,
    Value<int>? sks,
    Value<int>? totalPertemuan,
    Value<int>? minKehadiranPersen,
    Value<int>? hadir,
    Value<int>? izin,
    Value<int>? sakit,
    Value<int>? alpa,
  }) {
    return MatkulCompanion(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      dosen: dosen ?? this.dosen,
      ruangan: ruangan ?? this.ruangan,
      hari: hari ?? this.hari,
      jamMulai: jamMulai ?? this.jamMulai,
      jamSelesai: jamSelesai ?? this.jamSelesai,
      warna: warna ?? this.warna,
      pengingatMenit: pengingatMenit ?? this.pengingatMenit,
      semester: semester ?? this.semester,
      sks: sks ?? this.sks,
      totalPertemuan: totalPertemuan ?? this.totalPertemuan,
      minKehadiranPersen: minKehadiranPersen ?? this.minKehadiranPersen,
      hadir: hadir ?? this.hadir,
      izin: izin ?? this.izin,
      sakit: sakit ?? this.sakit,
      alpa: alpa ?? this.alpa,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (dosen.present) {
      map['dosen'] = Variable<String>(dosen.value);
    }
    if (ruangan.present) {
      map['ruangan'] = Variable<String>(ruangan.value);
    }
    if (hari.present) {
      map['hari'] = Variable<int>(hari.value);
    }
    if (jamMulai.present) {
      map['jam_mulai'] = Variable<String>(jamMulai.value);
    }
    if (jamSelesai.present) {
      map['jam_selesai'] = Variable<String>(jamSelesai.value);
    }
    if (warna.present) {
      map['warna'] = Variable<int>(warna.value);
    }
    if (pengingatMenit.present) {
      map['pengingat_menit'] = Variable<int>(pengingatMenit.value);
    }
    if (semester.present) {
      map['semester'] = Variable<int>(semester.value);
    }
    if (sks.present) {
      map['sks'] = Variable<int>(sks.value);
    }
    if (totalPertemuan.present) {
      map['total_pertemuan'] = Variable<int>(totalPertemuan.value);
    }
    if (minKehadiranPersen.present) {
      map['min_kehadiran_persen'] = Variable<int>(minKehadiranPersen.value);
    }
    if (hadir.present) {
      map['hadir'] = Variable<int>(hadir.value);
    }
    if (izin.present) {
      map['izin'] = Variable<int>(izin.value);
    }
    if (sakit.present) {
      map['sakit'] = Variable<int>(sakit.value);
    }
    if (alpa.present) {
      map['alpa'] = Variable<int>(alpa.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatkulCompanion(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('dosen: $dosen, ')
          ..write('ruangan: $ruangan, ')
          ..write('hari: $hari, ')
          ..write('jamMulai: $jamMulai, ')
          ..write('jamSelesai: $jamSelesai, ')
          ..write('warna: $warna, ')
          ..write('pengingatMenit: $pengingatMenit, ')
          ..write('semester: $semester, ')
          ..write('sks: $sks, ')
          ..write('totalPertemuan: $totalPertemuan, ')
          ..write('minKehadiranPersen: $minKehadiranPersen, ')
          ..write('hadir: $hadir, ')
          ..write('izin: $izin, ')
          ..write('sakit: $sakit, ')
          ..write('alpa: $alpa')
          ..write(')'))
        .toString();
  }
}

class $TugasTable extends Tugas with TableInfo<$TugasTable, TugasData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TugasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _judulMeta = const VerificationMeta('judul');
  @override
  late final GeneratedColumn<String> judul = GeneratedColumn<String>(
    'judul',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deskripsiMeta = const VerificationMeta(
    'deskripsi',
  );
  @override
  late final GeneratedColumn<String> deskripsi = GeneratedColumn<String>(
    'deskripsi',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _matkulIdMeta = const VerificationMeta(
    'matkulId',
  );
  @override
  late final GeneratedColumn<int> matkulId = GeneratedColumn<int>(
    'matkul_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES matkul (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _deadlineMeta = const VerificationMeta(
    'deadline',
  );
  @override
  late final GeneratedColumn<DateTime> deadline = GeneratedColumn<DateTime>(
    'deadline',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prioritasMeta = const VerificationMeta(
    'prioritas',
  );
  @override
  late final GeneratedColumn<int> prioritas = GeneratedColumn<int>(
    'prioritas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selesaiMeta = const VerificationMeta(
    'selesai',
  );
  @override
  late final GeneratedColumn<bool> selesai = GeneratedColumn<bool>(
    'selesai',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("selesai" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pengingatMenitMeta = const VerificationMeta(
    'pengingatMenit',
  );
  @override
  late final GeneratedColumn<int> pengingatMenit = GeneratedColumn<int>(
    'pengingat_menit',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    judul,
    deskripsi,
    matkulId,
    deadline,
    prioritas,
    selesai,
    pengingatMenit,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tugas';
  @override
  VerificationContext validateIntegrity(
    Insertable<TugasData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('judul')) {
      context.handle(
        _judulMeta,
        judul.isAcceptableOrUnknown(data['judul']!, _judulMeta),
      );
    } else if (isInserting) {
      context.missing(_judulMeta);
    }
    if (data.containsKey('deskripsi')) {
      context.handle(
        _deskripsiMeta,
        deskripsi.isAcceptableOrUnknown(data['deskripsi']!, _deskripsiMeta),
      );
    }
    if (data.containsKey('matkul_id')) {
      context.handle(
        _matkulIdMeta,
        matkulId.isAcceptableOrUnknown(data['matkul_id']!, _matkulIdMeta),
      );
    }
    if (data.containsKey('deadline')) {
      context.handle(
        _deadlineMeta,
        deadline.isAcceptableOrUnknown(data['deadline']!, _deadlineMeta),
      );
    } else if (isInserting) {
      context.missing(_deadlineMeta);
    }
    if (data.containsKey('prioritas')) {
      context.handle(
        _prioritasMeta,
        prioritas.isAcceptableOrUnknown(data['prioritas']!, _prioritasMeta),
      );
    } else if (isInserting) {
      context.missing(_prioritasMeta);
    }
    if (data.containsKey('selesai')) {
      context.handle(
        _selesaiMeta,
        selesai.isAcceptableOrUnknown(data['selesai']!, _selesaiMeta),
      );
    }
    if (data.containsKey('pengingat_menit')) {
      context.handle(
        _pengingatMenitMeta,
        pengingatMenit.isAcceptableOrUnknown(
          data['pengingat_menit']!,
          _pengingatMenitMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TugasData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TugasData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      judul: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}judul'],
      )!,
      deskripsi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deskripsi'],
      ),
      matkulId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}matkul_id'],
      ),
      deadline: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deadline'],
      )!,
      prioritas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prioritas'],
      )!,
      selesai: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}selesai'],
      )!,
      pengingatMenit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pengingat_menit'],
      ),
    );
  }

  @override
  $TugasTable createAlias(String alias) {
    return $TugasTable(attachedDatabase, alias);
  }
}

class TugasData extends DataClass implements Insertable<TugasData> {
  final int id;
  final String judul;
  final String? deskripsi;
  final int? matkulId;
  final DateTime deadline;
  final int prioritas;
  final bool selesai;
  final int? pengingatMenit;
  const TugasData({
    required this.id,
    required this.judul,
    this.deskripsi,
    this.matkulId,
    required this.deadline,
    required this.prioritas,
    required this.selesai,
    this.pengingatMenit,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['judul'] = Variable<String>(judul);
    if (!nullToAbsent || deskripsi != null) {
      map['deskripsi'] = Variable<String>(deskripsi);
    }
    if (!nullToAbsent || matkulId != null) {
      map['matkul_id'] = Variable<int>(matkulId);
    }
    map['deadline'] = Variable<DateTime>(deadline);
    map['prioritas'] = Variable<int>(prioritas);
    map['selesai'] = Variable<bool>(selesai);
    if (!nullToAbsent || pengingatMenit != null) {
      map['pengingat_menit'] = Variable<int>(pengingatMenit);
    }
    return map;
  }

  TugasCompanion toCompanion(bool nullToAbsent) {
    return TugasCompanion(
      id: Value(id),
      judul: Value(judul),
      deskripsi: deskripsi == null && nullToAbsent
          ? const Value.absent()
          : Value(deskripsi),
      matkulId: matkulId == null && nullToAbsent
          ? const Value.absent()
          : Value(matkulId),
      deadline: Value(deadline),
      prioritas: Value(prioritas),
      selesai: Value(selesai),
      pengingatMenit: pengingatMenit == null && nullToAbsent
          ? const Value.absent()
          : Value(pengingatMenit),
    );
  }

  factory TugasData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TugasData(
      id: serializer.fromJson<int>(json['id']),
      judul: serializer.fromJson<String>(json['judul']),
      deskripsi: serializer.fromJson<String?>(json['deskripsi']),
      matkulId: serializer.fromJson<int?>(json['matkulId']),
      deadline: serializer.fromJson<DateTime>(json['deadline']),
      prioritas: serializer.fromJson<int>(json['prioritas']),
      selesai: serializer.fromJson<bool>(json['selesai']),
      pengingatMenit: serializer.fromJson<int?>(json['pengingatMenit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'judul': serializer.toJson<String>(judul),
      'deskripsi': serializer.toJson<String?>(deskripsi),
      'matkulId': serializer.toJson<int?>(matkulId),
      'deadline': serializer.toJson<DateTime>(deadline),
      'prioritas': serializer.toJson<int>(prioritas),
      'selesai': serializer.toJson<bool>(selesai),
      'pengingatMenit': serializer.toJson<int?>(pengingatMenit),
    };
  }

  TugasData copyWith({
    int? id,
    String? judul,
    Value<String?> deskripsi = const Value.absent(),
    Value<int?> matkulId = const Value.absent(),
    DateTime? deadline,
    int? prioritas,
    bool? selesai,
    Value<int?> pengingatMenit = const Value.absent(),
  }) => TugasData(
    id: id ?? this.id,
    judul: judul ?? this.judul,
    deskripsi: deskripsi.present ? deskripsi.value : this.deskripsi,
    matkulId: matkulId.present ? matkulId.value : this.matkulId,
    deadline: deadline ?? this.deadline,
    prioritas: prioritas ?? this.prioritas,
    selesai: selesai ?? this.selesai,
    pengingatMenit: pengingatMenit.present
        ? pengingatMenit.value
        : this.pengingatMenit,
  );
  TugasData copyWithCompanion(TugasCompanion data) {
    return TugasData(
      id: data.id.present ? data.id.value : this.id,
      judul: data.judul.present ? data.judul.value : this.judul,
      deskripsi: data.deskripsi.present ? data.deskripsi.value : this.deskripsi,
      matkulId: data.matkulId.present ? data.matkulId.value : this.matkulId,
      deadline: data.deadline.present ? data.deadline.value : this.deadline,
      prioritas: data.prioritas.present ? data.prioritas.value : this.prioritas,
      selesai: data.selesai.present ? data.selesai.value : this.selesai,
      pengingatMenit: data.pengingatMenit.present
          ? data.pengingatMenit.value
          : this.pengingatMenit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TugasData(')
          ..write('id: $id, ')
          ..write('judul: $judul, ')
          ..write('deskripsi: $deskripsi, ')
          ..write('matkulId: $matkulId, ')
          ..write('deadline: $deadline, ')
          ..write('prioritas: $prioritas, ')
          ..write('selesai: $selesai, ')
          ..write('pengingatMenit: $pengingatMenit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    judul,
    deskripsi,
    matkulId,
    deadline,
    prioritas,
    selesai,
    pengingatMenit,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TugasData &&
          other.id == this.id &&
          other.judul == this.judul &&
          other.deskripsi == this.deskripsi &&
          other.matkulId == this.matkulId &&
          other.deadline == this.deadline &&
          other.prioritas == this.prioritas &&
          other.selesai == this.selesai &&
          other.pengingatMenit == this.pengingatMenit);
}

class TugasCompanion extends UpdateCompanion<TugasData> {
  final Value<int> id;
  final Value<String> judul;
  final Value<String?> deskripsi;
  final Value<int?> matkulId;
  final Value<DateTime> deadline;
  final Value<int> prioritas;
  final Value<bool> selesai;
  final Value<int?> pengingatMenit;
  const TugasCompanion({
    this.id = const Value.absent(),
    this.judul = const Value.absent(),
    this.deskripsi = const Value.absent(),
    this.matkulId = const Value.absent(),
    this.deadline = const Value.absent(),
    this.prioritas = const Value.absent(),
    this.selesai = const Value.absent(),
    this.pengingatMenit = const Value.absent(),
  });
  TugasCompanion.insert({
    this.id = const Value.absent(),
    required String judul,
    this.deskripsi = const Value.absent(),
    this.matkulId = const Value.absent(),
    required DateTime deadline,
    required int prioritas,
    this.selesai = const Value.absent(),
    this.pengingatMenit = const Value.absent(),
  }) : judul = Value(judul),
       deadline = Value(deadline),
       prioritas = Value(prioritas);
  static Insertable<TugasData> custom({
    Expression<int>? id,
    Expression<String>? judul,
    Expression<String>? deskripsi,
    Expression<int>? matkulId,
    Expression<DateTime>? deadline,
    Expression<int>? prioritas,
    Expression<bool>? selesai,
    Expression<int>? pengingatMenit,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (judul != null) 'judul': judul,
      if (deskripsi != null) 'deskripsi': deskripsi,
      if (matkulId != null) 'matkul_id': matkulId,
      if (deadline != null) 'deadline': deadline,
      if (prioritas != null) 'prioritas': prioritas,
      if (selesai != null) 'selesai': selesai,
      if (pengingatMenit != null) 'pengingat_menit': pengingatMenit,
    });
  }

  TugasCompanion copyWith({
    Value<int>? id,
    Value<String>? judul,
    Value<String?>? deskripsi,
    Value<int?>? matkulId,
    Value<DateTime>? deadline,
    Value<int>? prioritas,
    Value<bool>? selesai,
    Value<int?>? pengingatMenit,
  }) {
    return TugasCompanion(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      deskripsi: deskripsi ?? this.deskripsi,
      matkulId: matkulId ?? this.matkulId,
      deadline: deadline ?? this.deadline,
      prioritas: prioritas ?? this.prioritas,
      selesai: selesai ?? this.selesai,
      pengingatMenit: pengingatMenit ?? this.pengingatMenit,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (judul.present) {
      map['judul'] = Variable<String>(judul.value);
    }
    if (deskripsi.present) {
      map['deskripsi'] = Variable<String>(deskripsi.value);
    }
    if (matkulId.present) {
      map['matkul_id'] = Variable<int>(matkulId.value);
    }
    if (deadline.present) {
      map['deadline'] = Variable<DateTime>(deadline.value);
    }
    if (prioritas.present) {
      map['prioritas'] = Variable<int>(prioritas.value);
    }
    if (selesai.present) {
      map['selesai'] = Variable<bool>(selesai.value);
    }
    if (pengingatMenit.present) {
      map['pengingat_menit'] = Variable<int>(pengingatMenit.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TugasCompanion(')
          ..write('id: $id, ')
          ..write('judul: $judul, ')
          ..write('deskripsi: $deskripsi, ')
          ..write('matkulId: $matkulId, ')
          ..write('deadline: $deadline, ')
          ..write('prioritas: $prioritas, ')
          ..write('selesai: $selesai, ')
          ..write('pengingatMenit: $pengingatMenit')
          ..write(')'))
        .toString();
  }
}

class $TransaksiTable extends Transaksi
    with TableInfo<$TransaksiTable, TransaksiData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransaksiTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _jenisMeta = const VerificationMeta('jenis');
  @override
  late final GeneratedColumn<String> jenis = GeneratedColumn<String>(
    'jenis',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<int> jumlah = GeneratedColumn<int>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kategoriMeta = const VerificationMeta(
    'kategori',
  );
  @override
  late final GeneratedColumn<String> kategori = GeneratedColumn<String>(
    'kategori',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<DateTime> tanggal = GeneratedColumn<DateTime>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    jenis,
    jumlah,
    kategori,
    catatan,
    tanggal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaksi';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransaksiData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('jenis')) {
      context.handle(
        _jenisMeta,
        jenis.isAcceptableOrUnknown(data['jenis']!, _jenisMeta),
      );
    } else if (isInserting) {
      context.missing(_jenisMeta);
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    if (data.containsKey('kategori')) {
      context.handle(
        _kategoriMeta,
        kategori.isAcceptableOrUnknown(data['kategori']!, _kategoriMeta),
      );
    } else if (isInserting) {
      context.missing(_kategoriMeta);
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    } else if (isInserting) {
      context.missing(_tanggalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransaksiData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransaksiData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      jenis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jenis'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah'],
      )!,
      kategori: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kategori'],
      )!,
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      ),
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tanggal'],
      )!,
    );
  }

  @override
  $TransaksiTable createAlias(String alias) {
    return $TransaksiTable(attachedDatabase, alias);
  }
}

class TransaksiData extends DataClass implements Insertable<TransaksiData> {
  final int id;
  final String jenis;
  final int jumlah;
  final String kategori;
  final String? catatan;
  final DateTime tanggal;
  const TransaksiData({
    required this.id,
    required this.jenis,
    required this.jumlah,
    required this.kategori,
    this.catatan,
    required this.tanggal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['jenis'] = Variable<String>(jenis);
    map['jumlah'] = Variable<int>(jumlah);
    map['kategori'] = Variable<String>(kategori);
    if (!nullToAbsent || catatan != null) {
      map['catatan'] = Variable<String>(catatan);
    }
    map['tanggal'] = Variable<DateTime>(tanggal);
    return map;
  }

  TransaksiCompanion toCompanion(bool nullToAbsent) {
    return TransaksiCompanion(
      id: Value(id),
      jenis: Value(jenis),
      jumlah: Value(jumlah),
      kategori: Value(kategori),
      catatan: catatan == null && nullToAbsent
          ? const Value.absent()
          : Value(catatan),
      tanggal: Value(tanggal),
    );
  }

  factory TransaksiData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransaksiData(
      id: serializer.fromJson<int>(json['id']),
      jenis: serializer.fromJson<String>(json['jenis']),
      jumlah: serializer.fromJson<int>(json['jumlah']),
      kategori: serializer.fromJson<String>(json['kategori']),
      catatan: serializer.fromJson<String?>(json['catatan']),
      tanggal: serializer.fromJson<DateTime>(json['tanggal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'jenis': serializer.toJson<String>(jenis),
      'jumlah': serializer.toJson<int>(jumlah),
      'kategori': serializer.toJson<String>(kategori),
      'catatan': serializer.toJson<String?>(catatan),
      'tanggal': serializer.toJson<DateTime>(tanggal),
    };
  }

  TransaksiData copyWith({
    int? id,
    String? jenis,
    int? jumlah,
    String? kategori,
    Value<String?> catatan = const Value.absent(),
    DateTime? tanggal,
  }) => TransaksiData(
    id: id ?? this.id,
    jenis: jenis ?? this.jenis,
    jumlah: jumlah ?? this.jumlah,
    kategori: kategori ?? this.kategori,
    catatan: catatan.present ? catatan.value : this.catatan,
    tanggal: tanggal ?? this.tanggal,
  );
  TransaksiData copyWithCompanion(TransaksiCompanion data) {
    return TransaksiData(
      id: data.id.present ? data.id.value : this.id,
      jenis: data.jenis.present ? data.jenis.value : this.jenis,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      kategori: data.kategori.present ? data.kategori.value : this.kategori,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransaksiData(')
          ..write('id: $id, ')
          ..write('jenis: $jenis, ')
          ..write('jumlah: $jumlah, ')
          ..write('kategori: $kategori, ')
          ..write('catatan: $catatan, ')
          ..write('tanggal: $tanggal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, jenis, jumlah, kategori, catatan, tanggal);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransaksiData &&
          other.id == this.id &&
          other.jenis == this.jenis &&
          other.jumlah == this.jumlah &&
          other.kategori == this.kategori &&
          other.catatan == this.catatan &&
          other.tanggal == this.tanggal);
}

class TransaksiCompanion extends UpdateCompanion<TransaksiData> {
  final Value<int> id;
  final Value<String> jenis;
  final Value<int> jumlah;
  final Value<String> kategori;
  final Value<String?> catatan;
  final Value<DateTime> tanggal;
  const TransaksiCompanion({
    this.id = const Value.absent(),
    this.jenis = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.kategori = const Value.absent(),
    this.catatan = const Value.absent(),
    this.tanggal = const Value.absent(),
  });
  TransaksiCompanion.insert({
    this.id = const Value.absent(),
    required String jenis,
    required int jumlah,
    required String kategori,
    this.catatan = const Value.absent(),
    required DateTime tanggal,
  }) : jenis = Value(jenis),
       jumlah = Value(jumlah),
       kategori = Value(kategori),
       tanggal = Value(tanggal);
  static Insertable<TransaksiData> custom({
    Expression<int>? id,
    Expression<String>? jenis,
    Expression<int>? jumlah,
    Expression<String>? kategori,
    Expression<String>? catatan,
    Expression<DateTime>? tanggal,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (jenis != null) 'jenis': jenis,
      if (jumlah != null) 'jumlah': jumlah,
      if (kategori != null) 'kategori': kategori,
      if (catatan != null) 'catatan': catatan,
      if (tanggal != null) 'tanggal': tanggal,
    });
  }

  TransaksiCompanion copyWith({
    Value<int>? id,
    Value<String>? jenis,
    Value<int>? jumlah,
    Value<String>? kategori,
    Value<String?>? catatan,
    Value<DateTime>? tanggal,
  }) {
    return TransaksiCompanion(
      id: id ?? this.id,
      jenis: jenis ?? this.jenis,
      jumlah: jumlah ?? this.jumlah,
      kategori: kategori ?? this.kategori,
      catatan: catatan ?? this.catatan,
      tanggal: tanggal ?? this.tanggal,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (jenis.present) {
      map['jenis'] = Variable<String>(jenis.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<int>(jumlah.value);
    }
    if (kategori.present) {
      map['kategori'] = Variable<String>(kategori.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    if (tanggal.present) {
      map['tanggal'] = Variable<DateTime>(tanggal.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransaksiCompanion(')
          ..write('id: $id, ')
          ..write('jenis: $jenis, ')
          ..write('jumlah: $jumlah, ')
          ..write('kategori: $kategori, ')
          ..write('catatan: $catatan, ')
          ..write('tanggal: $tanggal')
          ..write(')'))
        .toString();
  }
}

class $BudgetTable extends Budget with TableInfo<$BudgetTable, BudgetData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _bulanMeta = const VerificationMeta('bulan');
  @override
  late final GeneratedColumn<String> bulan = GeneratedColumn<String>(
    'bulan',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 7,
      maxTextLength: 7,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<int> jumlah = GeneratedColumn<int>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, bulan, jumlah];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budget';
  @override
  VerificationContext validateIntegrity(
    Insertable<BudgetData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bulan')) {
      context.handle(
        _bulanMeta,
        bulan.isAcceptableOrUnknown(data['bulan']!, _bulanMeta),
      );
    } else if (isInserting) {
      context.missing(_bulanMeta);
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BudgetData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bulan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bulan'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah'],
      )!,
    );
  }

  @override
  $BudgetTable createAlias(String alias) {
    return $BudgetTable(attachedDatabase, alias);
  }
}

class BudgetData extends DataClass implements Insertable<BudgetData> {
  final int id;
  final String bulan;
  final int jumlah;
  const BudgetData({
    required this.id,
    required this.bulan,
    required this.jumlah,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bulan'] = Variable<String>(bulan);
    map['jumlah'] = Variable<int>(jumlah);
    return map;
  }

  BudgetCompanion toCompanion(bool nullToAbsent) {
    return BudgetCompanion(
      id: Value(id),
      bulan: Value(bulan),
      jumlah: Value(jumlah),
    );
  }

  factory BudgetData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetData(
      id: serializer.fromJson<int>(json['id']),
      bulan: serializer.fromJson<String>(json['bulan']),
      jumlah: serializer.fromJson<int>(json['jumlah']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bulan': serializer.toJson<String>(bulan),
      'jumlah': serializer.toJson<int>(jumlah),
    };
  }

  BudgetData copyWith({int? id, String? bulan, int? jumlah}) => BudgetData(
    id: id ?? this.id,
    bulan: bulan ?? this.bulan,
    jumlah: jumlah ?? this.jumlah,
  );
  BudgetData copyWithCompanion(BudgetCompanion data) {
    return BudgetData(
      id: data.id.present ? data.id.value : this.id,
      bulan: data.bulan.present ? data.bulan.value : this.bulan,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BudgetData(')
          ..write('id: $id, ')
          ..write('bulan: $bulan, ')
          ..write('jumlah: $jumlah')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, bulan, jumlah);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetData &&
          other.id == this.id &&
          other.bulan == this.bulan &&
          other.jumlah == this.jumlah);
}

class BudgetCompanion extends UpdateCompanion<BudgetData> {
  final Value<int> id;
  final Value<String> bulan;
  final Value<int> jumlah;
  const BudgetCompanion({
    this.id = const Value.absent(),
    this.bulan = const Value.absent(),
    this.jumlah = const Value.absent(),
  });
  BudgetCompanion.insert({
    this.id = const Value.absent(),
    required String bulan,
    required int jumlah,
  }) : bulan = Value(bulan),
       jumlah = Value(jumlah);
  static Insertable<BudgetData> custom({
    Expression<int>? id,
    Expression<String>? bulan,
    Expression<int>? jumlah,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bulan != null) 'bulan': bulan,
      if (jumlah != null) 'jumlah': jumlah,
    });
  }

  BudgetCompanion copyWith({
    Value<int>? id,
    Value<String>? bulan,
    Value<int>? jumlah,
  }) {
    return BudgetCompanion(
      id: id ?? this.id,
      bulan: bulan ?? this.bulan,
      jumlah: jumlah ?? this.jumlah,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bulan.present) {
      map['bulan'] = Variable<String>(bulan.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<int>(jumlah.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetCompanion(')
          ..write('id: $id, ')
          ..write('bulan: $bulan, ')
          ..write('jumlah: $jumlah')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSettingData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingData extends DataClass implements Insertable<AppSettingData> {
  final String key;
  final String value;
  const AppSettingData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSettingData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSettingData copyWith({String? key, String? value}) =>
      AppSettingData(key: key ?? this.key, value: value ?? this.value);
  AppSettingData copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingData &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSettingData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MatkulTable matkul = $MatkulTable(this);
  late final $TugasTable tugas = $TugasTable(this);
  late final $TransaksiTable transaksi = $TransaksiTable(this);
  late final $BudgetTable budget = $BudgetTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    matkul,
    tugas,
    transaksi,
    budget,
    appSettings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'matkul',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('tugas', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$MatkulTableCreateCompanionBuilder = MatkulCompanion Function({
  Value<int> id,
  required String nama,
  Value<String?> dosen,
  Value<String?> ruangan,
  required int hari,
  required String jamMulai,
  required String jamSelesai,
  required int warna,
  Value<int?> pengingatMenit,
  Value<int> semester,
  Value<int> sks,
  Value<int> totalPertemuan,
  Value<int> minKehadiranPersen,
  Value<int> hadir,
  Value<int> izin,
  Value<int> sakit,
  Value<int> alpa,
});
typedef $$MatkulTableUpdateCompanionBuilder = MatkulCompanion Function({
  Value<int> id,
  Value<String> nama,
  Value<String?> dosen,
  Value<String?> ruangan,
  Value<int> hari,
  Value<String> jamMulai,
  Value<String> jamSelesai,
  Value<int> warna,
  Value<int?> pengingatMenit,
  Value<int> semester,
  Value<int> sks,
  Value<int> totalPertemuan,
  Value<int> minKehadiranPersen,
  Value<int> hadir,
  Value<int> izin,
  Value<int> sakit,
  Value<int> alpa,
});

final class $$MatkulTableReferences
    extends BaseReferences<_$AppDatabase, $MatkulTable, MatkulData> {
  $$MatkulTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TugasTable, List<TugasData>> _tugasRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.tugas,
    aliasName: 'matkul__id__tugas__matkul_id',
  );

  $$TugasTableProcessedTableManager get tugasRefs {
    final manager = $$TugasTableTableManager(
      $_db,
      $_db.tugas,
    ).filter((f) => f.matkulId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_tugasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MatkulTableFilterComposer
    extends Composer<_$AppDatabase, $MatkulTable> {
  $$MatkulTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dosen => $composableBuilder(
    column: $table.dosen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruangan => $composableBuilder(
    column: $table.ruangan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hari => $composableBuilder(
    column: $table.hari,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jamMulai => $composableBuilder(
    column: $table.jamMulai,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jamSelesai => $composableBuilder(
    column: $table.jamSelesai,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get warna => $composableBuilder(
    column: $table.warna,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pengingatMenit => $composableBuilder(
    column: $table.pengingatMenit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get semester => $composableBuilder(
    column: $table.semester,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sks => $composableBuilder(
    column: $table.sks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPertemuan => $composableBuilder(
    column: $table.totalPertemuan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minKehadiranPersen => $composableBuilder(
    column: $table.minKehadiranPersen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hadir => $composableBuilder(
    column: $table.hadir,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get izin => $composableBuilder(
    column: $table.izin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sakit => $composableBuilder(
    column: $table.sakit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get alpa => $composableBuilder(
    column: $table.alpa,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> tugasRefs(
    Expression<bool> Function($$TugasTableFilterComposer f) f,
  ) {
    final $$TugasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tugas,
      getReferencedColumn: (t) => t.matkulId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TugasTableFilterComposer(
            $db: $db,
            $table: $db.tugas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MatkulTableOrderingComposer
    extends Composer<_$AppDatabase, $MatkulTable> {
  $$MatkulTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dosen => $composableBuilder(
    column: $table.dosen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruangan => $composableBuilder(
    column: $table.ruangan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hari => $composableBuilder(
    column: $table.hari,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jamMulai => $composableBuilder(
    column: $table.jamMulai,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jamSelesai => $composableBuilder(
    column: $table.jamSelesai,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get warna => $composableBuilder(
    column: $table.warna,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pengingatMenit => $composableBuilder(
    column: $table.pengingatMenit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get semester => $composableBuilder(
    column: $table.semester,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sks => $composableBuilder(
    column: $table.sks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPertemuan => $composableBuilder(
    column: $table.totalPertemuan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minKehadiranPersen => $composableBuilder(
    column: $table.minKehadiranPersen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hadir => $composableBuilder(
    column: $table.hadir,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get izin => $composableBuilder(
    column: $table.izin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sakit => $composableBuilder(
    column: $table.sakit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get alpa => $composableBuilder(
    column: $table.alpa,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MatkulTableAnnotationComposer
    extends Composer<_$AppDatabase, $MatkulTable> {
  $$MatkulTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<String> get dosen =>
      $composableBuilder(column: $table.dosen, builder: (column) => column);

  GeneratedColumn<String> get ruangan =>
      $composableBuilder(column: $table.ruangan, builder: (column) => column);

  GeneratedColumn<int> get hari =>
      $composableBuilder(column: $table.hari, builder: (column) => column);

  GeneratedColumn<String> get jamMulai =>
      $composableBuilder(column: $table.jamMulai, builder: (column) => column);

  GeneratedColumn<String> get jamSelesai => $composableBuilder(
    column: $table.jamSelesai,
    builder: (column) => column,
  );

  GeneratedColumn<int> get warna =>
      $composableBuilder(column: $table.warna, builder: (column) => column);

  GeneratedColumn<int> get pengingatMenit => $composableBuilder(
    column: $table.pengingatMenit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get semester =>
      $composableBuilder(column: $table.semester, builder: (column) => column);

  GeneratedColumn<int> get sks =>
      $composableBuilder(column: $table.sks, builder: (column) => column);

  GeneratedColumn<int> get totalPertemuan => $composableBuilder(
    column: $table.totalPertemuan,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minKehadiranPersen => $composableBuilder(
    column: $table.minKehadiranPersen,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hadir =>
      $composableBuilder(column: $table.hadir, builder: (column) => column);

  GeneratedColumn<int> get izin =>
      $composableBuilder(column: $table.izin, builder: (column) => column);

  GeneratedColumn<int> get sakit =>
      $composableBuilder(column: $table.sakit, builder: (column) => column);

  GeneratedColumn<int> get alpa =>
      $composableBuilder(column: $table.alpa, builder: (column) => column);

  Expression<T> tugasRefs<T extends Object>(
    Expression<T> Function($$TugasTableAnnotationComposer a) f,
  ) {
    final $$TugasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tugas,
      getReferencedColumn: (t) => t.matkulId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TugasTableAnnotationComposer(
            $db: $db,
            $table: $db.tugas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MatkulTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MatkulTable,
          MatkulData,
          $$MatkulTableFilterComposer,
          $$MatkulTableOrderingComposer,
          $$MatkulTableAnnotationComposer,
          $$MatkulTableCreateCompanionBuilder,
          $$MatkulTableUpdateCompanionBuilder,
          (MatkulData, $$MatkulTableReferences),
          MatkulData,
          PrefetchHooks Function({bool tugasRefs})
        > {
  $$MatkulTableTableManager(_$AppDatabase db, $MatkulTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatkulTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatkulTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatkulTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<String?> dosen = const Value.absent(),
                Value<String?> ruangan = const Value.absent(),
                Value<int> hari = const Value.absent(),
                Value<String> jamMulai = const Value.absent(),
                Value<String> jamSelesai = const Value.absent(),
                Value<int> warna = const Value.absent(),
                Value<int?> pengingatMenit = const Value.absent(),
                Value<int> semester = const Value.absent(),
                Value<int> sks = const Value.absent(),
                Value<int> totalPertemuan = const Value.absent(),
                Value<int> minKehadiranPersen = const Value.absent(),
                Value<int> hadir = const Value.absent(),
                Value<int> izin = const Value.absent(),
                Value<int> sakit = const Value.absent(),
                Value<int> alpa = const Value.absent(),
              }) => MatkulCompanion(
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
                hadir: hadir,
                izin: izin,
                sakit: sakit,
                alpa: alpa,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nama,
                Value<String?> dosen = const Value.absent(),
                Value<String?> ruangan = const Value.absent(),
                required int hari,
                required String jamMulai,
                required String jamSelesai,
                required int warna,
                Value<int?> pengingatMenit = const Value.absent(),
                Value<int> semester = const Value.absent(),
                Value<int> sks = const Value.absent(),
                Value<int> totalPertemuan = const Value.absent(),
                Value<int> minKehadiranPersen = const Value.absent(),
                Value<int> hadir = const Value.absent(),
                Value<int> izin = const Value.absent(),
                Value<int> sakit = const Value.absent(),
                Value<int> alpa = const Value.absent(),
              }) => MatkulCompanion.insert(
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
                hadir: hadir,
                izin: izin,
                sakit: sakit,
                alpa: alpa,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MatkulTable, MatkulData>(table),
                  $$MatkulTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tugasRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (tugasRefs) db.tugas],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (tugasRefs)
                    await $_getPrefetchedDataByColumns<
                      MatkulData,
                      $MatkulTable,
                      TugasData,
                      $TugasTable
                    >(
                      currentTable: table,
                      referencedTable: $$MatkulTableReferences._tugasRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$MatkulTableReferences(db, table, p0).tugasRefs,
                      currentColumn: 'id',
                      referencedColumn: 'matkul_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MatkulTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MatkulTable,
      MatkulData,
      $$MatkulTableFilterComposer,
      $$MatkulTableOrderingComposer,
      $$MatkulTableAnnotationComposer,
      $$MatkulTableCreateCompanionBuilder,
      $$MatkulTableUpdateCompanionBuilder,
      (MatkulData, $$MatkulTableReferences),
      MatkulData,
      PrefetchHooks Function({bool tugasRefs})
    >;
typedef $$TugasTableCreateCompanionBuilder = TugasCompanion Function({
  Value<int> id,
  required String judul,
  Value<String?> deskripsi,
  Value<int?> matkulId,
  required DateTime deadline,
  required int prioritas,
  Value<bool> selesai,
  Value<int?> pengingatMenit,
});
typedef $$TugasTableUpdateCompanionBuilder = TugasCompanion Function({
  Value<int> id,
  Value<String> judul,
  Value<String?> deskripsi,
  Value<int?> matkulId,
  Value<DateTime> deadline,
  Value<int> prioritas,
  Value<bool> selesai,
  Value<int?> pengingatMenit,
});

final class $$TugasTableReferences
    extends BaseReferences<_$AppDatabase, $TugasTable, TugasData> {
  $$TugasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MatkulTable _matkulIdTable(_$AppDatabase db) =>
      db.matkul.createAlias('tugas__matkul_id__matkul__id');

  $$MatkulTableProcessedTableManager? get matkulId {
    final $_column = $_itemColumn<int>('matkul_id');
    if ($_column == null) return null;
    final manager = $$MatkulTableTableManager(
      $_db,
      $_db.matkul,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_matkulIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TugasTableFilterComposer extends Composer<_$AppDatabase, $TugasTable> {
  $$TugasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get judul => $composableBuilder(
    column: $table.judul,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deskripsi => $composableBuilder(
    column: $table.deskripsi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deadline => $composableBuilder(
    column: $table.deadline,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prioritas => $composableBuilder(
    column: $table.prioritas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get selesai => $composableBuilder(
    column: $table.selesai,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pengingatMenit => $composableBuilder(
    column: $table.pengingatMenit,
    builder: (column) => ColumnFilters(column),
  );

  $$MatkulTableFilterComposer get matkulId {
    final $$MatkulTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matkulId,
      referencedTable: $db.matkul,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatkulTableFilterComposer(
            $db: $db,
            $table: $db.matkul,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TugasTableOrderingComposer
    extends Composer<_$AppDatabase, $TugasTable> {
  $$TugasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get judul => $composableBuilder(
    column: $table.judul,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deskripsi => $composableBuilder(
    column: $table.deskripsi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deadline => $composableBuilder(
    column: $table.deadline,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prioritas => $composableBuilder(
    column: $table.prioritas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get selesai => $composableBuilder(
    column: $table.selesai,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pengingatMenit => $composableBuilder(
    column: $table.pengingatMenit,
    builder: (column) => ColumnOrderings(column),
  );

  $$MatkulTableOrderingComposer get matkulId {
    final $$MatkulTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matkulId,
      referencedTable: $db.matkul,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatkulTableOrderingComposer(
            $db: $db,
            $table: $db.matkul,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TugasTableAnnotationComposer
    extends Composer<_$AppDatabase, $TugasTable> {
  $$TugasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get judul =>
      $composableBuilder(column: $table.judul, builder: (column) => column);

  GeneratedColumn<String> get deskripsi =>
      $composableBuilder(column: $table.deskripsi, builder: (column) => column);

  GeneratedColumn<DateTime> get deadline =>
      $composableBuilder(column: $table.deadline, builder: (column) => column);

  GeneratedColumn<int> get prioritas =>
      $composableBuilder(column: $table.prioritas, builder: (column) => column);

  GeneratedColumn<bool> get selesai =>
      $composableBuilder(column: $table.selesai, builder: (column) => column);

  GeneratedColumn<int> get pengingatMenit => $composableBuilder(
    column: $table.pengingatMenit,
    builder: (column) => column,
  );

  $$MatkulTableAnnotationComposer get matkulId {
    final $$MatkulTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matkulId,
      referencedTable: $db.matkul,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatkulTableAnnotationComposer(
            $db: $db,
            $table: $db.matkul,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TugasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TugasTable,
          TugasData,
          $$TugasTableFilterComposer,
          $$TugasTableOrderingComposer,
          $$TugasTableAnnotationComposer,
          $$TugasTableCreateCompanionBuilder,
          $$TugasTableUpdateCompanionBuilder,
          (TugasData, $$TugasTableReferences),
          TugasData,
          PrefetchHooks Function({bool matkulId})
        > {
  $$TugasTableTableManager(_$AppDatabase db, $TugasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TugasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TugasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TugasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> judul = const Value.absent(),
                Value<String?> deskripsi = const Value.absent(),
                Value<int?> matkulId = const Value.absent(),
                Value<DateTime> deadline = const Value.absent(),
                Value<int> prioritas = const Value.absent(),
                Value<bool> selesai = const Value.absent(),
                Value<int?> pengingatMenit = const Value.absent(),
              }) => TugasCompanion(
                id: id,
                judul: judul,
                deskripsi: deskripsi,
                matkulId: matkulId,
                deadline: deadline,
                prioritas: prioritas,
                selesai: selesai,
                pengingatMenit: pengingatMenit,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String judul,
                Value<String?> deskripsi = const Value.absent(),
                Value<int?> matkulId = const Value.absent(),
                required DateTime deadline,
                required int prioritas,
                Value<bool> selesai = const Value.absent(),
                Value<int?> pengingatMenit = const Value.absent(),
              }) => TugasCompanion.insert(
                id: id,
                judul: judul,
                deskripsi: deskripsi,
                matkulId: matkulId,
                deadline: deadline,
                prioritas: prioritas,
                selesai: selesai,
                pengingatMenit: pengingatMenit,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TugasTable, TugasData>(table),
                  $$TugasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({matkulId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (matkulId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.matkulId,
                        referencedTable: $$TugasTableReferences._matkulIdTable(
                          db,
                        ),
                        referencedColumn: $$TugasTableReferences
                            ._matkulIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TugasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TugasTable,
      TugasData,
      $$TugasTableFilterComposer,
      $$TugasTableOrderingComposer,
      $$TugasTableAnnotationComposer,
      $$TugasTableCreateCompanionBuilder,
      $$TugasTableUpdateCompanionBuilder,
      (TugasData, $$TugasTableReferences),
      TugasData,
      PrefetchHooks Function({bool matkulId})
    >;
typedef $$TransaksiTableCreateCompanionBuilder = TransaksiCompanion Function({
  Value<int> id,
  required String jenis,
  required int jumlah,
  required String kategori,
  Value<String?> catatan,
  required DateTime tanggal,
});
typedef $$TransaksiTableUpdateCompanionBuilder = TransaksiCompanion Function({
  Value<int> id,
  Value<String> jenis,
  Value<int> jumlah,
  Value<String> kategori,
  Value<String?> catatan,
  Value<DateTime> tanggal,
});

class $$TransaksiTableFilterComposer
    extends Composer<_$AppDatabase, $TransaksiTable> {
  $$TransaksiTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jenis => $composableBuilder(
    column: $table.jenis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kategori => $composableBuilder(
    column: $table.kategori,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransaksiTableOrderingComposer
    extends Composer<_$AppDatabase, $TransaksiTable> {
  $$TransaksiTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jenis => $composableBuilder(
    column: $table.jenis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kategori => $composableBuilder(
    column: $table.kategori,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransaksiTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransaksiTable> {
  $$TransaksiTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get jenis =>
      $composableBuilder(column: $table.jenis, builder: (column) => column);

  GeneratedColumn<int> get jumlah =>
      $composableBuilder(column: $table.jumlah, builder: (column) => column);

  GeneratedColumn<String> get kategori =>
      $composableBuilder(column: $table.kategori, builder: (column) => column);

  GeneratedColumn<String> get catatan =>
      $composableBuilder(column: $table.catatan, builder: (column) => column);

  GeneratedColumn<DateTime> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);
}

class $$TransaksiTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransaksiTable,
          TransaksiData,
          $$TransaksiTableFilterComposer,
          $$TransaksiTableOrderingComposer,
          $$TransaksiTableAnnotationComposer,
          $$TransaksiTableCreateCompanionBuilder,
          $$TransaksiTableUpdateCompanionBuilder,
          (
            TransaksiData,
            BaseReferences<_$AppDatabase, $TransaksiTable, TransaksiData>,
          ),
          TransaksiData,
          PrefetchHooks Function()
        > {
  $$TransaksiTableTableManager(_$AppDatabase db, $TransaksiTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransaksiTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransaksiTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransaksiTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> jenis = const Value.absent(),
                Value<int> jumlah = const Value.absent(),
                Value<String> kategori = const Value.absent(),
                Value<String?> catatan = const Value.absent(),
                Value<DateTime> tanggal = const Value.absent(),
              }) => TransaksiCompanion(
                id: id,
                jenis: jenis,
                jumlah: jumlah,
                kategori: kategori,
                catatan: catatan,
                tanggal: tanggal,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String jenis,
                required int jumlah,
                required String kategori,
                Value<String?> catatan = const Value.absent(),
                required DateTime tanggal,
              }) => TransaksiCompanion.insert(
                id: id,
                jenis: jenis,
                jumlah: jumlah,
                kategori: kategori,
                catatan: catatan,
                tanggal: tanggal,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransaksiTable, TransaksiData>(table),
                  BaseReferences<_$AppDatabase, $TransaksiTable, TransaksiData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransaksiTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransaksiTable,
      TransaksiData,
      $$TransaksiTableFilterComposer,
      $$TransaksiTableOrderingComposer,
      $$TransaksiTableAnnotationComposer,
      $$TransaksiTableCreateCompanionBuilder,
      $$TransaksiTableUpdateCompanionBuilder,
      (
        TransaksiData,
        BaseReferences<_$AppDatabase, $TransaksiTable, TransaksiData>,
      ),
      TransaksiData,
      PrefetchHooks Function()
    >;
typedef $$BudgetTableCreateCompanionBuilder = BudgetCompanion Function({
  Value<int> id,
  required String bulan,
  required int jumlah,
});
typedef $$BudgetTableUpdateCompanionBuilder = BudgetCompanion Function({
  Value<int> id,
  Value<String> bulan,
  Value<int> jumlah,
});

class $$BudgetTableFilterComposer
    extends Composer<_$AppDatabase, $BudgetTable> {
  $$BudgetTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bulan => $composableBuilder(
    column: $table.bulan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BudgetTableOrderingComposer
    extends Composer<_$AppDatabase, $BudgetTable> {
  $$BudgetTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bulan => $composableBuilder(
    column: $table.bulan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BudgetTableAnnotationComposer
    extends Composer<_$AppDatabase, $BudgetTable> {
  $$BudgetTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get bulan =>
      $composableBuilder(column: $table.bulan, builder: (column) => column);

  GeneratedColumn<int> get jumlah =>
      $composableBuilder(column: $table.jumlah, builder: (column) => column);
}

class $$BudgetTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BudgetTable,
          BudgetData,
          $$BudgetTableFilterComposer,
          $$BudgetTableOrderingComposer,
          $$BudgetTableAnnotationComposer,
          $$BudgetTableCreateCompanionBuilder,
          $$BudgetTableUpdateCompanionBuilder,
          (BudgetData, BaseReferences<_$AppDatabase, $BudgetTable, BudgetData>),
          BudgetData,
          PrefetchHooks Function()
        > {
  $$BudgetTableTableManager(_$AppDatabase db, $BudgetTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> bulan = const Value.absent(),
            Value<int> jumlah = const Value.absent(),
          }) => BudgetCompanion(id: id, bulan: bulan, jumlah: jumlah),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String bulan,
            required int jumlah,
          }) => BudgetCompanion.insert(id: id, bulan: bulan, jumlah: jumlah),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BudgetTable, BudgetData>(table),
                  BaseReferences<_$AppDatabase, $BudgetTable, BudgetData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BudgetTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BudgetTable,
      BudgetData,
      $$BudgetTableFilterComposer,
      $$BudgetTableOrderingComposer,
      $$BudgetTableAnnotationComposer,
      $$BudgetTableCreateCompanionBuilder,
      $$BudgetTableUpdateCompanionBuilder,
      (BudgetData, BaseReferences<_$AppDatabase, $BudgetTable, BudgetData>),
      BudgetData,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSettingData,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingData,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingData>,
          ),
          AppSettingData,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSettingData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTable,
                    AppSettingData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSettingData,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingData,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingData>,
      ),
      AppSettingData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MatkulTableTableManager get matkul =>
      $$MatkulTableTableManager(_db, _db.matkul);
  $$TugasTableTableManager get tugas =>
      $$TugasTableTableManager(_db, _db.tugas);
  $$TransaksiTableTableManager get transaksi =>
      $$TransaksiTableTableManager(_db, _db.transaksi);
  $$BudgetTableTableManager get budget =>
      $$BudgetTableTableManager(_db, _db.budget);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
