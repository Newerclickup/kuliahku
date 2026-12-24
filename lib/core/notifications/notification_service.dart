import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// Antarmuka layanan notifikasi terpusat untuk aplikasi KuliahKu.
/// Memisahkan namespace ID untuk Jadwal (`100000 + id`) dan Tugas (`200000 + id`).
abstract class NotificationService {
  static const int jadwalIdOffset = 100000;
  static const int tugasIdOffset = 200000;
  static const int testNotificationId = 900001;

  static const String jadwalChannelId = 'jadwal_kuliah_channel';
  static const String jadwalChannelName = 'Pengingat Jadwal Kuliah';
  static const String jadwalChannelDescription =
      'Pengingat rutin mingguan sebelum mata kuliah dimulai';

  static const String tugasChannelId = 'tugas_deadline_channel';
  static const String tugasChannelName = 'Pengingat Deadline Tugas';
  static const String tugasChannelDescription =
      'Pengingat satu kali sebelum batas waktu pengumpulan tugas kuliah';

  static int jadwalNotificationId(int matkulId) => jadwalIdOffset + matkulId;

  static int tugasNotificationId(int tugasId) => tugasIdOffset + tugasId;

  Future<void> initialize();

  Future<bool> requestPermissionIfNeeded();

  Future<void> scheduleJadwalReminder({
    required int matkulId,
    required String title,
    required String body,
    required DateTime scheduledDate,
  });

  Future<void> cancelJadwalReminder(int matkulId);

  Future<void> scheduleTugasReminder({
    required int tugasId,
    required String title,
    required String body,
    required DateTime scheduledDate,
  });

  Future<void> cancelTugasReminder(int tugasId);

  /// Menampilkan notifikasi tes instan (fail-safe: kembalikan `false` jika izin ditolak/gagal).
  Future<bool> showTestNotification();
}

/// Implementasi lokal [NotificationService] menggunakan `flutter_local_notifications`
/// dengan mode `AndroidScheduleMode.inexactAllowWhileIdle` (aman Play Store).
class LocalNotificationService implements NotificationService {
  LocalNotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static final Int64List _jadwalVibrationPattern = Int64List.fromList(
    const <int>[0, 400, 200, 400],
  );

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    const androidInitSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initSettings = InitializationSettings(android: androidInitSettings);

    await _plugin.initialize(settings: initSettings);

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(
      AndroidNotificationChannel(
        NotificationService.jadwalChannelId,
        NotificationService.jadwalChannelName,
        description: NotificationService.jadwalChannelDescription,
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        vibrationPattern: _jadwalVibrationPattern,
      ),
    );
    await androidPlugin?.createNotificationChannel(
      AndroidNotificationChannel(
        NotificationService.tugasChannelId,
        NotificationService.tugasChannelName,
        description: NotificationService.tugasChannelDescription,
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        vibrationPattern: _jadwalVibrationPattern,
      ),
    );

    _initialized = true;
  }

  @override
  Future<bool> requestPermissionIfNeeded() async {
    await initialize();

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) {
      return true;
    }

    final enabled = await androidPlugin.areNotificationsEnabled();
    if (enabled == true) {
      return true;
    }

    final granted = await androidPlugin.requestNotificationsPermission();
    return granted ?? true;
  }

  @override
  Future<void> scheduleJadwalReminder({
    required int matkulId,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    await initialize();

    final tzScheduledDate = tz.TZDateTime(
      tz.local,
      scheduledDate.year,
      scheduledDate.month,
      scheduledDate.day,
      scheduledDate.hour,
      scheduledDate.minute,
    );

    final androidDetails = AndroidNotificationDetails(
      NotificationService.jadwalChannelId,
      NotificationService.jadwalChannelName,
      channelDescription: NotificationService.jadwalChannelDescription,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      vibrationPattern: _jadwalVibrationPattern,
    );

    await _plugin.zonedSchedule(
      id: NotificationService.jadwalNotificationId(matkulId),
      title: title,
      body: body,
      scheduledDate: tzScheduledDate,
      notificationDetails: NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  @override
  Future<void> cancelJadwalReminder(int matkulId) async {
    await initialize();
    await _plugin.cancel(
      id: NotificationService.jadwalNotificationId(matkulId),
    );
  }

  @override
  Future<void> scheduleTugasReminder({
    required int tugasId,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    await initialize();

    final tzScheduledDate = tz.TZDateTime(
      tz.local,
      scheduledDate.year,
      scheduledDate.month,
      scheduledDate.day,
      scheduledDate.hour,
      scheduledDate.minute,
    );

    final androidDetails = AndroidNotificationDetails(
      NotificationService.tugasChannelId,
      NotificationService.tugasChannelName,
      channelDescription: NotificationService.tugasChannelDescription,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      vibrationPattern: _jadwalVibrationPattern,
    );

    await _plugin.zonedSchedule(
      id: NotificationService.tugasNotificationId(tugasId),
      title: title,
      body: body,
      scheduledDate: tzScheduledDate,
      notificationDetails: NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancelTugasReminder(int tugasId) async {
    await initialize();
    await _plugin.cancel(
      id: NotificationService.tugasNotificationId(tugasId),
    );
  }

  @override
  Future<bool> showTestNotification() async {
    try {
      final granted = await requestPermissionIfNeeded();
      if (!granted) {
        return false;
      }

      final androidDetails = AndroidNotificationDetails(
        NotificationService.jadwalChannelId,
        NotificationService.jadwalChannelName,
        channelDescription: NotificationService.jadwalChannelDescription,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        vibrationPattern: _jadwalVibrationPattern,
      );

      await _plugin.show(
        id: NotificationService.testNotificationId,
        title: 'Tes Pengingat KuliahKu',
        body: 'Notifikasi pengingat jadwal aktif dan siap digunakan.',
        notificationDetails: NotificationDetails(android: androidDetails),
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
