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
  int _selected = 0;

  @override
  void initState() {
    super.initState();
    LibraryDb.instance.getMoodItems().then((r) {
      if (mounted) setState(() => _moods = r);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = state.currentTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('حالتك اليوم')),
      body: _moods.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('كيف تشعر اليوم؟',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(_moods.length, (i) {
                    final m = _moods[i];
                    return ChoiceChip(
                      label: Text('${m['emoji']} ${m['mood_title']}'),
                      selected: _selected == i,
                      onSelected: (_) => setState(() => _selected = i),
                    );
                  }),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(_moods[_selected]['ayah'] as String,
                            textAlign: TextAlign.center,
                            style: AppThemes.quranTextStyle(
                                quranFontId: state.quranFontId,
                                fontSize: 23,
                                color: theme.primary)),
                        Text(_moods[_selected]['reference'] as String,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: theme.textSecondary)),
                        const Divider(height: 22),
                        Text('رسالة تطمينية:',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: theme.primary)),
                        Text(_moods[_selected]['comforting_message'] as String,
                            style: const TextStyle(height: 1.7)),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.highlight,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('دعاء مناسب لحالتك:',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(_moods[_selected]['dua'] as String,
                                  style: const TextStyle(height: 1.6)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          onPressed: () => AtharCardSheet.show(
                            context,
                            categoryLabel:
                                '${_moods[_selected]['mood_title']}',
                            mainText: _moods[_selected]['ayah'] as String,
                            sourceText:
                                _moods[_selected]['reference'] as String,
                          ),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: theme.primary,
                              foregroundColor: Colors.white),
                          icon: const Icon(Icons.auto_awesome),
                          label: const Text('مشاركة بطاقة أثر'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
