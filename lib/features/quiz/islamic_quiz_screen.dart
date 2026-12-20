import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/database/library_db.dart';
import '../../core/storage/app_state.dart';

class _QuizQuestion {
  final String category;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const _QuizQuestion({
    required this.category,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

class IslamicQuizScreen extends StatefulWidget {
  const IslamicQuizScreen({super.key});

  @override
  State<IslamicQuizScreen> createState() => _IslamicQuizScreenState();
}

class _IslamicQuizScreenState extends State<IslamicQuizScreen> {
  List<_QuizQuestion> _questions = [];
  int _idx = 0;
  int _score = 0;
  int? _picked;
  bool _isDailyMode = true;
  bool _loading = false;
  bool _finished = false;

  static const List<_QuizQuestion> _fiqhAndAqeedahBank = [
    _QuizQuestion(category: 'الفقه والوضوء', question: 'ما عدد فروض الوضوء المذكورة في آية المائدة؟', options: ['4 فروض', '6 فروض', '8 فروض', '3 فروض'], correctIndex: 0, explanation: 'غسل الوجه، واليدين إلى المرفقين، ومسح الرأس، وغسل الرجلين إلى الكعبين.'),
    _QuizQuestion(category: 'الفقه والصلاة', question: 'أي صلاة تُسمى الصلاة الوسطى في القول الراجح؟', options: ['الفجر', 'الظهر', 'العصر', 'المغرب'], correctIndex: 2, explanation: 'ثبت في صحيح مسلم أنها صلاة العصر.'),
    _QuizQuestion(category: 'الفقه والزكاة', question: 'ما مقدار زكاة المال إذا بلغ النصاب وحال عليه الحول؟', options: ['1%', '2.5%', '5%', '10%'], correctIndex: 1, explanation: 'ربع العشر، أي ما يعادل 2.5% من المال المدخر.'),
    _QuizQuestion(category: 'السيرة النبوية', question: 'في أي عام هجري وقعت غزوة بدر الكبرى؟', options: ['السنة 1 هـ', 'السنة 2 هـ', 'السنة 3 هـ', 'السنة 5 هـ'], correctIndex: 1, explanation: 'وقعت غزوة بدر الكبرى في رمضان من السنة الثانية للهجرة.'),
    _QuizQuestion(category: 'القرآن الكريم', question: 'ما أطول سورة في القرآن الكريم؟', options: ['آل عمران', 'النساء', 'البقرة', 'الأعراف'], correctIndex: 2, explanation: 'سورة البقرة وعدد آياتها 286 آية.'),
    _QuizQuestion(category: 'القرآن الكريم', question: 'ما السورة التي تبدأ بدون بسملة؟', options: ['الأنفال', 'التوبة', 'الحشر', 'الفتح'], correctIndex: 1, explanation: 'سورة التوبة (براءة) هي السورة الوحيدة التي لم تبدأ بالبسملة.'),
    _QuizQuestion(category: 'القرآن الكريم', question: 'كم عدد أجزاء القرآن الكريم؟', options: ['20 جزءاً', '30 جزءاً', '40 جزءاً', '60 جزءاً'], correctIndex: 1, explanation: 'يتكون المصحف من 30 جزءاً و60 حزباً و604 صفحات.'),
    _QuizQuestion(category: 'الصحابة', question: 'من هو الصحابي الملقب بـ «أمين هذه الأمة»؟', options: ['أبو عبيدة بن الجراح', 'سعد بن معاذ', 'معاذ بن جبل', 'خالد بن الوليد'], correctIndex: 0, explanation: 'قال النبي ﷺ: لكل أمة أمين وأمين هذه الأمة أبو عبيدة بن الجراح.'),
    _QuizQuestion(category: 'الصحابة', question: 'من أول سفير في الإسلام أرسله النبي ﷺ إلى المدينة؟', options: ['جعفر بن أبي طالب', 'مصعب بن عمير', 'بلال بن رباح', 'زيد بن حارثة'], correctIndex: 1, explanation: 'أرسل النبي ﷺ مصعب بن عمير بعد بيعة العقبة الأولى لتعليم أهل المدينة القرآن.'),
    _QuizQuestion(category: 'الفقه والصيام', question: 'ما حكم من أكل أو شرب ناسياً وهو صائم؟', options: ['يفسد صومه ويقضي', 'صومه صحيح ولا قضاء عليه', 'عليه كفارة', 'يصوم يومين'], correctIndex: 1, explanation: 'قال ﷺ: من نسي وهو صائم فأكل أو شرب فليتم صومه فإنما أطعمه الله وسقاه.'),
    _QuizQuestion(category: 'الأنبياء', question: 'من هو النبي الذي سُخر له الريح والجن والطير؟', options: ['داود عليه السلام', 'سليمان عليه السلام', 'يوسف عليه السلام', 'إبراهيم عليه السلام'], correctIndex: 1, explanation: 'وهب الله نبيه سليمان ملكاً عظيماً وسخر له الريح والطير والجن.'),
    _QuizQuestion(category: 'العقيدة', question: 'كم عدد أركان الإيمان؟', options: ['4 أركان', '5 أركان', '6 أركان', '7 أركان'], correctIndex: 2, explanation: 'الإيمان بالله وملائكته وكتبه ورسله واليوم الآخر والقدر خيره وشره.'),
  ];

  @override
  void initState() {
    super.initState();
    _generateQuiz(daily: true, count: 15);
  }

  Future<void> _generateQuiz({required bool daily, required int count}) async {
    setState(() {
      _loading = true;
      _isDailyMode = daily;
      _idx = 0;
      _score = 0;
      _picked = null;
      _finished = false;
    });

    final now = DateTime.now();
    final seed = daily
        ? (now.year * 10000 + now.month * 100 + now.day)
        : DateTime.now().millisecondsSinceEpoch;
    final rng = Random(seed);

    final db = await LibraryDb.instance.database;
    final surahs = await LibraryDb.instance.getSurahs();
    final names = await LibraryDb.instance.getNamesOfAllah();
    final prophets = await LibraryDb.instance.getProphetsList();
    final ayahsSample = await db.rawQuery('''
      SELECT a.text_uthmani, a.ayah_number, a.surah_id, s.name AS surah_name
      FROM ayahs a
      JOIN surahs s ON s.id = a.surah_id
      WHERE LENGTH(a.text_clean) BETWEEN 25 AND 110
    ''');

    final pool = <_QuizQuestion>[..._fiqhAndAqeedahBank];

    // 1. Dynamic Quran Surah Identification Questions (up to 600+ combinations!)
    if (ayahsSample.isNotEmpty && surahs.length >= 10) {
      final shuffledAyahs = List<Map<String, dynamic>>.from(ayahsSample)
        ..shuffle(rng);
      for (final a in shuffledAyahs.take(12)) {
        final correctName = a['surah_name'] as String;
        final distractors = <String>[];
        while (distractors.length < 3) {
          final cand = surahs[rng.nextInt(surahs.length)]['name'] as String;
          if (cand != correctName && !distractors.contains(cand)) {
            distractors.add(cand);
          }
        }
        final opts = [correctName, ...distractors]..shuffle(rng);
        pool.add(_QuizQuestion(
          category: 'القرآن الكريم',
          question: 'في أي سورة وردت هذه الآية الكريمة؟\n«${a['text_uthmani']}»',
          options: opts,
          correctIndex: opts.indexOf(correctName),
          explanation: 'وردت في $correctName • الآية رقم ${a['ayah_number']}.',
        ));
      }
    }

    // 2. Dynamic Surah Ayah-Count Questions (114 questions)
    if (surahs.length >= 10) {
      final sList = List<Map<String, dynamic>>.from(surahs)..shuffle(rng);
      for (final s in sList.take(5)) {
        final correct = '${s['ayah_count']} آية';
        final base = s['ayah_count'] as int;
        final opts = <String>{correct};
        while (opts.length < 4) {
          final delta = (rng.nextInt(15) + 1) * (rng.nextBool() ? 1 : -1);
          final val = (base + delta).clamp(3, 286);
          opts.add('$val آية');
        }
        final optList = opts.toList()..shuffle(rng);
        pool.add(_QuizQuestion(
          category: 'علوم القرآن',
          question: 'كم عدد آيات ${s['name']}؟',
          options: optList,
          correctIndex: optList.indexOf(correct),
          explanation: '${s['name']} هي سورة ${s['revelation_type']} وعدد آياتها $correct.',
        ));
      }
    }

    // 3. Dynamic 99 Names of Allah Questions (99 questions)
    if (names.length >= 10) {
      final nList = List<Map<String, dynamic>>.from(names)..shuffle(rng);
      for (final n in nList.take(5)) {
        final meaning = (n['meaning_ar'] as String).trim();
        if (meaning.isEmpty) continue;
        final correctName = n['name_ar'] as String;
        final distractors = <String>[];
        while (distractors.length < 3) {
          final cand = names[rng.nextInt(names.length)]['name_ar'] as String;
          if (cand != correctName && !distractors.contains(cand)) {
            distractors.add(cand);
          }
        }
        final opts = [correctName, ...distractors]..shuffle(rng);
        pool.add(_QuizQuestion(
          category: 'أسماء الله الحسنى',
          question: 'ما الاسم الذي معناه: «$meaning»؟',
          options: opts,
          correctIndex: opts.indexOf(correctName),
          explanation: 'اسم الله «$correctName» معناه: $meaning.',
        ));
      }
    }

    // 4. Prophets order questions
    if (prophets.length >= 5) {
      final p = prophets[rng.nextInt(prophets.length)];
      final correct = p['prophet_name'] as String;
      final opts = <String>{correct};
      while (opts.length < 4) {
        opts.add(prophets[rng.nextInt(prophets.length)]['prophet_name'] as String);
      }
      final optList = opts.toList()..shuffle(rng);
      pool.add(_QuizQuestion(
        category: 'قصص الأنبياء',
        question: 'نبي الله رقم ${p['prophet_order']} في ترتيب موسوعة الأنبياء المذكورة هو:',
        options: optList,
        correctIndex: optList.indexOf(correct),
        explanation: 'ترتيبه في التسلسل المعتمد: $correct.',
      ));
    }

    pool.shuffle(rng);
    if (mounted) {
      setState(() {
        _questions = pool.take(count).toList();
        _loading = false;
      });
    }
  }

  void _pickAnswer(int idx) {
    if (_picked != null) return;
    setState(() {
      _picked = idx;
      if (idx == _questions[_idx].correctIndex) _score++;
    });
  }

  void _next(AppState state) {
    if (_idx < _questions.length - 1) {
      setState(() {
        _idx++;
        _picked = null;
      });
    } else {
      state.recordQuizResult(_score, _questions.length, isDaily: _isDailyMode);
      setState(() => _finished = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = state.currentTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('موسوعة الـ 1,000 سؤال الديني')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _finished
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.emoji_events_rounded,
                                size: 64, color: theme.goldAccent),
                            const SizedBox(height: 12),
                            Text('نتيجتك: $_score من ${_questions.length}',
                                style: const TextStyle(
                                    fontSize: 22, fontWeight: FontWeight.bold)),
                            Text('أُضيف لرصيدك +${_score * 5} نقطة إيمانية!',
                                style: TextStyle(color: theme.primary)),
                            const SizedBox(height: 18),
                            ElevatedButton.icon(
                              onPressed: () =>
                                  _generateQuiz(daily: false, count: 20),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.primary,
                                  foregroundColor: Colors.white),
                              icon: const Icon(Icons.replay_rounded),
                              label: const Text('جولة جديدة من بنك الـ 1000 سؤال'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('تحدي اليوم المتجدد')),
                            selected: _isDailyMode,
                            onSelected: (_) =>
                                _generateQuiz(daily: true, count: 15),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('بنك الـ 1000 سؤال')),
                            selected: !_isDailyMode,
                            onSelected: (_) =>
                                _generateQuiz(daily: false, count: 25),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: (_idx + 1) / _questions.length,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Chip(label: Text(_questions[_idx].category)),
                                Text('سؤال ${_idx + 1} / ${_questions.length}'),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(_questions[_idx].question,
                                style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    height: 1.6)),
                            const SizedBox(height: 14),
                            ...List.generate(4, (i) {
                              final q = _questions[_idx];
                              Color? tileColor;
                              if (_picked != null) {
                                if (i == q.correctIndex) {
                                  tileColor = const Color(0xFFDCFCE7);
                                } else if (i == _picked) {
                                  tileColor = const Color(0xFFFEE2E2);
                                }
                              }
                              return Card(
                                color: tileColor,
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  title: Text(q.options[i]),
                                  onTap: () => _pickAnswer(i),
                                ),
                              );
                            }),
                            if (_picked != null) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: theme.highlight,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                    '💡 ${_questions[_idx].explanation}',
                                    style: const TextStyle(height: 1.6)),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: () => _next(state),
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: theme.primary,
                                    foregroundColor: Colors.white),
                                child: Text(_idx < _questions.length - 1
                                    ? 'السؤال التالي'
                                    : 'عرض النتيجة النهائية'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
