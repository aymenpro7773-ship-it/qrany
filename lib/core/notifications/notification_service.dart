import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../database/library_db.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings =
        InitializationSettings(android: androidInit, iOS: iosInit);
    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  Future<void> requestPermissions() async {
    await init();
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();
  }

  Future<void> sendTestAyatNotification() async {
    await requestPermissions();
    final items = await LibraryDb.instance.getTadabburItems();
    final first = items.isNotEmpty
        ? items.first
        : {
            'ayah': 'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
            'reference': 'سورة الرعد: 28',
          };
    await _plugin.show(
      id: 9001,
      title: 'آية وتدبّر • ${first['reference']}',
      body: '${first['ayah']}',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'ayat_tadabbur_channel',
          'إشعارات الآيات والتدبر',
          channelDescription: 'تذكير يومي بآيات قصيرة وقصص تدبرية',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  Future<int> scheduleDailyAyatNotifications({
    required int count,
    required int quietStartHour,
    required int quietEndHour,
  }) async {
    await requestPermissions();
    await _plugin.cancelAll();

    final tadabbur = await LibraryDb.instance.getTadabburItems();
    if (tadabbur.isEmpty) return 0;

    final activeHours = <int>[];
    for (int h = 0; h < 24; h++) {
      final inQuiet = quietStartHour > quietEndHour
          ? (h >= quietStartHour || h < quietEndHour)
          : (h >= quietStartHour && h < quietEndHour);
      if (!inQuiet) activeHours.add(h);
    }
    if (activeHours.isEmpty) activeHours.addAll([8, 12, 16, 20]);

    final now = DateTime.now();
    final totalActiveMinutes = activeHours.length * 60;
    final stepMinutes = (totalActiveMinutes / count).floor().clamp(15, 360);

    int scheduled = 0;
    for (int i = 0; i < count; i++) {
      final offsetMin = i * stepMinutes;
      final hourSlotIdx = (offsetMin ~/ 60) % activeHours.length;
      final hour = activeHours[hourSlotIdx];
      final minute = offsetMin % 60;

      var targetLocal = DateTime(now.year, now.month, now.day, hour, minute);
      if (!targetLocal.isAfter(now)) {
        targetLocal = targetLocal.add(const Duration(days: 1));
      }

      final item = tadabbur[i % tadabbur.length];
      await _plugin.zonedSchedule(
        id: 100 + i,
        title: 'آية وتدبّر • ${item['reference']}',
        body: '${item['ayah']}',
        scheduledDate: tz.TZDateTime.from(targetLocal, tz.UTC),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'ayat_tadabbur_channel',
            'إشعارات الآيات والتدبر',
            channelDescription: 'إشعارات يومية بالآيات القصيرة',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      scheduled++;
    }

    var wirdTime = DateTime(now.year, now.month, now.day, 20, 0);
    if (!wirdTime.isAfter(now)) {
      wirdTime = wirdTime.add(const Duration(days: 1));
    }
    await _plugin.zonedSchedule(
      id: 777,
      title: 'تذكير الوِرد اليومي',
      body: 'لا تنسَ وردك اليومي من كتاب الله لتحافظ على سلسلة التزامك.',
      scheduledDate: tz.TZDateTime.from(wirdTime, tz.UTC),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'wird_reminder_channel',
          'تذكير الورد اليومي',
          channelDescription: 'تذكير يومي بقراءة الورد القرآني',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    return scheduled;
  }
}
