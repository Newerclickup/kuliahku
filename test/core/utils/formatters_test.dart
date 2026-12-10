import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kuliahku/core/utils/formatters.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('AppFormatters (id_ID)', () {
    test('formatRupiah menghasilkan format Rp dengan pemisah ribuan titik', () {
      expect(AppFormatters.formatRupiah(15000), 'Rp 15.000');
      expect(AppFormatters.formatRupiah(1500000), 'Rp 1.500.000');
    });

    test('formatBulanKey dan formatJamPad menghasilkan format zero-padded', () {
      expect(AppFormatters.formatBulanKey(DateTime(2026, 3, 5)), '2026-03');
      expect(AppFormatters.formatJamPad(8, 5), '08:05');
    });
  });
}
