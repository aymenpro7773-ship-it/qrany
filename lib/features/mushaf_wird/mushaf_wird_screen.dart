import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../core/storage/app_state.dart';
import '../../core/theme/app_themes.dart';
import '../../data/islamic_data.dart';
import '../../widgets/athar_card_sheet.dart';

class MushafWirdScreen extends StatefulWidget {
  const MushafWirdScreen({super.key});

  @override
  State<MushafWirdScreen> createState() => _MushafWirdScreenState();
}

class _MushafWirdScreenState extends State<MushafWirdScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedSurahIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showGharibMeaning(
      BuildContext context, String word, String meaning, AppState state) {
    final theme = state.currentTheme;
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_stories_rounded, color: theme.goldAccent),
                const SizedBox(width: 8),
                Text(
                  'معنى الكلمة الغريبة',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: theme.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              word,
              style: AppThemes.quranTextStyle(
                quranFontId: state.quranFontId,
                fontSize: 28,
                color: theme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              meaning,
              style: TextStyle(fontSize: 16, height: 1.6, color: theme.textPrimary),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  List<InlineSpan> _buildInteractiveAyahSpans(
      QuranAyah ayah, AppState state, AppThemePreset theme) {
    if (ayah.gharibWords.isEmpty) {
      return [TextSpan(text: ayah.text)];
    }
    final words = ayah.text.split(' ');
    final spans = <InlineSpan>[];
    for (int i = 0; i < words.length; i++) {
      final w = words[i];
      final cleanMatch = ayah.gharibWords.entries.where((e) => w.contains(e.key));
      if (cleanMatch.isNotEmpty) {
        final entry = cleanMatch.first;
        spans.add(
          TextSpan(
            text: '$w ',
            style: TextStyle(
              color: theme.primary,
              decoration: TextDecoration.underline,
              decorationColor: theme.goldAccent,
              decorationStyle: TextDecorationStyle.dotted,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () =>
                  _showGharibMeaning(context, entry.key, entry.value, state),
          ),
        );
      } else {
        spans.add(TextSpan(text: '$w '));
      }
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = state.currentTheme;
    final surah = IslamicData.surahs[_selectedSurahIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('المصحف والورد اليومي'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: theme.goldAccent,
          labelColor: theme.primary,
          tabs: const [
            Tab(icon: Icon(Icons.menu_book_rounded), text: 'المصحف الشريف'),
            Tab(icon: Icon(Icons.bookmark_added_rounded), text: 'الوِرد اليومي'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Mushaf
          Column(
            children: [
              // Surah & Mode Controls
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                color: theme.surface,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            value: _selectedSurahIndex,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              labelText: 'فهرس السور',
                            ),
                            items: List.generate(
                              IslamicData.surahs.length,
                              (idx) => DropdownMenuItem(
                                value: idx,
                                child: Text(
                                    'سورة ${IslamicData.surahs[idx].name} (ج ${IslamicData.surahs[idx].juz} • ص ${IslamicData.surahs[idx].startPage})'),
                              ),
                            ),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _selectedSurahIndex = v);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            ChoiceChip(
                              label: const Text('وضع المصحف'),
                              selected: !state.isTafsirMode,
                              onSelected: (_) => state.toggleTafsirMode(false),
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: const Text('القراءة التفسيرية'),
                              selected: state.isTafsirMode,
                              onSelected: (_) => state.toggleTafsirMode(true),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            IconButton(
                              tooltip: 'تصغير الخط',
                              onPressed: () => state
                                  .setQuranFontSize(state.quranFontSize - 2),
                              icon: const Icon(Icons.text_decrease_rounded),
                            ),
                            IconButton(
                              tooltip: 'تكبير الخط',
                              onPressed: () => state
                                  .setQuranFontSize(state.quranFontSize + 2),
                              icon: const Icon(Icons.text_increase_rounded),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Surah Ornamental Header
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: theme.highlight,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: theme.goldAccent.withAlpha(140), width: 1.5),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'سورة ${surah.name}',
                            style: AppThemes.quranTextStyle(
                              quranFontId: state.quranFontId,
                              fontSize: 24,
                              color: theme.primary,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${surah.revelationType} • الجزء ${surah.juz} • الصفحة ${surah.startPage}',
                            style: TextStyle(
                                color: theme.textSecondary, fontSize: 13),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'اضغط على الكلمات المنقّطة بالذهبي لمعرفة معناها فوراً (الغريب)',
                            style: TextStyle(
                                color: theme.goldAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (!state.isTafsirMode)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: RichText(
                            textAlign: TextAlign.justify,
                            textDirection: TextDirection.rtl,
                            text: TextSpan(
                              style: AppThemes.quranTextStyle(
                                quranFontId: state.quranFontId,
                                fontSize: state.quranFontSize,
                                color: theme.textPrimary,
                              ),
                              children: [
                                for (final ayah in surah.ayahs) ...[
                                  ..._buildInteractiveAyahSpans(
                                      ayah, state, theme),
                                  TextSpan(
                                    text: ' ﴿${ayah.number}﴾ ',
                                    style: TextStyle(
                                      color: theme.goldAccent,
                                      fontSize: state.quranFontSize * 0.8,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      ...surah.ayahs.map(
                        (ayah) => Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                RichText(
                                  textDirection: TextDirection.rtl,
                                  text: TextSpan(
                                    style: AppThemes.quranTextStyle(
                                      quranFontId: state.quranFontId,
                                      fontSize: state.quranFontSize,
                                      color: theme.textPrimary,
                                    ),
                                    children: [
                                      ..._buildInteractiveAyahSpans(
                                          ayah, state, theme),
                                      TextSpan(
                                        text: ' ﴿${ayah.number}﴾',
                                        style: TextStyle(
                                            color: theme.goldAccent,
                                            fontSize:
                                                state.quranFontSize * 0.78),
                                      ),
                                    ],
                                  ),
                                ),
                                const Divider(height: 22),
                                Text(
                                  'التفسير الميسر: ${ayah.tafsir}',
                                  style: TextStyle(
                                      fontSize: 14,
                                      height: 1.6,
                                      color: theme.textSecondary),
                                ),
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: TextButton.icon(
                                    onPressed: () => AtharCardSheet.show(
                                      context,
                                      categoryLabel: 'آية من سورة ${surah.name}',
                                      mainText: ayah.text,
                                      sourceText:
                                          'سورة ${surah.name} • آية ${ayah.number}',
                                    ),
                                    icon: const Icon(Icons.auto_awesome, size: 18),
                                    label: const Text('مشاركة كبطاقة أثر'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),

          // Tab 2: Dedicated Daily Wird
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.local_fire_department_rounded,
                              color: theme.goldAccent, size: 32),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'سلسلة الالتزام: ${state.wirdStreak} أيام',
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'الهدف اليومي: ${state.wirdGoal}',
                                style: TextStyle(color: theme.textSecondary),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Text('اختر مقدار وِردك اليومي:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: ['5 صفحات', 'نصف جزء', 'جزء كامل', 'جزءان']
                            .map((goal) => ChoiceChip(
                                  label: Text(goal),
                                  selected: state.wirdGoal == goal,
                                  onSelected: (_) => state.setWirdGoal(goal),
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'العلامة المرجعية الذكية (أين توقفت)',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'توقفت عند الصفحة: ${state.wirdCurrentPage} من 604',
                        style: TextStyle(
                            fontSize: 15,
                            color: theme.primary,
                            fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: state.wirdCurrentPage / 604,
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(8),
                        color: theme.primary,
                        backgroundColor: theme.highlight,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => state.setWirdBookmark(
                                  state.wirdCurrentPage + 5),
                              icon: const Icon(Icons.add_rounded),
                              label: const Text('تقدم 5 صفحات'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: state.wirdDoneToday
                                  ? null
                                  : () {
                                      state.completeWirdToday();
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                              'تقبل الله! تم إتمام ورد اليوم (+25 نقطة)'),
                                        ),
                                      );
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.primary,
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.check_circle_rounded),
                              label: Text(state.wirdDoneToday
                                  ? 'أُنجز اليوم ✓'
                                  : 'أتممت وردي'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
