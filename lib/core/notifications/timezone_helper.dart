import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Menginisialisasi database zona waktu IANA dan memilih lokasi lokal berdasarkan
/// `DateTime.now().timeZoneOffset` tanpa plugin native tambahan.
void initializeLocalTimezone([Duration? overrideOffset]) {
  tz_data.initializeTimeZones();

  final offset = overrideOffset ?? DateTime.now().timeZoneOffset;
  final location = resolveLocalLocation(offset);
  tz.setLocalLocation(location);
}

/// Menentukan `tz.Location` berdasarkan [offset]:
/// Prioritas: `Asia/Jakarta` (+7), `Asia/Makassar` (+8), `Asia/Jayapura` (+9),
/// lalu lokasi IANA pertama yang offset-nya cocok, dan fallback ke `UTC`.
tz.Location resolveLocalLocation(Duration offset) {
  const preferredIndonesianZones = <String>[
    'Asia/Jakarta',
    'Asia/Makassar',
    'Asia/Jayapura',
  ];

  for (final name in preferredIndonesianZones) {
    final loc = tz.timeZoneDatabase.locations[name];
    if (loc != null && loc.currentTimeZone.offset == offset) {
      return loc;
    }
  }

  for (final loc in tz.timeZoneDatabase.locations.values) {
    if (loc.currentTimeZone.offset == offset) {
      return loc;
    }
  }

  return tz.UTC;
}
