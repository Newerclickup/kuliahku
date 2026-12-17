import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuliahku/features/keuangan/presentation/widgets/rupiah_input_formatter.dart';

TextEditingValue _ketik(String teks) {
  return const RupiahInputFormatter().formatEditUpdate(
    TextEditingValue.empty,
    TextEditingValue(text: teks),
  );
}

void main() {
  group('RupiahInputFormatter', () {
    test('format memberi pemisah ribuan titik', () {
      expect(RupiahInputFormatter.format(0), '0');
      expect(RupiahInputFormatter.format(999), '999');
      expect(RupiahInputFormatter.format(1000), '1.000');
      expect(RupiahInputFormatter.format(15000), '15.000');
      expect(RupiahInputFormatter.format(1500000), '1.500.000');
    });

    test('parse mengambil angka saja, null jika kosong', () {
      expect(RupiahInputFormatter.parse('1.500.000'), 1500000);
      expect(RupiahInputFormatter.parse('Rp 15.000'), 15000);
      expect(RupiahInputFormatter.parse(''), isNull);
      expect(RupiahInputFormatter.parse('abc'), isNull);
    });

    test('mengetik memformat otomatis dan kursor di akhir', () {
      final hasil = _ketik('15000');
      expect(hasil.text, '15.000');
      expect(hasil.selection.baseOffset, 6);
    });

    test('karakter non-angka dibuang dan nol di depan dihapus', () {
      expect(_ketik('abc12').text, '12');
      expect(_ketik('0').text, '');
      expect(_ketik('007500').text, '7.500');
    });

    test('dibatasi maksimal 12 digit', () {
      expect(_ketik('1234567890123').text, '123.456.789.012');
    });
  });
}
