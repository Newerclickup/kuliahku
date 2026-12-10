/// Exception terstruktur untuk kegagalan validasi input jadwal kuliah.
class JadwalValidationException implements Exception {
  const JadwalValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Exception terstruktur ketika jadwal baru/ubah bentrok dengan mata kuliah lain.
class JadwalBentrokException extends JadwalValidationException {
  JadwalBentrokException({
    required this.namaMatkulBentrok,
    required this.jamMulaiBentrok,
    required this.jamSelesaiBentrok,
  }) : super(
          'Jadwal bentrok dengan $namaMatkulBentrok '
          '($jamMulaiBentrok – $jamSelesaiBentrok).',
        );

  final String namaMatkulBentrok;
  final String jamMulaiBentrok;
  final String jamSelesaiBentrok;
}
