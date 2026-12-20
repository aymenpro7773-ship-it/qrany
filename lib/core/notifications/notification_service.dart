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

  NotificationDetails _buildDetails(String deliveryMode, String style) {
    final isSilent = deliveryMode == 'silent';
    final isPopup = deliveryMode == 'popup';
    final channelId = 'ayat_${deliveryMode}_$style';

    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        'إشعارات آيات والتدبّر',
        channelDescription: 'إشعارات قرآنية وتدبرية مصنفة حسب اختيارك',
        importance: isSilent
            ? Importance.low
            : (isPopup ? Importance.max : Importance.high),
        priority: isSilent
            ? Priority.low
            : (isPopup ? Priority.max : Priority.high),
        playSound: !isSilent,
        enableVibration: !isSilent,
        styleInformation: const BigTextStyleInformation(''),
      ),
      iOS: DarwinNotificationDetails(presentSound: !isSilent),
    );
  }

  Future<List<Map<String, String>>> _buildPersonalizedPool(
      List<String> categories) async {
    final pool = <Map<String, String>>[];
    final tadabbur = await LibraryDb.instance.getTadabburItems();
    for (final t in tadabbur) {
      pool.add({
        'cat': 'القصص والعبر',
        'title': 'تدبّر آية • ${t['reference']}',
        'ayah': '${t['ayah']}',
        'story': '${t['story']}',
        'tafsir': '${t['tafsir']}',
      });
    }

    if (categories.contains('أسباب النزول')) {
      final asbab = await LibraryDb.instance.getAsbabNuzul();
      for (final a in asbab.take(30)) {
        pool.add({
          'cat': 'أسباب النزول',
          'title': 'سبب نزول • ${a['category']}',
          'ayah': '${a['text_ar']}',
          'story': '${a['reference']}',
          'tafsir': '${a['text_ar']}',
        });
      }
    }

    // Dynamic Quran ayahs matching chosen categories
    final catKeywords = <String, String>{
      'الرحمة والأمل': 'رحم|غفر|توب',
      'الرزق والبركة': 'رزق|فضل|برك',
      'السكينة والطمأنينة': 'سكين|طمان|معكم',
      'الجنة والنعيم': 'جنه|نعيم|انهار',
    };
    for (final cat in categories) {
      final kw = catKeywords[cat];
      if (kw != null) {
        final ayahs = await LibraryDb.instance.getAyahsForMood(kw, '');
        for (final a in ayahs.take(15)) {
          pool.add({
            'cat': cat,
            'title': '$cat • ${a['surah_name']} (${a['ayah_number']})',
            'ayah': '${a['text_uthmani']}',
            'story': '${a['tafsir_saadi']}',
            'tafsir': '${a['tafsir_muyassar']}',
          });
        }
      }
    }
    return pool;
  }

  String _formatBody(Map<String, String> item, String style) {
    final ayah = item['ayah'] ?? '';
    final tafsir = item['tafsir'] ?? '';
    final story = item['story'] ?? '';
    if (style == 'compact') return ayah;
    if (style == 'full') {
      return '$ayah\n\n📖 التفسير: $tafsir\n\n💡 لطيفة/قصة: $story';
    }
    return '$ayah\n\n📖 $tafsir';
  }

  Future<void> sendTestAyatNotification({
    String style = 'tadabbur',
    String deliveryMode = 'sound',
    List<String> categories = const ['الرحمة والأمل', 'القصص والعبر'],
  }) async {
    await requestPermissions();
    final pool = await _buildPersonalizedPool(categories);
    final item = pool.isNotEmpty
        ? pool.first
        : {
            'title': 'آية وتدبّر • الرعد: 28',
            'ayah': 'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
            'tafsir': 'الطمأنينة الحقيقية للقلب لا تكون إلا بذكر الله.',
            'story': 'الذكر للقلب مثل الماء للسمك.',
          };

    await _plugin.show(
      id: 9001,
      title: item['title'],
      body: _formatBody(item, style),
      notificationDetails: _buildDetails(deliveryMode, style),
    );
  }

  Future<int> scheduleDailyAyatNotifications({
    required int count,
    required int quietStartHour,
    required int quietEndHour,
    required String style,
    required String deliveryMode,
    required List<String> categories,
  }) async {
    await requestPermissions();
    await _plugin.cancelAll();

    final pool = await _buildPersonalizedPool(categories);
    if (pool.isEmpty) return 0;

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
    final details = _buildDetails(deliveryMode, style);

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

      final item = pool[i % pool.length];
      await _plugin.zonedSchedule(
        id: 100 + i,
        title: item['title'],
        body: _formatBody(item, style),
        scheduledDate: tz.TZDateTime.from(targetLocal, tz.UTC),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      scheduled++;
    }

    var wirdTime = DateTime(now.year, now.month, now.day, 20, 0);
    if (!wirdTime.isAfter(now)) wirdTime = wirdTime.add(const Duration(days: 1));
    await _plugin.zonedSchedule(
      id: 777,
      title: 'تذكير الوِرد اليومي',
      body: 'لا تنسَ وردك اليومي من كتاب الله لتحافظ على سلسلة التزامك.',
      scheduledDate: tz.TZDateTime.from(wirdTime, tz.UTC),
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    return scheduled;
  }
}
