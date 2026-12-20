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
  List<Map<String, dynamic>> _tadabbur = [];
  List<Map<String, dynamic>> _asbab = [];

  static const _allCategories = [
    'الرحمة والأمل',
    'القصص والعبر',
    'الرزق والبركة',
    'السكينة والطمأنينة',
    'الجنة والنعيم',
    'أسباب النزول',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final t = await LibraryDb.instance.getTadabburItems();
    final a = await LibraryDb.instance.getAsbabNuzul();
    if (mounted) {
      setState(() {
        _tadabbur = t;
        _asbab = a;
      });
    }
  }

  void _openStoryFlow(Map<String, dynamic> item, AppState state) {
    final theme = state.currentTheme;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.82,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.all(20),
          children: [
            _step('١. الآية الكريمة', theme.goldAccent,
                Column(children: [
                  Text('${item['ayah']}',
                      textAlign: TextAlign.center,
                      style: AppThemes.quranTextStyle(
                          quranFontId: state.quranFontId,
                          fontSize: 22,
                          color: theme.primary)),
                  const SizedBox(height: 6),
                  Text('${item['reference']}',
                      style: TextStyle(color: theme.textSecondary)),
                ])),
            _step('٢. القصة الرحيمة واللطيفة الإيمانية', theme.primary,
                Text('${item['story']}',
                    style: const TextStyle(fontSize: 15.5, height: 1.8))),
            _step('٣. التفسير الجميل الميسّر', theme.secondary,
                Text('${item['tafsir']}',
                    style: const TextStyle(fontSize: 15.5, height: 1.8))),
            _step('٤. درّة من أقوال العلماء', theme.goldAccent,
                Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('«${item['scholar_quote']}»',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, height: 1.7)),
                      const SizedBox(height: 6),
                      Text('— ${item['scholar_name']}',
                          style: TextStyle(color: theme.textSecondary)),
                    ])),
            ElevatedButton.icon(
              onPressed: () => AtharCardSheet.show(
                context,
                categoryLabel: 'آية وقصة وتدبّر',
                mainText: '${item['ayah']}',
                sourceText: '${item['reference']}',
              ),
              style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14)),
              icon: const Icon(Icons.auto_awesome),
              label: const Text('مشاركة كبطاقة أثر'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _step(String title, Color c, Widget child) => Card(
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
    final sample = _tadabbur.isNotEmpty ? _tadabbur.first : null;

    return Scaffold(
      appBar: AppBar(title: const Text('استوديو الإشعارات والتدبّر')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Live Preview of Notification Shape
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                  colors: [theme.primary.withAlpha(230), theme.secondary]),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('معاينة شكل الإشعار على شاشة هاتفك',
                        style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                    Icon(
                      state.notifDeliveryMode == 'silent'
                          ? Icons.notifications_off_rounded
                          : Icons.notifications_active_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          'آيات • ${state.notifCategories.first} (${sample?['reference'] ?? 'الشرح: 5'})',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: theme.primary)),
                      const SizedBox(height: 4),
                      Text(
                        sample?['ayah'] ??
                            'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا ۝ إِنَّ مَعَ الْعُسْرِ يُسْرًا',
                        style: AppThemes.quranTextStyle(
                            quranFontId: state.quranFontId, fontSize: 16),
                      ),
                      if (state.notifStyle != 'compact')
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '📖 ${sample?['tafsir'] ?? 'التفسير الميسر يظهر هنا...'}',
                            style: TextStyle(
                                fontSize: 12, color: theme.textSecondary),
                          ),
                        ),
                      if (state.notifStyle == 'full')
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '💡 ${sample?['story'] ?? 'القصة الرحيمة وسبب النزول...'}',
                            style: TextStyle(
                                fontSize: 12, color: theme.textSecondary),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Category selection ("ماذا تريد أن يظهر اليوم؟")
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('ماذا تريد أن يظهر اليوم من تصنيفات؟',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _allCategories.map((cat) {
                      final active = state.notifCategories.contains(cat);
                      return FilterChip(
                        label: Text(cat),
                        selected: active,
                        onSelected: (_) => state.toggleNotifCategory(cat),
                      );
                    }).toList(),
                  ),
                  const Divider(height: 22),

                  const Text('شكل الإشعار ومحتواه:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('مختصر (آية فقط)'),
                        selected: state.notifStyle == 'compact',
                        onSelected: (_) => state.updateNotificationSettings(
                            style: 'compact'),
                      ),
                      ChoiceChip(
                        label: const Text('تدبّري (آية + تفسير)'),
                        selected: state.notifStyle == 'tadabbur',
                        onSelected: (_) => state.updateNotificationSettings(
                            style: 'tadabbur'),
                      ),
                      ChoiceChip(
                        label: const Text('كامل (قصة وتفسير)'),
                        selected: state.notifStyle == 'full',
                        onSelected: (_) =>
                            state.updateNotificationSettings(style: 'full'),
                      ),
                    ],
                  ),
                  const Divider(height: 22),

                  const Text('مكان ونمط التنبيه:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('صوت + اهتزاز'),
                        selected: state.notifDeliveryMode == 'sound',
                        onSelected: (_) => state.updateNotificationSettings(
                            deliveryMode: 'sound'),
                      ),
                      ChoiceChip(
                        label: const Text('صامت (شريط الإشعارات)'),
                        selected: state.notifDeliveryMode == 'silent',
                        onSelected: (_) => state.updateNotificationSettings(
                            deliveryMode: 'silent'),
                      ),
                      ChoiceChip(
                        label: const Text('عاجل منبثق أعلى الشاشة'),
                        selected: state.notifDeliveryMode == 'popup',
                        onSelected: (_) => state.updateNotificationSettings(
                            deliveryMode: 'popup'),
                      ),
                    ],
                  ),
                  const Divider(height: 22),

                  Text('عدد الإشعارات اليومية: ${state.dailyNotifCount}',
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

                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: state.quietStartHour,
                          decoration:
                              const InputDecoration(labelText: 'بداية الاختفاء (الهدوء)'),
                          items: List.generate(
                              24,
                              (h) => DropdownMenuItem(
                                  value: h, child: Text('$h:00'))),
                          onChanged: (v) => state.updateNotificationSettings(
                              quietStart: v),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: state.quietEndHour,
                          decoration:
                              const InputDecoration(labelText: 'عودة التشغيل'),
                          items: List.generate(
                              24,
                              (h) => DropdownMenuItem(
                                  value: h, child: Text('$h:00'))),
                          onChanged: (v) =>
                              state.updateNotificationSettings(quietEnd: v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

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
                              style: state.notifStyle,
                              deliveryMode: state.notifDeliveryMode,
                              categories: state.notifCategories,
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                  content: Text(
                                      'تمت جدولة $n إشعاراً حسب اختياراتك!')));
                            }
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: theme.primary,
                              foregroundColor: Colors.white),
                          icon: const Icon(Icons.check_circle_rounded),
                          label: const Text('حفظ وتفعيل الجدولة'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () => NotificationService.instance
                            .sendTestAyatNotification(
                          style: state.notifStyle,
                          deliveryMode: state.notifDeliveryMode,
                          categories: state.notifCategories,
                        ),
                        child: const Text('تجربة الآن'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),
          const Text('آيات وقصص رحيمة وتفسير وسبب نزول',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ..._tadabbur.map((item) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  title: Text('${item['ayah']}',
                      style: AppThemes.quranTextStyle(
                          quranFontId: state.quranFontId,
                          fontSize: 19,
                          color: theme.primary)),
                  subtitle: Text(
                      '${item['reference']} • اضغط لقراءة القصة الرحيمة والتفسير'),
                  onTap: () => _openStoryFlow(item, state),
                ),
              )),
          if (_asbab.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text('من أسباب النزول (${_asbab.length} رواية وموقف)',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ..._asbab.take(25).map((a) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Chip(label: Text('${a['category']}')),
                        const SizedBox(height: 6),
                        Text('${a['text_ar']}',
                            style: const TextStyle(height: 1.7)),
                        if ('${a['reference']}'.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text('${a['reference']}',
                                style: TextStyle(
                                    fontSize: 12, color: theme.textSecondary)),
                          ),
                      ],
                    ),
                  ),
                )),
          ],
        ],
      ),
    );
  }
}
