import 'package:flutter/material.dart';
import '../../core/database/library_db.dart';
import '../../core/storage/app_state.dart';
import '../../core/theme/app_themes.dart';
import '../adhkar/adhkar_tasbih_screen.dart';
import '../hadith/hadith_screen.dart';
import '../hifz/hifz_recitation_screen.dart';
import '../kids/kids_academy_screen.dart';
import '../mood/mood_quran_screen.dart';
import '../mushaf_wird/mushaf_wird_screen.dart';
import '../notifications/ayat_notifications_screen.dart';
import '../prophets_seerah/prophets_seerah_screen.dart';
import '../quiz/islamic_quiz_screen.dart';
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
    final state = AppScope.of(context);
    final pages = [
      _DashboardTab(
        onOpenWird: () => setState(() => _navIndex = 1),
      ),
      MushafWirdScreen(initialPage: state.wirdCurrentPage),
      HifzRecitationScreen(initialPage: state.wirdCurrentPage),
      const IslamicQuizScreen(),
      const KidsAcademyScreen(),
    ];

    return Scaffold(
      body: pages[_navIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (i) => setState(() => _navIndex = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.mosque_rounded), label: 'الرئيسية'),
          NavigationDestination(
              icon: Icon(Icons.menu_book_rounded), label: 'المصحف'),
          NavigationDestination(
              icon: Icon(Icons.mic_rounded), label: 'التسميع'),
          NavigationDestination(
              icon: Icon(Icons.quiz_rounded), label: 'اختبارات'),
          NavigationDestination(
              icon: Icon(Icons.child_care_rounded), label: 'الأطفال'),
        ],
      ),
    );
  }
}

class _DashboardTab extends StatefulWidget {
  final VoidCallback onOpenWird;
  const _DashboardTab({required this.onOpenWird});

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
    final pct = (state.khatmahProgress * 100).toStringAsFixed(1);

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
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: theme.primary)),
                  Text(
                    '${_stats['ayahs'] ?? 6236} آية • 4 تفاسير • ${_stats['hadiths'] ?? 36000}+ حديث',
                    style: TextStyle(fontSize: 12, color: theme.textSecondary),
                  ),
                ],
              ),
              IconButton.filledTonal(
                tooltip: 'المظاهر والخطوط',
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AppearanceSettingsScreen())),
                icon: const Icon(Icons.palette_rounded),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Royal Islamic Dashboard Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [theme.primary, theme.secondary],
              ),
              boxShadow: [
                BoxShadow(
                  color: theme.primary.withAlpha(65),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 66,
                      height: 66,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: state.khatmahProgress,
                            strokeWidth: 7,
                            color: Colors.white,
                            backgroundColor: Colors.white.withAlpha(55),
                          ),
                          Center(
                            child: Text('$pct%',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('وِردك اليومي',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 13)),
                          Text(
                            'من ص ${state.wirdCurrentPage} إلى ص ${state.wirdEndPageToday}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'التزام ${state.wirdStreak} أيام • ${state.hifzPoints} نقطة',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: widget.onOpenWird,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: theme.primary,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        icon: const Icon(Icons.menu_book_rounded),
                        label: const Text('افتح المصحف على الورد'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          const Text('الأقسام والموسوعات المتكاملة',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.24,
            children: [
              _card(
                  context,
                  'إشعارات التدبّر',
                  'الشكل والتصنيفات والقصص',
                  Icons.notifications_active_rounded,
                  theme.primary,
                  () => const AyatNotificationsScreen()),
              _card(
                  context,
                  'كيف حالك اليوم؟',
                  '20 حالة ومئات الآيات',
                  Icons.favorite_rounded,
                  const Color(0xFFC0564B),
                  () => const MoodQuranScreen()),
              _card(
                  context,
                  'الأنبياء والسيرة',
                  '25 نبياً + السيرة + 99 اسماً',
                  Icons.auto_stories_rounded,
                  const Color(0xFF1D4ED8),
                  () => const ProphetsSeerahScreen()),
              _card(
                  context,
                  'الحديث الشريف',
                  '+36,000 حديث بالبحث',
                  Icons.library_books_rounded,
                  const Color(0xFF047857),
                  () => const HadithScreen()),
              _card(
                  context,
                  'اختبار الـ 1000 سؤال',
                  'تحدٍ متجدد كل يوم',
                  Icons.emoji_events_rounded,
                  theme.goldAccent,
                  () => const IslamicQuizScreen()),
              _card(
                  context,
                  'أكاديمية الأطفال',
                  'وضوء وصلاة بالرسوم والصوت',
                  Icons.child_friendly_rounded,
                  const Color(0xFFD97706),
                  () => const KidsAcademyScreen()),
              _card(
                  context,
                  'الأذكار والسبحة',
                  'حصن المسلم الكامل',
                  Icons.wb_twilight_rounded,
                  const Color(0xFF7C3AED),
                  () => const AdhkarTasbihScreen()),
              _card(
                  context,
                  'المظاهر والخطوط',
                  'الخط العثماني و5 سمات',
                  Icons.color_lens_rounded,
                  const Color(0xFF334155),
                  () => const AppearanceSettingsScreen()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, String title, String sub, IconData icon,
      Color color, Widget Function() builder) {
    final theme = AppScope.of(context).currentTheme;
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
                backgroundColor: color.withAlpha(32),
                child: Icon(icon, color: color),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14.5)),
                  Text(sub,
                      style:
                          TextStyle(fontSize: 11, color: theme.textSecondary)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
