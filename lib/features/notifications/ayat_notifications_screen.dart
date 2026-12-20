import 'package:flutter/material.dart';
import '../../core/database/library_db.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/storage/app_state.dart';
import '../../core/theme/app_themes.dart';
import '../../widgets/athar_card_sheet.dart';

class AyatNotificationsScreen extends StatefulWidget {
  const AyatNotificationsScreen({super.key});

  @override
  State<AyatNotificationsScreen> createState() =>
      _AyatNotificationsScreenState();
}

class _AyatNotificationsScreenState extends State<AyatNotificationsScreen> {
  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    LibraryDb.instance.getTadabburItems().then((rows) {
      if (mounted) setState(() => _items = rows);
    });
  }

  void _openFlow(Map<String, dynamic> item, AppState state) {
    final theme = state.currentTheme;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(20),
          children: [
            _step('١. الآية الكريمة', theme.goldAccent,
                child: Column(children: [
                  Text(item['ayah'] as String,
                      textAlign: TextAlign.center,
                      style: AppThemes.quranTextStyle(
                          quranFontId: state.quranFontId,
                          fontSize: 22,
                          color: theme.primary)),
                  Text(item['reference'] as String,
                      style: TextStyle(color: theme.textSecondary)),
                ])),
            _step('٢. القصة التشبيهية', theme.primary,
                child: Text(item['story'] as String,
                    style: const TextStyle(fontSize: 15, height: 1.7))),
            _step('٣. التفسير الميسر', theme.secondary,
                child: Text(item['tafsir'] as String,
                    style: const TextStyle(fontSize: 15, height: 1.7))),
            _step('٤. درّة من أقوال العلماء', theme.goldAccent,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('«${item['scholar_quote']}»',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, height: 1.6)),
                      const SizedBox(height: 6),
                      Text('— ${item['scholar_name']}',
                          style: TextStyle(color: theme.textSecondary)),
                    ])),
            ElevatedButton.icon(
              onPressed: () => AtharCardSheet.show(
                context,
                categoryLabel: 'تدبّر آية',
                mainText: item['ayah'] as String,
                sourceText: item['reference'] as String,
              ),
              style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primary, foregroundColor: Colors.white),
              icon: const Icon(Icons.auto_awesome),
              label: const Text('مشاركة كبطاقة أثر'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _step(String title, Color c, {required Widget child}) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title,
                    style: TextStyle(fontWeight: FontWeight.bold, color: c)),
                const SizedBox(height: 8),
                child,
              ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = state.currentTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('إشعارات الآيات والتدبّر')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      'عدد الإشعارات اليومية: ${state.dailyNotifCount} إشعاراً',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  Slider(
                    value: state.dailyNotifCount.toDouble(),
                    min: 5,
                    max: 50,
                    divisions: 45,
                    activeColor: theme.primary,
                    onChanged: (v) =>
                        state.updateNotificationSettings(count: v.round()),
                  ),
                  Text(
                      'أوقات الهدوء (عدم الإزعاج): من ${state.quietStartHour}:00 إلى ${state.quietEndHour}:00',
                      style: TextStyle(color: theme.textSecondary)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final n = await NotificationService.instance
                                .scheduleDailyAyatNotifications(
                              count: state.dailyNotifCount,
                              quietStartHour: state.quietStartHour,
                              quietEndHour: state.quietEndHour,
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                  content: Text(
                                      'تمت جدولة $n إشعاراً يومياً + تذكير الورد')));
                            }
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: theme.primary,
                              foregroundColor: Colors.white),
                          icon: const Icon(Icons.notifications_active_rounded),
                          label: const Text('تفعيل الجدولة'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () => NotificationService.instance
                            .sendTestAyatNotification(),
                        child: const Text('تجربة إشعار'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text('بطاقات التدبّر (اضغط لفتح المسار الرباعي)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ..._items.map((item) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  title: Text(item['ayah'] as String,
                      style: AppThemes.quranTextStyle(
                          quranFontId: state.quranFontId,
                          fontSize: 19,
                          color: theme.primary)),
                  subtitle: Text('${item['reference']} • اضغط للتدبّر'),
                  onTap: () => _openFlow(item, state),
                ),
              )),
        ],
      ),
    );
  }
}
