import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../core/storage/app_state.dart';

class KidsAcademyScreen extends StatefulWidget {
  const KidsAcademyScreen({super.key});

  @override
  State<KidsAcademyScreen> createState() => _KidsAcademyScreenState();
}

class _KidsAcademyScreenState extends State<KidsAcademyScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  final FlutterTts _tts = FlutterTts();

  static const _wuduSteps = [
    ('w1', '١. النية والتسمية', 'أَنْوِي الوُضوءَ وأَقولُ: بِسْمِ اللهِ', 'hands_water'),
    ('w2', '٢. غسل الكفين', 'أغسل كفّيّ ثلاثَ مراتٍ وأتأكدُ من بين الأصابع', 'hands'),
    ('w3', '٣. المضمضة', 'أُدخل الماء في فمي وأُحركه ثم أُخرجه 3 مرات', 'mouth'),
    ('w4', '٤. الاستنشاق', 'أستنشق الماء بأنفي برفقٍ ثم أستنثر 3 مرات', 'nose'),
    ('w5', '٥. غسل الوجه', 'أغسل وجهي كاملاً من منبت الشعر إلى الذقن 3 مرات', 'face'),
    ('w6', '٦. غسل اليدين للمرفقين', 'أغسل يدي اليمنى ثم اليسرى إلى المرفقين 3 مرات', 'arms'),
    ('w7', '٧. مسح الرأس والأذنين', 'أمسح رأسي بالماء مرةً واحدةً ثم أذنيّ', 'head'),
    ('w8', '٨. غسل الرجلين للكعبين', 'أغسل رجلي اليمنى ثم اليسرى إلى الكعبين 3 مرات', 'feet'),
    ('w9', '٩. دعاء بعد الوضوء', 'أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا اللهُ وَأَنَّ مُحَمَّدًا رَسُولُ اللهِ', 'star'),
  ];

  static const _prayerPoses = [
    ('p1', '١. استقبال القبلة والنية', 'أقفُ معتدلاً متجهاً للقبلة وأقول: اللهُ أكبر', 'takbir'),
    ('p2', '٢. القيام وقراءة الفاتحة', 'أضع يدي اليمنى على اليسرى على صدري وأقرأ الفاتحة وسورة قصيرة', 'qiyam'),
    ('p3', '٣. الركوع', 'أنحني مستوياً وأضع يديّ على ركبتيّ وأقول: سبحان ربي العظيم (3 مرات)', 'ruku'),
    ('p4', '٤. الرفع من الركوع', 'أعتدل واقفاً وأقول: سمع الله لمن حمده، ربنا ولك الحمد', 'itidal'),
    ('p5', '٥. السجود على الأعضاء السبعة', 'أسجد على الجبهة والأنف واليدين والركبتين والقدمين وأقول: سبحان ربي الأعلى (3 مرات)', 'sujud'),
    ('p6', '٦. الجلوس بين السجدتين', 'أجلس مطمئناً وأقول: ربِّ اغفر لي، ثم أسجد ثانيةً', 'jalsa'),
    ('p7', '٧. التشهد والتسليم', 'أقرأ التحيات والصلوات الإبراهيمية ثم أسلّم يميناً وشمالاً: السلام عليكم ورحمة الله', 'salam'),
  ];

  static const _letters = [
    'أ', 'ب', 'ت', 'ث', 'ج', 'ح', 'خ', 'د', 'ذ', 'ر', 'ز', 'س', 'ش', 'ص',
    'ض', 'ط', 'ظ', 'ع', 'غ', 'ف', 'ق', 'ك', 'ل', 'م', 'ن', 'هـ', 'و', 'ي'
  ];

  static const _morals = [
    ('m1', 'أركان الإسلام الخمسة', 'الشهادتان • إقامة الصلاة • إيتاء الزكاة • صوم رمضان • حج البيت', Color(0xFF0E7490)),
    ('m2', 'أركان الإيمان الستة', 'الإيمان بالله وملائكته وكتبه ورسله واليوم الآخر والقدر خيره وشره', Color(0xFF15803D)),
    ('m3', 'آداب الطعام والشراب', 'أغسل يديّ وأقول: بسم الله، وآكل بيميني ومما يليني، وأحمد الله إذا فرغت', Color(0xFFB45309)),
    ('m4', 'بر الوالدين والصدق', 'أسمع كلام أبي وأمي، ولا أكذب أبداً لأن الصدق يهدي إلى البر والجنة', Color(0xFF7C3AED)),
  ];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
    _tts.setLanguage('ar-SA');
    _tts.setSpeechRate(0.42);
  }

  Future<void> _speak(String text) async {
    await _tts.stop();
    await _tts.speak(text);
  }

  @override
  void dispose() {
    _tab.dispose();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = state.currentTheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('أكاديمية الأطفال'),
            const SizedBox(width: 8),
            Chip(label: Text('⭐ ${state.kidsStars}')),
          ],
        ),
        bottom: TabBar(
          controller: _tab,
          isScrollable: true,
          indicatorColor: theme.goldAccent,
          labelColor: theme.primary,
          tabs: const [
            Tab(icon: Icon(Icons.water_drop_rounded), text: 'الوضوء بالرسوم'),
            Tab(icon: Icon(Icons.accessibility_new_rounded), text: 'الصلاة بالرسوم'),
            Tab(icon: Icon(Icons.abc_rounded), text: 'القراءة والحروف'),
            Tab(icon: Icon(Icons.favorite_rounded), text: 'أركان الدين والآداب'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          // Tab 1: Wudu Illustrated
          ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: _wuduSteps.length,
            itemBuilder: (_, i) {
              final (id, title, desc, iconType) = _wuduSteps[i];
              final done = state.completedKidsLessons.contains(id);
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F2FE),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                              color: const Color(0xFF0284C7), width: 1.5),
                        ),
                        child: CustomPaint(
                          painter: _WuduIllustrationPainter(iconType),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: theme.primary)),
                            const SizedBox(height: 4),
                            Text(desc, style: const TextStyle(height: 1.5)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                FilledButton.tonalIcon(
                                  onPressed: () => _speak('$title. $desc'),
                                  icon: const Icon(Icons.volume_up_rounded,
                                      size: 18),
                                  label: const Text('اسمع'),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  onPressed: () =>
                                      state.completeKidsLesson(id),
                                  icon: Icon(
                                    done
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                    color: Colors.amber,
                                    size: 28,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Tab 2: Prayer Poses Illustrated
          ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: _prayerPoses.length,
            itemBuilder: (_, i) {
              final (id, title, desc, pose) = _prayerPoses[i];
              final done = state.completedKidsLessons.contains(id);
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 90,
                        height: 98,
                        decoration: BoxDecoration(
                          color: theme.highlight,
                          borderRadius: BorderRadius.circular(18),
                          border:
                              Border.all(color: theme.goldAccent, width: 1.5),
                        ),
                        child: CustomPaint(
                          painter: _PrayerPosePainter(pose, theme.primary),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: theme.primary)),
                            const SizedBox(height: 4),
                            Text(desc, style: const TextStyle(height: 1.5)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                FilledButton.tonalIcon(
                                  onPressed: () => _speak('$title. $desc'),
                                  icon: const Icon(Icons.volume_up_rounded,
                                      size: 18),
                                  label: const Text('اسمع الذكر'),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      state.completeKidsLesson(id),
                                  icon: Icon(
                                    done
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                    color: Colors.amber,
                                    size: 28,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Tab 3: Reading & Arabic Alphabet
          ListView(
            padding: const EdgeInsets.all(14),
            children: [
              const Text('اضغط على أي حرف لتسمع نطقه الصحيح:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: _letters.length,
                itemBuilder: (_, i) {
                  final l = _letters[i];
                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      _speak(l);
                      state.completeKidsLesson('let_$i');
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.primaries[i % Colors.primaries.length]
                            .withAlpha(35),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: Colors.primaries[i % Colors.primaries.length]
                                .withAlpha(130)),
                      ),
                      child: Center(
                        child: Text(l,
                            style: const TextStyle(
                                fontSize: 28, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  title: const Text('تعلّم نطق الحركات: بَ • بِ • بُ'),
                  subtitle: const Text('الفتحة تفتح الفم • الكسرة تنزل • الضمة تضم الشفتين'),
                  trailing: const Icon(Icons.volume_up_rounded),
                  onTap: () => _speak('بَ، بِ، بُ. تَ، تِ، تُ.'),
                ),
              ),
            ],
          ),

          // Tab 4: Pillars & Morals
          ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: _morals.length,
            itemBuilder: (_, i) {
              final (id, title, body, color) = _morals[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: color,
                    child: const Icon(Icons.auto_stories_rounded,
                        color: Colors.white),
                  ),
                  title: Text(title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(body, style: const TextStyle(height: 1.6)),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.volume_up_rounded),
                    onPressed: () {
                      _speak('$title. $body');
                      state.completeKidsLesson(id);
                    },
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

class _WuduIllustrationPainter extends CustomPainter {
  final String type;
  _WuduIllustrationPainter(this.type);

  @override
  void paint(Canvas canvas, Size size) {
    final waterPaint = Paint()
      ..color = const Color(0xFF0284C7)
      ..style = PaintingStyle.fill;
    final linePaint = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final cx = size.width / 2;
    final cy = size.height / 2;

    // Water drops on top
    canvas.drawCircle(Offset(cx - 14, 14), 3.5, waterPaint);
    canvas.drawCircle(Offset(cx + 14, 16), 3.5, waterPaint);

    if (type == 'face' || type == 'mouth' || type == 'nose' || type == 'head') {
      canvas.drawCircle(Offset(cx, cy + 4), 22, linePaint);
      canvas.drawCircle(Offset(cx - 7, cy - 2), 2.2, linePaint);
      canvas.drawCircle(Offset(cx + 7, cy - 2), 2.2, linePaint);
      if (type == 'mouth') {
        canvas.drawArc(Rect.fromCenter(center: Offset(cx, cy + 8), width: 14, height: 8), 0, 3.14, false, linePaint);
      } else if (type == 'head') {
        canvas.drawArc(Rect.fromCenter(center: Offset(cx, cy - 10), width: 38, height: 22), 3.14, 3.14, false, waterPaint);
      }
    } else if (type == 'feet') {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - 20, cy - 14, 12, 34), const Radius.circular(6)), linePaint);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx + 6, cy - 14, 12, 34), const Radius.circular(6)), linePaint);
    } else if (type == 'star') {
      canvas.drawCircle(Offset(cx, cy + 4), 18, Paint()..color = Colors.amber);
    } else {
      // Hands / Arms
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - 20, cy - 6, 15, 28), const Radius.circular(7)), linePaint);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx + 5, cy - 6, 15, 28), const Radius.circular(7)), linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _WuduIllustrationPainter old) => old.type != type;
}

class _PrayerPosePainter extends CustomPainter {
  final String pose;
  final Color color;
  _PrayerPosePainter(this.pose, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final floorPaint = Paint()
      ..color = const Color(0xFFC59636)
      ..strokeWidth = 3;

    final cx = size.width / 2;
    final floorY = size.height - 14;
    canvas.drawLine(Offset(12, floorY), Offset(size.width - 12, floorY), floorPaint);

    if (pose == 'takbir' || pose == 'qiyam' || pose == 'itidal') {
      canvas.drawCircle(Offset(cx, 24), 8, p); // Head
      canvas.drawLine(Offset(cx, 32), Offset(cx, 62), p); // Torso
      canvas.drawLine(Offset(cx, 62), Offset(cx - 8, floorY), p); // Leg L
      canvas.drawLine(Offset(cx, 62), Offset(cx + 8, floorY), p); // Leg R
      if (pose == 'takbir') {
        canvas.drawLine(Offset(cx, 40), Offset(cx - 16, 26), p);
        canvas.drawLine(Offset(cx, 40), Offset(cx + 16, 26), p);
      } else if (pose == 'qiyam') {
        canvas.drawLine(Offset(cx - 10, 46), Offset(cx + 10, 46), p);
      } else {
        canvas.drawLine(Offset(cx, 38), Offset(cx - 12, 56), p);
        canvas.drawLine(Offset(cx, 38), Offset(cx + 12, 56), p);
      }
    } else if (pose == 'ruku') {
      canvas.drawCircle(Offset(cx - 18, 42), 7, p); // Head bent 90 deg
      canvas.drawLine(Offset(cx - 10, 44), Offset(cx + 14, 44), p); // Flat back
      canvas.drawLine(Offset(cx + 14, 44), Offset(cx + 14, floorY), p); // Legs
      canvas.drawLine(Offset(cx - 4, 44), Offset(cx + 12, 62), p); // Hands to knees
    } else if (pose == 'sujud') {
      canvas.drawCircle(Offset(cx - 22, floorY - 7), 7, p); // Forehead on ground
      canvas.drawLine(Offset(cx - 15, floorY - 10), Offset(cx + 10, floorY - 22), p); // Back sloped
      canvas.drawLine(Offset(cx + 10, floorY - 22), Offset(cx + 22, floorY - 4), p); // Knees
      canvas.drawLine(Offset(cx + 22, floorY - 4), Offset(cx + 30, floorY - 10), p); // Feet
    } else {
      // Jalsa / Salam sitting
      canvas.drawCircle(Offset(cx, 36), 8, p);
      canvas.drawLine(Offset(cx, 44), Offset(cx, 68), p);
      canvas.drawLine(Offset(cx, 68), Offset(cx - 18, floorY - 4), p);
      canvas.drawLine(Offset(cx - 18, floorY - 4), Offset(cx + 14, floorY - 4), p);
    }
  }

  @override
  bool shouldRepaint(covariant _PrayerPosePainter old) => old.pose != pose;
}
