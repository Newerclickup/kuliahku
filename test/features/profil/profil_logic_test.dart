import 'package:flutter_test/flutter_test.dart';
import 'package:kuliahku/features/profil/domain/profil_logic.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Pure Logic — ambilInisialNama', () {
    test('kosong dan spasi saja mengembalikan string kosong', () {
      expect(ambilInisialNama(''), '');
      expect(ambilInisialNama('    '), '');
    });

    test('1 kata mengembalikan 1 huruf kapital', () {
      expect(ambilInisialNama('Kahlil'), 'K');
      expect(ambilInisialNama('  budi  '), 'B');
    });

    test('2 kata atau lebih mengembalikan 2 huruf pertama kapital', () {
      expect(ambilInisialNama('Kahlil Gibran'), 'KG');
      expect(ambilInisialNama('  siti   rahma  wati '), 'SR');
    });
  });

  group('Pure Logic — ThemeMode & DefaultReminder Parser/Serializer', () {
    test('parseThemeMode dan themeModeToString konsisten dengan fallback system',
        () {
      expect(themeModeToString(ThemeMode.system), 'system');
      expect(themeModeToString(ThemeMode.light), 'light');
      expect(themeModeToString(ThemeMode.dark), 'dark');

      expect(parseThemeMode('system'), ThemeMode.system);
      expect(parseThemeMode('light'), ThemeMode.light);
      expect(parseThemeMode('dark'), ThemeMode.dark);
      expect(parseThemeMode(null), ThemeMode.system);
      expect(parseThemeMode('invalid'), ThemeMode.system);
    });

    test('parseDefaultReminder dan defaultReminderToString konsisten dengan fallback 30',
        () {
      expect(defaultReminderToString(null), 'none');
      expect(defaultReminderToString(15), '15');
      expect(defaultReminderToString(30), '30');
      expect(defaultReminderToString(60), '60');
      expect(defaultReminderToString(99), '30');

      expect(parseDefaultReminder('none'), isNull);
      expect(parseDefaultReminder('15'), 15);
      expect(parseDefaultReminder('30'), 30);
      expect(parseDefaultReminder('60'), 60);
      expect(parseDefaultReminder(null), 30);
      expect(parseDefaultReminder('999'), 30);
    });
  });
}
