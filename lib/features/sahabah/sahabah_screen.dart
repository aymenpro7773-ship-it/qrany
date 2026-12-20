import 'package:flutter/material.dart';
import '../../core/database/library_db.dart';
import '../../core/storage/app_state.dart';
import '../../widgets/athar_card_sheet.dart';

class SahabahScreen extends StatefulWidget {
  const SahabahScreen({super.key});

  @override
  State<SahabahScreen> createState() => _SahabahScreenState();
}

class _SahabahScreenState extends State<SahabahScreen> {
  String _cat = 'الكل';
  List<Map<String, dynamic>> _stories = [];
  final _cats = const [
    'الكل',
    'العشرة المبشرون',
    'المهاجرون',
    'الأنصار',
    'الصحابيات',
    'مواقف في التضحية والعدل',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await LibraryDb.instance.getSahabahStories(category: _cat);
    if (mounted) setState(() => _stories = rows);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = state.currentTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('قصص أعظم الصحابة')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: _cats
                  .map((c) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: ChoiceChip(
                          label: Text(c),
                          selected: _cat == c,
                          onSelected: (_) {
                            _cat = c;
                            _load();
                          },
                        ),
                      ))
                  .toList(),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _stories.length,
              itemBuilder: (_, i) {
                final s = _stories[i];
                final id = s['id'] as int;
                final read = state.readSahabahIds.contains(id);
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Chip(label: Text(s['category'] as String)),
                            IconButton(
                              onPressed: () => state.toggleSahabahRead(id),
                              icon: Icon(
                                read
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color:
                                    read ? theme.primary : theme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        Text(s['name'] as String,
                            style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: theme.primary)),
                        Text(s['title'] as String,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Text(s['story'] as String,
                            style: const TextStyle(height: 1.7)),
                        const SizedBox(height: 8),
                        Text('الدرس المستفاد: ${s['takeaway']}',
                            style: TextStyle(
                                color: theme.goldAccent,
                                fontWeight: FontWeight.bold)),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => AtharCardSheet.show(
                              context,
                              categoryLabel: s['name'] as String,
                              mainText: s['story'] as String,
                              sourceText: s['takeaway'] as String,
                            ),
                            icon: const Icon(Icons.auto_awesome, size: 16),
                            label: const Text('بطاقة أثر'),
                          ),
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
