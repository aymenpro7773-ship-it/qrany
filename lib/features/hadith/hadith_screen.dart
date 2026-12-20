import 'package:flutter/material.dart';
import '../../core/database/library_db.dart';
import '../../core/storage/app_state.dart';
import '../../widgets/athar_card_sheet.dart';

class HadithScreen extends StatefulWidget {
  const HadithScreen({super.key});

  @override
  State<HadithScreen> createState() => _HadithScreenState();
}

class _HadithScreenState extends State<HadithScreen> {
  List<Map<String, dynamic>> _books = [];
  String _selectedBook = 'bukhari';
  String _search = '';
  List<Map<String, dynamic>> _hadiths = [];
  bool _loading = true;
  int _offset = 0;
  static const int _pageSize = 35;

  @override
  void initState() {
    super.initState();
    _initBooks();
  }

  Future<void> _initBooks() async {
    final books = await LibraryDb.instance.getHadithBooksSummary();
    if (books.isNotEmpty) {
      _selectedBook = books.first['book_key'] as String;
    }
    setState(() => _books = books);
    await _loadHadiths(reset: true);
  }

  Future<void> _loadHadiths({bool reset = false}) async {
    if (reset) _offset = 0;
    setState(() => _loading = true);
    final rows = await LibraryDb.instance.queryHadiths(
      bookKey: _selectedBook,
      search: _search,
      limit: _pageSize,
      offset: _offset,
    );
    if (mounted) {
      setState(() {
        if (reset) {
          _hadiths = rows;
        } else {
          _hadiths.addAll(rows);
        }
        _offset += rows.length;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppScope.of(context).currentTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('موسوعة الحديث الشريف')),
      body: Column(
        children: [
          Container(
            color: theme.surface,
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                if (_books.isNotEmpty)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _books.map((b) {
                        final key = b['book_key'] as String;
                        return Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: ChoiceChip(
                            label: Text(
                                '${b['book_name']} (${b['total_count']})'),
                            selected: _selectedBook == key,
                            onSelected: (_) {
                              _selectedBook = key;
                              _loadHadiths(reset: true);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                const SizedBox(height: 8),
                TextField(
                  decoration: InputDecoration(
                    hintText: 'ابحث في آلاف الأحاديث (مثال: النية، الصلاة، الصبر)...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14)),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  onChanged: (v) {
                    _search = v;
                    _loadHadiths(reset: true);
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading && _hadiths.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: _hadiths.length + 1,
                    itemBuilder: (_, i) {
                      if (i == _hadiths.length) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: OutlinedButton(
                              onPressed: _loading ? null : () => _loadHadiths(),
                              child: Text(_loading
                                  ? 'جارٍ التحميل...'
                                  : 'عرض المزيد من الأحاديث'),
                            ),
                          ),
                        );
                      }
                      final h = _hadiths[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${h['book_name']} • رقم ${h['hadith_number']}',
                                      style: TextStyle(
                                          color: theme.primary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13),
                                    ),
                                  ),
                                  Chip(
                                    label: Text('${h['grade']}',
                                        style: const TextStyle(fontSize: 11)),
                                  ),
                                ],
                              ),
                              if ((h['section_name'] as String).isNotEmpty)
                                Text(h['section_name'] as String,
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: theme.textSecondary)),
                              const SizedBox(height: 10),
                              Text(
                                h['text_ar'] as String,
                                style: const TextStyle(fontSize: 16, height: 1.8),
                              ),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: () => AtharCardSheet.show(
                                    context,
                                    categoryLabel: '${h['book_name']}',
                                    mainText: h['text_ar'] as String,
                                    sourceText:
                                        '${h['book_name']} • حديث ${h['hadith_number']}',
                                  ),
                                  icon:
                                      const Icon(Icons.auto_awesome, size: 16),
                                  label: const Text('مشاركة بطاقة أثر'),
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
