import 'package:flutter/material.dart';
import '../../core/database/library_db.dart';
import '../../core/storage/app_state.dart';
import '../../core/theme/app_themes.dart';
import '../../widgets/athar_card_sheet.dart';

class MoodQuranScreen extends StatefulWidget {
  const MoodQuranScreen({super.key});

  @override
  State<MoodQuranScreen> createState() => _MoodQuranScreenState();
}

class _MoodQuranScreenState extends State<MoodQuranScreen> {
  List<Map<String, dynamic>> _moods = [];
  int _selectedIdx = 0;
  List<Map<String, dynamic>> _matchingAyahs = [];
  bool _loadingAyahs = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final moods = await LibraryDb.instance.getMoodItems();
    if (mounted) {
      setState(() => _moods = moods);
      if (moods.isNotEmpty) await _selectMood(0);
    }
  }

  Future<void> _selectMood(int idx) async {
    setState(() {
      _selectedIdx = idx;
      _loadingAyahs = true;
    });
    final m = _moods[idx];
    final rows = await LibraryDb.instance.getAyahsForMood(
      m['keywords'] as String,
      m['featured_ayahs'] as String,
    );
    if (mounted) {
      setState(() {
        _matchingAyahs = rows;
        _loadingAyahs = false;
      });
    }
  }

  void _openFourTafsirs(Map<String, dynamic> ayah, AppState state) {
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
          initialChildSize: 0.72,
          builder: (_, ctrl) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  '${ayah['surah_name']} • آية ${ayah['ayah_number']}',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: theme.primary),
                ),
              ),
              const TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: 'الميسر'),
                  Tab(text: 'السعدي'),
                  Tab(text: 'ابن كثير'),
                  Tab(text: 'الجلالين'),
                ],
              ),
              Expanded(
                child: TabBarView(children: [
                  _t('${ayah['tafsir_muyassar']}', ctrl),
                  _t('${ayah['tafsir_saadi']}'.isNotEmpty ? '${ayah['tafsir_saadi']}' : '${ayah['tafsir_muyassar']}', ctrl),
                  _t('${ayah['tafsir_ibn_kathir']}'.isNotEmpty ? '${ayah['tafsir_ibn_kathir']}' : '${ayah['tafsir_muyassar']}', ctrl),
                  _t('${ayah['tafsir_jalalayn']}', ctrl),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _t(String text, ScrollController ctrl) => ListView(
        controller: ctrl,
        padding: const EdgeInsets.all(16),
        children: [Text(text, style: const TextStyle(fontSize: 16, height: 1.8))],
      );

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = state.currentTheme;
    final currentMood = _moods.isNotEmpty ? _moods[_selectedIdx] : null;

    return Scaffold(
      appBar: AppBar(title: const Text('كيف حالك اليوم؟ (الصيدلية القرآنية)')),
      body: _moods.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                SizedBox(
                  height: 60,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemCount: _moods.length,
                    itemBuilder: (_, i) {
                      final m = _moods[i];
                      return Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: ChoiceChip(
                          label: Text('${m['emoji']} ${m['mood_title']}'),
                          selected: _selectedIdx == i,
                          onSelected: (_) => _selectMood(i),
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: _loadingAyahs
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.builder(
                          padding: const EdgeInsets.all(14),
                          itemCount: _matchingAyahs.length + 1,
                          itemBuilder: (_, i) {
                            if (i == 0 && currentMood != null) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 14),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(18),
                                  gradient: LinearGradient(
                                      colors: [theme.primary, theme.secondary]),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${currentMood['emoji']} ${currentMood['mood_title']} • (${_matchingAyahs.length} آية من القرآن الكريم)',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${currentMood['comforting_message']}',
                                      style: const TextStyle(
                                          color: Colors.white, height: 1.6),
                                    ),
                                    const SizedBox(height: 10),
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withAlpha(45),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '🤲 الدعاء: ${currentMood['dua']}',
                                        style: const TextStyle(
                                            color: Colors.white, height: 1.6),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }
                            final ayah = _matchingAyahs[i - 1];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      '${ayah['text_uthmani']} ﴿${ayah['ayah_number']}﴾',
                                      style: AppThemes.quranTextStyle(
                                          quranFontId: state.quranFontId,
                                          fontSize: 21,
                                          color: theme.primary),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${ayah['surah_name']} • صفحة ${ayah['page']}',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: theme.textSecondary),
                                    ),
                                    const Divider(height: 16),
                                    Text(
                                      '${ayah['tafsir_muyassar']}',
                                      style: TextStyle(
                                          fontSize: 14,
                                          color: theme.textSecondary,
                                          height: 1.6),
                                    ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        TextButton(
                                          onPressed: () =>
                                              _openFourTafsirs(ayah, state),
                                          child: const Text('التفاسير الأربعة'),
                                        ),
                                        TextButton.icon(
                                          onPressed: () => AtharCardSheet.show(
                                            context,
                                            categoryLabel:
                                                '${currentMood?['mood_title'] ?? ''}',
                                            mainText:
                                                '${ayah['text_uthmani']}',
                                            sourceText:
                                                '${ayah['surah_name']} • آية ${ayah['ayah_number']}',
                                          ),
                                          icon: const Icon(Icons.auto_awesome,
                                              size: 16),
                                          label: const Text('بطاقة أثر'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
