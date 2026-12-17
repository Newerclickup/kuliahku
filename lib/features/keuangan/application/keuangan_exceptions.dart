/// Exception terstruktur untuk kegagalan validasi input keuangan.
class KeuanganValidationException implements Exception {
  const KeuanganValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}
