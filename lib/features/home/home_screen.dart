import 'package:flutter/material.dart';
import '../../core/database/library_db.dart';
import '../../core/storage/app_state.dart';
import '../../core/theme/app_themes.dart';
import '../adhkar/adhkar_tasbih_screen.dart';
import '../hadith/hadith_screen.dart';
import '../hifz/hifz_recitation_screen.dart';
import '../mood/mood_quran_screen.dart';
import '../mushaf_wird/mushaf_wird_screen.dart';
import '../notifications/ayat_notifications_screen.dart';
import '../sahabah/sahabah_screen.dart';
import '../seerah/seerah_screen.dart';
import '../settings/appearance_settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _DashboardTab(),
      const MushafWirdScreen(),
      const HifzRecitationScreen(),
      const HadithScreen(),
      const AppearanceSettingsScreen(),
    ];

    return Scaffold(
      body: pages[_navIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (i) => setState(() => _navIndex = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_rounded), label: 'الرئيسية'),
          NavigationDestination(
              icon: Icon(Icons.menu_book_rounded), label: 'المصحف'),
          NavigationDestination(
              icon: Icon(Icons.mic_rounded), label: 'التسميع'),
          NavigationDestination(
              icon: Icon(Icons.library_books_rounded), label: 'الحديث'),
          NavigationDestination(
              icon: Icon(Icons.palette_rounded), label: 'المظاهر'),
        ],
      ),
    );
  }
}

class _DashboardTab extends StatefulWidget {
  const _DashboardTab();

  @override
  State<_DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<_DashboardTab> {
  Map<String, int> _stats = {};

  @override
  void initState() {
    super.initState();
    LibraryDb.instance.getStats().then((s) {
      if (mounted) setState(() => _stats = s);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = state.currentTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('منصة آيات الإسلامية',
                      style: AppThemes.buildTextStyle(
                          fontId: state.uiFontId,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: theme.primary)),
                  Text(
                      'المكتبة المدمجة: ${_stats['ayahs'] ?? 6236} آية • ${_stats['hadiths'] ?? 24000}+ حديث',
                      style:
                          TextStyle(fontSize: 12, color: theme.textSecondary)),
                ],
              ),
              IconButton.filledTonal(
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AppearanceSettingsScreen())),
                icon: const Icon(Icons.color_lens_rounded),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(colors: [theme.primary, theme.secondary]),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('لوحة تقدمي الشخصي',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _kpi('الوِرد', 'ص ${state.wirdCurrentPage}',
                        '${state.wirdStreak} يوم'),
                    _kpi('التسميع', '${state.hifzPoints} ن',
                        '${state.recitedAyahs} آية'),
                    _kpi('السيرة/صحابة', '${state.readSeerahIds.length}',
                        '${state.readSahabahIds.length} صحابي'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('الأقسام المتكاملة (بدون إنترنت)',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.25,
            children: [
              _moduleCard(
                  context,
                  'إشعارات التدبّر',
                  '${state.dailyNotifCount} إشعاراً يومياً',
                  Icons.notifications_active_rounded,
                  theme.primary,
                  () => const AyatNotificationsScreen()),
              _moduleCard(
                  context,
                  'حالتك اليوم',
                  'آيات ودعاء لمشاعرك',
                  Icons.favorite_rounded,
                  const Color(0xFFC0564B),
                  () => const MoodQuranScreen()),
              _moduleCard(
                  context,
                  'التسميع الصوتي',
                  'تصحيح وتلقين بالصوت',
                  Icons.mic_rounded,
                  theme.goldAccent,
                  () => const HifzRecitationScreen()),
              _moduleCard(
                  context,
                  'السيرة النبوية',
                  'خط زمني تفاعلي',
                  Icons.timeline_rounded,
                  const Color(0xFF2B6CB0),
                  () => const SeerahScreen()),
              _moduleCard(
                  context,
                  'أعظم الصحابة',
                  'قصص ومواقف خالدة',
                  Icons.groups_rounded,
                  const Color(0xFF2F855A),
                  () => const SahabahScreen()),
              _moduleCard(
                  context,
                  'الأذكار والسبحة',
                  'حصن المسلم الكامل',
                  Icons.wb_twilight_rounded,
                  const Color(0xFF805AD5),
                  () => const AdhkarTasbihScreen()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kpi(String title, String main, String sub) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
            color: Colors.black.withAlpha(45),
            borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            Text(title,
                style: const TextStyle(color: Colors.white70, fontSize: 11)),
            Text(main,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15)),
            Text(sub,
                style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ],
        ),
      );

  Widget _moduleCard(BuildContext context, String title, String sub,
      IconData icon, Color color, Widget Function() builder) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => builder())),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleAvatar(
                backgroundColor: color.withAlpha(35),
                child: Icon(icon, color: color),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15)),
                  Text(sub,
                      style: TextStyle(
                          fontSize: 11,
                          color: AppScope.of(context).currentTheme.textSecondary)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
