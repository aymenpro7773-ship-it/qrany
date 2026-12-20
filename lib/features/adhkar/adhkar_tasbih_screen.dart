import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/database/library_db.dart';
import '../../core/storage/app_state.dart';

class AdhkarTasbihScreen extends StatefulWidget {
  const AdhkarTasbihScreen({super.key});

  @override
  State<AdhkarTasbihScreen> createState() => _AdhkarTasbihScreenState();
}

class _AdhkarTasbihScreenState extends State<AdhkarTasbihScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  List<String> _categories = [];
  String? _selectedCat;
  List<Map<String, dynamic>> _adhkar = [];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _loadCats();
  }

  Future<void> _loadCats() async {
    final cats = await LibraryDb.instance.getAdhkarCategories();
    if (cats.isNotEmpty) {
      final rows = await LibraryDb.instance.getAdhkarByCategory(cats.first);
      if (mounted) {
        setState(() {
          _categories = cats;
          _selectedCat = cats.first;
          _adhkar = rows;
        });
      }
    }
  }

  Future<void> _selectCategory(String cat) async {
    final rows = await LibraryDb.instance.getAdhkarByCategory(cat);
    if (mounted) {
      setState(() {
        _selectedCat = cat;
        _adhkar = rows;
      });
    }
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
        title: const Text('حصن المسلم والسبحة'),
        bottom: TabBar(
          controller: _tab,
          indicatorColor: theme.goldAccent,
          labelColor: theme.primary,
          tabs: const [
            Tab(icon: Icon(Icons.wb_sunny_rounded), text: 'حصن المسلم الكامل'),
            Tab(icon: Icon(Icons.fingerprint_rounded), text: 'السبحة الإلكترونية'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          Column(
            children: [
              if (_categories.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: DropdownButtonFormField<String>(
                    value: _selectedCat,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'أبواب الأذكار (${_categories.length} باباً)',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    items: _categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) _selectCategory(v);
                    },
                  ),
                ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  itemCount: _adhkar.length,
                  itemBuilder: (_, i) {
                    final d = _adhkar[i];
                    final target = d['repeat_count'] as int;
                    final key = '${d['id']}';
                    final rem = state.adhkarRemaining(key, target);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () {
                          HapticFeedback.lightImpact();
                          state.decrementAdhkar(key, target);
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(d['text_ar'] as String,
                                  style: const TextStyle(
                                      fontSize: 16, height: 1.8)),
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Chip(
                                  label: Text(rem == 0
                                      ? 'أُنجز ✓'
                                      : 'المتبقي: $rem / $target'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Wrap(
                  spacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    'سبحان الله وبحمده',
                    'أستغفر الله العظيم',
                    'لا حول ولا قوة إلا بالله',
                    'اللهم صلِّ على محمد ﷺ',
                  ]
                      .map((z) => ChoiceChip(
                            label: Text(z),
                            selected: state.selectedDhikr == z,
                            onSelected: (_) => state.setSelectedDhikr(z),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 30),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    state.incrementTasbih();
                  },
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                          colors: [theme.primary, theme.secondary]),
                      boxShadow: [
                        BoxShadow(
                            color: theme.primary.withAlpha(80), blurRadius: 20)
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('${state.tasbihCount}',
                            style: const TextStyle(
                                fontSize: 52,
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
                        const Text('اضغط للتسبيح',
                            style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text('إجمالي تسبيحاتك: ${state.totalTasbihLifetime}'),
                TextButton.icon(
                  onPressed: state.resetTasbih,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('تصفير العداد'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
