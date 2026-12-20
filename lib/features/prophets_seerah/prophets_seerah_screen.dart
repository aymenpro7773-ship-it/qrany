import 'package:flutter/material.dart';
import '../../core/database/library_db.dart';
import '../../core/storage/app_state.dart';
import '../../widgets/athar_card_sheet.dart';

class ProphetsSeerahScreen extends StatefulWidget {
  const ProphetsSeerahScreen({super.key});

  @override
  State<ProphetsSeerahScreen> createState() => _ProphetsSeerahScreenState();
}

class _ProphetsSeerahScreenState extends State<ProphetsSeerahScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  List<Map<String, dynamic>> _prophets = [];
  List<Map<String, dynamic>> _seerah = [];
  List<Map<String, dynamic>> _sahabah = [];
  List<Map<String, dynamic>> _names = [];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
    _load();
  }

  Future<void> _load() async {
    final p = await LibraryDb.instance.getProphetsList();
    final sr = await LibraryDb.instance.getSeerahStations();
    final sh = await LibraryDb.instance.getSahabahStories();
    final nm = await LibraryDb.instance.getNamesOfAllah();
    if (mounted) {
      setState(() {
        _prophets = p;
        _seerah = sr;
        _sahabah = sh;
        _names = nm;
      });
    }
  }

  void _openProphetBook(String prophetId, String name) async {
    final chapters = await LibraryDb.instance.getProphetChapters(prophetId);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text('قصة $name')),
          body: chapters.isEmpty
              ? const Center(child: Text('جارٍ تحميل الفصول...'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: chapters.length,
                  itemBuilder: (_, i) {
                    final ch = chapters[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'الفصل ${ch['chapter_num']}: ${ch['chapter_title']}',
                              style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: AppScope.of(context).currentTheme.primary),
                            ),
                            const Divider(height: 18),
                            Text('${ch['content_ar']}',
                                style: const TextStyle(
                                    fontSize: 16, height: 1.85)),
                            if ('${ch['lessons_ar']}'.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppScope.of(context)
                                      .currentTheme
                                      .highlight,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text('الدروس والعبر:\n${ch['lessons_ar']}',
                                    style: const TextStyle(height: 1.7)),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = state.currentTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('موسوعة الأنبياء والسيرة والأسماء'),
        bottom: TabBar(
          controller: _tab,
          isScrollable: true,
          indicatorColor: theme.goldAccent,
          labelColor: theme.primary,
          tabs: [
            Tab(text: 'قصص الأنبياء (${_prophets.length})'),
            Tab(text: 'السيرة (${_seerah.length})'),
            const Tab(text: 'الصحابة'),
            Tab(text: 'أسماء الله (${_names.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          // 1. 25 Full Prophet Books
          ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: _prophets.length,
            itemBuilder: (_, i) {
              final p = _prophets[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: theme.primary,
                    foregroundColor: Colors.white,
                    child: Text('${p['prophet_order']}'),
                  ),
                  title: Text('${p['prophet_name']}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${p['chapter_count']} فصول مطوّلة كاملة'),
                  trailing: const Icon(Icons.menu_book_rounded),
                  onTap: () => _openProphetBook(
                      p['prophet_id'] as String, p['prophet_name'] as String),
                ),
              );
            },
          ),

          // 2. Seerah 30 stations
          ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: _seerah.length,
            itemBuilder: (_, i) {
              final s = _seerah[i];
              final id = s['id'] as int;
              final read = state.readSeerahIds.contains(id);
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
                          Chip(label: Text('${s['phase']} • ${s['year_label']}')),
                          IconButton(
                            onPressed: () => state.toggleSeerahRead(id),
                            icon: Icon(
                              read
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: read ? theme.primary : theme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Text('${s['title']}',
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text('${s['summary']}',
                          style: const TextStyle(height: 1.7)),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: theme.highlight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text('العبرة: ${s['daily_lesson']}',
                            style: TextStyle(
                                color: theme.primary,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // 3. Sahabah
          ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: _sahabah.length,
            itemBuilder: (_, i) {
              final s = _sahabah[i];
              final id = s['id'] as int;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Chip(label: Text('${s['category']}')),
                      const SizedBox(height: 6),
                      Text('${s['name']}',
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: theme.primary)),
                      Text('${s['title']}',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text('${s['story']}', style: const TextStyle(height: 1.7)),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text('${s['takeaway']}',
                                style: TextStyle(
                                    color: theme.goldAccent,
                                    fontWeight: FontWeight.bold)),
                          ),
                          IconButton(
                            onPressed: () => AtharCardSheet.show(
                              context,
                              categoryLabel: '${s['name']}',
                              mainText: '${s['story']}',
                              sourceText: '${s['takeaway']}',
                            ),
                            icon: const Icon(Icons.auto_awesome),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // 4. 99 Names of Allah
          GridView.builder(
            padding: const EdgeInsets.all(14),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.25,
            ),
            itemCount: _names.length,
            itemBuilder: (_, i) {
              final n = _names[i];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('${n['name_ar']}',
                          style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                              color: theme.primary)),
                      const SizedBox(height: 6),
                      Text(
                        '${n['meaning_ar']}',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 11.5, color: theme.textSecondary),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
