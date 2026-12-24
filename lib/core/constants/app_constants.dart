/// Konstanta aplikasi KuliahKu (kategori tetap MVP, hari, prioritas, dll.).
abstract final class AppConstants {
  static const String appName = 'KuliahKu';
  static const String localeId = 'id_ID';

  /// Jenis transaksi.
  static const String jenisMasuk = 'masuk';
  static const String jenisKeluar = 'keluar';

  /// Kategori pengeluaran tetap untuk MVP.
  static const List<String> kategoriPengeluaran = [
    'Makan',
    'Transport',
    'Kos',
    'Pendidikan',
    'Hiburan',
    'Belanja',
    'Lainnya',
  ];

  /// Kategori pemasukan tetap untuk MVP.
  static const List<String> kategoriPemasukan = [
    'Uang Saku',
    'Gaji/Honor',
    'Lainnya',
  ];

  /// Pemetaan angka hari (1-7) ke nama hari bahasa Indonesia.
  static const Map<int, String> namaHari = {
    1: 'Senin',
    2: 'Selasa',
    3: 'Rabu',
    4: 'Kamis',
    5: 'Jumat',
    6: 'Sabtu',
    7: 'Minggu',
  };

  /// Opsi pengingat sebelum kelas dalam menit (`null` = Mati).
  static const List<int?> opsiPengingatJadwal = [null, 15, 30, 60];

  /// Opsi pengingat sebelum deadline tugas dalam menit (`null` = Mati).
  /// `60` = 1 jam, `180` = 3 jam, `1440` = H-1, `4320` = H-3.
  static const List<int?> opsiPengingatTugas = [null, 60, 180, 1440, 4320];

  /// Prioritas tugas.
  static const int prioritasRendah = 1;
  static const int prioritasSedang = 2;
  static const int prioritasTinggi = 3;

  static const Map<int, String> labelPrioritas = {
    prioritasRendah: 'Rendah',
    prioritasSedang: 'Sedang',
    prioritasTinggi: 'Tinggi',
  };
}
