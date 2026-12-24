/// Exception validasi input untuk modul Daftar Tugas Kuliah.
class TugasValidationException implements Exception {
  const TugasValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}
