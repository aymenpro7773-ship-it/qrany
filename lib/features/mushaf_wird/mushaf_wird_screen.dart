import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../core/database/library_db.dart';
import '../../core/storage/app_state.dart';
import '../../core/theme/app_themes.dart';
import '../../widgets/athar_card_sheet.dart';
import '../hifz/hifz_recitation_screen.dart';

class MushafWirdScreen extends StatefulWidget {
  final int? initialPage;
  const MushafWirdScreen({super.key, this.initialPage});

  @override
  State<MushafWirdScreen> createState() => _MushafWirdScreenState();
}

class _MushafWirdScreenState extends State<MushafWirdScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late PageController _pageController;
  int _currentPage = 1;
  bool _fullScreenReading = false;
  List<Map<String, dynamic>> _surahs = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _currentPage = (widget.initialPage ?? 1).clamp(1, 604);
    _pageController = PageController(initialPage: _currentPage - 1);
    LibraryDb.instance.getSurahs().then((s) {
      if (mounted) setState(() => _surahs = s);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _jumpToPage(int page) {
    final target = page.clamp(1, 604);
    setState(() => _currentPage = target);
    if (_pageController.hasClients) {
      _pageController.jumpToPage(target - 1);
    }
    _tabController.animateTo(0);
  }

  void _showSurahIndexDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        builder: (_, ctrl) => Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(14),
              child: Text('فهرس سور القرآن الكريم (114 سورة)',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: ListView.builder(
                controller: ctrl,
                itemCount: _surahs.length,
                itemBuilder: (_, i) {
                  final s = _surahs[i];
                  return ListTile(
                    leading: CircleAvatar(child: Text('${s['id']}')),
                    title: Text('${s['name']}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle:
                        Text('${s['revelation_type']} • ${s['ayah_count']} آية'),
                    trailing: Text('ص ${s['start_page']}'),
                    onTap: () {
                      Navigator.pop(context);
                      _jumpToPage(s['start_page'] as int);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuranSearchSheet(AppState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _QuranSearchSheet(
        quranFontId: state.quranFontId,
        onSelectPage: (p) {
          Navigator.pop(context);
          _jumpToPage(p);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = state.currentTheme;

    return Scaffold(
      appBar: _fullScreenReading
          ? null
          : AppBar(
              title: Text('المصحف الشريف • ص $_currentPage'),
              actions: [
                IconButton(
                  tooltip: 'فهرس السور',
                  onPressed: _showSurahIndexDialog,
                  icon: const Icon(Icons.format_list_numbered_rtl_rounded),
                ),
                IconButton(
                  tooltip: 'بحث في القرآن',
                  onPressed: () => _showQuranSearchSheet(state),
                  icon: const Icon(Icons.search_rounded),
                ),
                IconButton(
                  tooltip: 'قراءة بملء الشاشة',
                  onPressed: () => setState(() => _fullScreenReading = true),
                  icon: const Icon(Icons.fullscreen_rounded),
                ),
              ],
              bottom: TabBar(
                controller: _tabController,
                indicatorColor: theme.goldAccent,
                labelColor: theme.primary,
                tabs: const [
                  Tab(text: 'المصحف (604 ص)'),
                  Tab(text: 'الوِرد اليومي'),
                  Tab(text: 'الموضوعات والنزول'),
                ],
              ),
            ),
      body: TabBarView(
        controller: _tabController,
        physics: _fullScreenReading
            ? const NeverScrollableScrollPhysics()
            : null,
        children: [
          // Tab 1: Full 604-Page RTL Mushaf
          Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                reverse: true,
                itemCount: 604,
                onPageChanged: (idx) {
                  setState(() => _currentPage = idx + 1);
                  state.setWirdBookmark(idx + 1);
                },
                itemBuilder: (_, idx) => _MushafPageView(
                  pageNumber: idx + 1,
                  fullScreen: _fullScreenReading,
                  onToggleFullScreen: () =>
                      setState(() => _fullScreenReading = !_fullScreenReading),
                ),
              ),
              if (_fullScreenReading)
                Positioned(
                  top: 38,
                  left: 14,
                  child: FloatingActionButton.small(
                    heroTag: 'exitFs',
                    backgroundColor: theme.surface.withAlpha(220),
                    onPressed: () => setState(() => _fullScreenReading = false),
                    child: Icon(Icons.fullscreen_exit_rounded,
                        color: theme.primary),
                  ),
                ),
            ],
          ),

          // Tab 2: Real Smart Daily Wird Planner
          _WirdPlannerTab(onOpenPage: _jumpToPage),

          // Tab 3: 745 Quran Topics & Asbab Al-Nuzul
          _TopicsAndAsbabTab(onOpenPage: _jumpToPage),
        ],
      ),
    );
  }
}

class _MushafPageView extends StatefulWidget {
  final int pageNumber;
  final bool fullScreen;
  final VoidCallback onToggleFullScreen;

  const _MushafPageView({
    required this.pageNumber,
    required this.fullScreen,
    required this.onToggleFullScreen,
  });

  @override
  State<_MushafPageView> createState() => _MushafPageViewState();
}

class _MushafPageViewState extends State<_MushafPageView> {
  List<Map<String, dynamic>> _ayahs = [];
  Map<String, String> _gharib = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await LibraryDb.instance.getAyahsByPage(widget.pageNumber);
    final gh = await LibraryDb.instance.getGharibForPage(widget.pageNumber);
    if (mounted) {
      setState(() {
        _ayahs = rows;
        _gharib = gh;
        _loading = false;
      });
    }
  }

  void _openAyahEncyclopedia(Map<String, dynamic> ayah, AppState state) {
    final theme = state.currentTheme;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => DefaultTabController(
        length: 4,
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.78,
          maxChildSize: 0.94,
          builder: (_, ctrl) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
                child: Column(
                  children: [
                    Text(
                      '${ayah['surah_name']} • الآية ${ayah['ayah_number']} (ص ${ayah['page']})',
                      style: TextStyle(
                          color: theme.primary, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ayah['text_uthmani'] as String,
                      textAlign: TextAlign.center,
                      style: AppThemes.quranTextStyle(
                          quranFontId: state.quranFontId,
                          fontSize: 21,
                          height: 1.75),
                    ),
                  ],
                ),
              ),
              TabBar(
                isScrollable: true,
                indicatorColor: theme.goldAccent,
                labelColor: theme.primary,
                tabs: const [
                  Tab(text: 'الميسر'),
                  Tab(text: 'السعدي'),
                  Tab(text: 'ابن كثير'),
                  Tab(text: 'الجلالين'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _tafsirScroll('${ayah['tafsir_muyassar']}', ctrl),
                    _tafsirScroll(
                        (ayah['tafsir_saadi'] as String).isNotEmpty
                            ? ayah['tafsir_saadi'] as String
                            : ayah['tafsir_muyassar'] as String,
                        ctrl),
                    _tafsirScroll(
                        (ayah['tafsir_ibn_kathir'] as String).isNotEmpty
                            ? ayah['tafsir_ibn_kathir'] as String
                            : ayah['tafsir_muyassar'] as String,
                        ctrl),
                    _tafsirScroll('${ayah['tafsir_jalalayn']}', ctrl),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(
                  spacing: 8,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => HifzRecitationScreen(
                              initialPage: widget.pageNumber,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: theme.primary,
                          foregroundColor: Colors.white),
                      icon: const Icon(Icons.mic_rounded, size: 18),
                      label: const Text('سمّع هذه الصفحة'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => AtharCardSheet.show(
                        context,
                        categoryLabel: '${ayah['surah_name']}',
                        mainText: ayah['text_uthmani'] as String,
                        sourceText:
                            '${ayah['surah_name']} • آية ${ayah['ayah_number']}',
                      ),
                      icon: const Icon(Icons.auto_awesome, size: 18),
                      label: const Text('بطاقة أثر'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tafsirScroll(String text, ScrollController ctrl) => ListView(
        controller: ctrl,
        padding: const EdgeInsets.all(18),
        children: [
          Text(text, style: const TextStyle(fontSize: 16, height: 1.85)),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = state.currentTheme;

    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_ayahs.isEmpty) return const Center(child: Text('صفحة فارغة'));

    final firstAyah = _ayahs.first;
    final juz = firstAyah['juz'];
    final surahTitle = firstAyah['surah_name'];

    return Container(
      margin: EdgeInsets.all(widget.fullScreen ? 6 : 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: theme.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.goldAccent.withAlpha(150), width: 1.8),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(20), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          // Top Mushaf Page Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('الجزء $juz',
                  style: TextStyle(
                      color: theme.goldAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 13)),
              Text('$surahTitle',
                  style: TextStyle(
                      color: theme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14)),
              Text('صفحة ${widget.pageNumber}',
                  style: TextStyle(
                      color: theme.goldAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 13)),
            ],
          ),
          Divider(color: theme.goldAccent.withAlpha(110), height: 14),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RichText(
                    textAlign: TextAlign.justify,
                    textDirection: TextDirection.rtl,
                    text: TextSpan(
                      style: AppThemes.quranTextStyle(
                        quranFontId: state.quranFontId,
                        fontSize: state.quranFontSize,
                        color: theme.textPrimary,
                        height: 2.05,
                      ),
                      children: [
                        for (final a in _ayahs) ...[
                          if ((a['ayah_number'] as int) == 1)
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: Container(
                                width: double.infinity,
                                margin:
                                    const EdgeInsets.symmetric(vertical: 10),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: theme.highlight,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: theme.goldAccent.withAlpha(140)),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      '${a['surah_name']}',
                                      textAlign: TextAlign.center,
                                      style: AppThemes.quranTextStyle(
                                        quranFontId: state.quranFontId,
                                        fontSize: 21,
                                        color: theme.primary,
                                        height: 1.4,
                                      ),
                                    ),
                                    if ((a['surah_id'] as int) != 1 &&
                                        (a['surah_id'] as int) != 9)
                                      Text(
                                        'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                                        textAlign: TextAlign.center,
                                        style: AppThemes.quranTextStyle(
                                          quranFontId: state.quranFontId,
                                          fontSize: 19,
                                          color: theme.textSecondary,
                                          height: 1.5,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          TextSpan(
                            text: '${a['text_uthmani']} ',
                            recognizer: TapGestureRecognizer()
                              ..onTap = () => _openAyahEncyclopedia(a, state),
                          ),
                          TextSpan(
                            text: '﴿${a['ayah_number']}﴾ ',
                            style: TextStyle(
                              color: theme.goldAccent,
                              fontSize: state.quranFontSize * 0.82,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () => _openAyahEncyclopedia(a, state),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('اضغط على أي آية للتفسير (4 تفاسير)',
                  style: TextStyle(fontSize: 11, color: theme.textSecondary)),
              Row(
                children: [
                  IconButton(
                    iconSize: 20,
                    onPressed: () =>
                        state.setQuranFontSize(state.quranFontSize - 2),
                    icon: const Icon(Icons.text_decrease_rounded),
                  ),
                  IconButton(
                    iconSize: 20,
                    onPressed: () =>
                        state.setQuranFontSize(state.quranFontSize + 2),
                    icon: const Icon(Icons.text_increase_rounded),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WirdPlannerTab extends StatelessWidget {
  final ValueChanged<int> onOpenPage;
  const _WirdPlannerTab({required this.onOpenPage});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = state.currentTheme;
    final pct = (state.khatmahProgress * 100).toStringAsFixed(1);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                SizedBox(
                  width: 78,
                  height: 78,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: state.khatmahProgress,
                        strokeWidth: 8,
                        color: theme.primary,
                        backgroundColor: theme.highlight,
                      ),
                      Center(
                        child: Text('$pct%',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ورد اليوم: ص ${state.wirdCurrentPage} ← ص ${state.wirdEndPageToday}',
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: theme.primary)),
                      const SizedBox(height: 4),
                      Text('سلسلة الالتزام: ${state.wirdStreak} أيام متواصلة'),
                      Text('المقدار: ${state.wirdPagesPerDay} صفحات يومياً',
                          style: TextStyle(color: theme.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => onOpenPage(state.wirdCurrentPage),
                style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14)),
                icon: const Icon(Icons.menu_book_rounded),
                label: Text('اقرأ ورد اليوم (ص ${state.wirdCurrentPage})'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: state.wirdDoneToday
                    ? null
                    : () {
                        state.completeWirdToday();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  'تقبل الله! تم إتمام ورد اليوم والانتقال لورد الغد (+30 نقطة)')),
                        );
                      },
                style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14)),
                icon: const Icon(Icons.check_circle_rounded),
                label: Text(state.wirdDoneToday ? 'أُنجز اليوم ✓' : 'أتممت وردي'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('اختر مقدار وردك اليومي:',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [2, 4, 5, 10, 20]
                      .map((p) => ChoiceChip(
                            label: Text(p == 20
                                ? 'جزء كامل (20 ص)'
                                : p == 10
                                    ? 'نصف جزء (10 ص)'
                                    : '$p صفحات'),
                            selected: state.wirdPagesPerDay == p,
                            onSelected: (_) => state.setWirdPagesPerDay(p),
                          ))
                      .toList(),
                ),
                const Divider(height: 24),
                Text('تعديل صفحة التوقف الحالية (ص ${state.wirdCurrentPage}):',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Slider(
                  value: state.wirdCurrentPage.toDouble(),
                  min: 1,
                  max: 604,
                  divisions: 603,
                  activeColor: theme.primary,
                  onChanged: (v) => state.setWirdBookmark(v.round()),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TopicsAndAsbabTab extends StatefulWidget {
  final ValueChanged<int> onOpenPage;
  const _TopicsAndAsbabTab({required this.onOpenPage});

  @override
  State<_TopicsAndAsbabTab> createState() => _TopicsAndAsbabTabState();
}

class _TopicsAndAsbabTabState extends State<_TopicsAndAsbabTab> {
  String _search = '';
  List<Map<String, dynamic>> _topics = [];
  List<Map<String, dynamic>> _asbab = [];
  bool _showAsbab = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final t = await LibraryDb.instance.getQuranTopics(search: _search);
    final a = await LibraryDb.instance.getAsbabNuzul(search: _search);
    if (mounted) {
      setState(() {
        _topics = t;
        _asbab = a;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('موضوعات القرآن (745)'),
                    selected: !_showAsbab,
                    onSelected: (_) => setState(() => _showAsbab = false),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('أسباب النزول'),
                    selected: _showAsbab,
                    onSelected: (_) => setState(() => _showAsbab = true),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                decoration: InputDecoration(
                  hintText: 'ابحث في موضوعات القرآن أو أسباب النزول...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onChanged: (v) {
                  _search = v;
                  _load();
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            itemCount: _showAsbab ? _asbab.length : _topics.length,
            itemBuilder: (_, i) {
              if (_showAsbab) {
                final item = _asbab[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${item['category']}',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Text('${item['text_ar']}',
                            style: const TextStyle(height: 1.7)),
                        if ((item['reference'] as String).isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text('${item['reference']}',
                                style: const TextStyle(fontSize: 12)),
                          ),
                      ],
                    ),
                  ),
                );
              }
              final t = _topics[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text('${t['title']}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      '${t['surah_name']} • الآيات ${t['from_ayah']} إلى ${t['to_ayah']}'),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: () => widget.onOpenPage(t['surah_page'] as int),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _QuranSearchSheet extends StatefulWidget {
  final String quranFontId;
  final ValueChanged<int> onSelectPage;
  const _QuranSearchSheet(
      {required this.quranFontId, required this.onSelectPage});

  @override
  State<_QuranSearchSheet> createState() => _QuranSearchSheetState();
}

class _QuranSearchSheetState extends State<_QuranSearchSheet> {
  List<Map<String, dynamic>> _results = [];

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      builder: (_, ctrl) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: TextField(
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'اكتب كلمة أو آية للبحث في المصحف كاملاً...',
                prefixIcon: const Icon(Icons.search),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onChanged: (q) async {
                final r = await LibraryDb.instance.searchQuran(q);
                if (mounted) setState(() => _results = r);
              },
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: ctrl,
              itemCount: _results.length,
              itemBuilder: (_, i) {
                final r = _results[i];
                return ListTile(
                  title: Text('${r['text_uthmani']}',
                      style: AppThemes.quranTextStyle(
                          quranFontId: widget.quranFontId, fontSize: 19)),
                  subtitle: Text(
                      '${r['surah_name']} • آية ${r['ayah_number']} • ص ${r['page']}'),
                  onTap: () => widget.onSelectPage(r['page'] as int),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
