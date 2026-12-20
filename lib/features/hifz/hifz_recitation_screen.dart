import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../../core/database/library_db.dart';
import '../../core/quran/arabic_matcher.dart';
import '../../core/storage/app_state.dart';
import '../../core/theme/app_themes.dart';

class HifzRecitationScreen extends StatefulWidget {
  final int? initialPage;
  const HifzRecitationScreen({super.key, this.initialPage});

  @override
  State<HifzRecitationScreen> createState() => _HifzRecitationScreenState();
}

class _HifzRecitationScreenState extends State<HifzRecitationScreen> {
  final SpeechToText _stt = SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool _pageMode = true; // true = صفحة كاملة (1-604), false = سورة/مقطع
  int _selectedPage = 1;
  List<Map<String, dynamic>> _surahs = [];
  int _selectedSurahId = 1;
  int _fromAyah = 1;
  int _toAyah = 7;
  int _maxAyahsInSurah = 7;

  List<Map<String, dynamic>> _ayahs = [];
  String _targetFullText = '';

  bool _sttReady = false;
  bool _userWantsListening = false;
  bool _talqinMode = true;
  bool _hideText = false;

  String _committedTranscript = '';
  String _liveChunk = '';
  String _statusMessage = 'اختر صفحة كاملة (1–604) أو مقطعاً ثم اضغط على الميكروفون';
  RecitationEvaluation? _evaluation;
  bool _rewarded = false;

  @override
  void initState() {
    super.initState();
    _selectedPage = (widget.initialPage ?? 1).clamp(1, 604);
    _initAll();
  }

  Future<void> _initAll() async {
    final surahs = await LibraryDb.instance.getSurahs();
    final available = await _stt.initialize(
      onStatus: (status) {
        if ((status == 'done' || status == 'notListening') &&
            _userWantsListening &&
            mounted) {
          _commitAndContinueListening();
        }
      },
      onError: (err) {
        if (mounted) {
          setState(() {
            _statusMessage = 'ملاحظة الميكروفون: ${err.errorMsg}';
          });
          if (_userWantsListening &&
              err.errorMsg != 'error_permission' &&
              err.errorMsg != 'error_no_match') {
            Future.delayed(const Duration(milliseconds: 400), () {
              if (_userWantsListening && mounted) _startListeningBurst();
            });
          } else if (_userWantsListening && err.errorMsg == 'error_no_match') {
            Future.delayed(const Duration(milliseconds: 300), () {
              if (_userWantsListening && mounted) _startListeningBurst();
            });
          }
        }
      },
    );
    await _tts.setLanguage('ar-SA');
    await _tts.setSpeechRate(0.42);
    if (mounted) {
      setState(() {
        _surahs = surahs;
        _sttReady = available;
      });
    }
    await _loadTargetAyahs();
  }

  Future<void> _loadTargetAyahs() async {
    List<Map<String, dynamic>> rows;
    if (_pageMode) {
      rows = await LibraryDb.instance.getAyahsByPage(_selectedPage);
    } else {
      rows = await LibraryDb.instance
          .getAyahRange(_selectedSurahId, _fromAyah, _toAyah);
    }
    final combined = rows.map((r) => r['text_uthmani'] as String).join(' ');
    if (mounted) {
      setState(() {
        _ayahs = rows;
        _targetFullText = combined;
        _committedTranscript = '';
        _liveChunk = '';
        _rewarded = false;
        _evaluation = ArabicQuranMatcher.evaluate(_targetFullText, '');
      });
    }
  }

  Future<void> _commitAndContinueListening() async {
    if (_liveChunk.trim().isNotEmpty) {
      _committedTranscript = '$_committedTranscript $_liveChunk'.trim();
      _liveChunk = '';
    }
    if (_userWantsListening && !(_evaluation?.isCompleted ?? false)) {
      await Future.delayed(const Duration(milliseconds: 220));
      if (_userWantsListening && mounted) {
        await _startListeningBurst();
      }
    }
  }

  Future<void> _startListeningBurst() async {
    await _stt.listen(
      localeId: 'ar_SA',
      listenOptions: SpeechListenOptions(
        listenMode: ListenMode.dictation,
        partialResults: true,
      ),
      onResult: (result) {
        if (!mounted) return;
        _liveChunk = result.recognizedWords;
        final combinedSpoken = '$_committedTranscript $_liveChunk'.trim();
        final eval =
            ArabicQuranMatcher.evaluate(_targetFullText, combinedSpoken);
        setState(() => _evaluation = eval);

        if (eval.isCompleted && !_rewarded) {
          _rewarded = true;
          _userWantsListening = false;
          _stt.stop();
          final pts = _pageMode ? 40 : (_ayahs.length * 10);
          AppScope.of(context)
              .awardRecitationPoints(pts, ayahsCount: _ayahs.length);
          setState(() {
            _statusMessage = 'ما شاء الله! أتممت التسميع بإتقان (+$pts نقطة)';
          });
        }
      },
    );
  }

  Future<void> _toggleMic() async {
    if (!_sttReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'تحقق من إذن الميكروفون وتفعيل خدمات Google Speech على الهاتف'),
        ),
      );
      return;
    }
    if (_userWantsListening) {
      setState(() {
        _userWantsListening = false;
        _statusMessage = 'تم إيقاف التسميع مؤقتاً (يمكنك الاستكمال من حيث توقفت)';
      });
      await _stt.stop();
      if (_liveChunk.trim().isNotEmpty) {
        _committedTranscript = '$_committedTranscript $_liveChunk'.trim();
        _liveChunk = '';
      }
      return;
    }
    setState(() {
      _userWantsListening = true;
      _statusMessage = 'جارٍ الاستماع المتواصل... اقرأ بطمأنينة';
    });
    await _startListeningBurst();
  }

  @override
  void dispose() {
    _userWantsListening = false;
    _stt.stop();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = state.currentTheme;
    final pct = ((_evaluation?.accuracy ?? 0) * 100).toStringAsFixed(0);

    return Scaffold(
      appBar: AppBar(title: const Text('التسميع الصوتي المتواصل')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // Mode switcher: Full Page vs Surah Range
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('تسميع صفحة كاملة')),
                  selected: _pageMode,
                  onSelected: (_) {
                    _pageMode = true;
                    _loadTargetAyahs();
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('سورة أو مقطع آيات')),
                  selected: !_pageMode,
                  onSelected: (_) {
                    _pageMode = false;
                    _loadTargetAyahs();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (_pageMode)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _selectedPage > 1
                          ? () {
                              _selectedPage--;
                              _loadTargetAyahs();
                            }
                          : null,
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text('صفحة $_selectedPage من 604 (${_ayahs.length} آية)',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          Slider(
                            value: _selectedPage.toDouble(),
                            min: 1,
                            max: 604,
                            divisions: 603,
                            activeColor: theme.primary,
                            onChanged: (v) {
                              setState(() => _selectedPage = v.round());
                            },
                            onChangeEnd: (_) => _loadTargetAyahs(),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _selectedPage < 604
                          ? () {
                              _selectedPage++;
                              _loadTargetAyahs();
                            }
                          : null,
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    DropdownButtonFormField<int>(
                      value: _selectedSurahId,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'اختر السورة'),
                      items: _surahs
                          .map((s) => DropdownMenuItem<int>(
                                value: s['id'] as int,
                                child: Text(
                                    '${s['id']}. ${s['name']} (${s['ayah_count']} آية)'),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v == null) return;
                        final s = _surahs.firstWhere((e) => e['id'] == v);
                        _selectedSurahId = v;
                        _maxAyahsInSurah = s['ayah_count'] as int;
                        _fromAyah = 1;
                        _toAyah = _maxAyahsInSurah.clamp(1, 15);
                        _loadTargetAyahs();
                      },
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            value: _fromAyah,
                            decoration: const InputDecoration(labelText: 'من آية'),
                            items: List.generate(
                              _maxAyahsInSurah,
                              (i) => DropdownMenuItem(
                                  value: i + 1, child: Text('${i + 1}')),
                            ),
                            onChanged: (v) {
                              if (v != null) {
                                _fromAyah = v;
                                if (_toAyah < _fromAyah) _toAyah = _fromAyah;
                                _loadTargetAyahs();
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            value: _toAyah,
                            decoration:
                                const InputDecoration(labelText: 'إلى آية'),
                            items: List.generate(
                              _maxAyahsInSurah,
                              (i) => DropdownMenuItem(
                                  value: i + 1, child: Text('${i + 1}')),
                            ),
                            onChanged: (v) {
                              if (v != null && v >= _fromAyah) {
                                _toAyah = v;
                                _loadTargetAyahs();
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              FilterChip(
                label: const Text('إخفاء النص (حفظ غيباً)'),
                selected: _hideText,
                onSelected: (v) => setState(() => _hideText = v),
              ),
              FilterChip(
                label: const Text('تفعيل التلقين الصوتي'),
                selected: _talqinMode,
                onSelected: (v) => setState(() => _talqinMode = v),
              ),
              Chip(label: Text('الإتقان: $pct%')),
            ],
          ),
          const SizedBox(height: 10),

          if (_evaluation != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 5,
                      runSpacing: 8,
                      textDirection: TextDirection.rtl,
                      children: _evaluation!.words.map((w) {
                        Color tc = theme.textPrimary;
                        Color bg = Colors.transparent;
                        if (w.status == WordMatchStatus.correct) {
                          tc = const Color(0xFF15803D);
                          bg = const Color(0xFFDCFCE7);
                        } else if (w.status == WordMatchStatus.incorrect) {
                          tc = const Color(0xFFB91C1C);
                          bg = const Color(0xFFFEE2E2);
                        } else if (_hideText) {
                          tc = Colors.transparent;
                          bg = theme.highlight;
                        }
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            w.originalWord,
                            style: AppThemes.quranTextStyle(
                              quranFontId: state.quranFontId,
                              fontSize: state.quranFontSize * 0.9,
                              color: tc,
                              height: 1.7,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const Divider(height: 22),
                    Text(_statusMessage,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: theme.primary, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FloatingActionButton.extended(
                          heroTag: 'reciteMic',
                          backgroundColor: _userWantsListening
                              ? Colors.redAccent
                              : theme.primary,
                          foregroundColor: Colors.white,
                          onPressed: _toggleMic,
                          icon: Icon(_userWantsListening
                              ? Icons.stop_rounded
                              : Icons.mic_rounded),
                          label: Text(_userWantsListening
                              ? 'إيقاف الميكروفون'
                              : 'ابدأ التسميع الآن'),
                        ),
                        const SizedBox(width: 10),
                        IconButton.filledTonal(
                          tooltip: 'لقّني الكلمة التالية',
                          onPressed: () {
                            final next = _evaluation?.nextExpectedWord;
                            if (next != null) _tts.speak(next);
                          },
                          icon: const Icon(Icons.volume_up_rounded),
                        ),
                        IconButton.outlined(
                          tooltip: 'إعادة التسميع من البداية',
                          onPressed: _loadTargetAyahs,
                          icon: const Icon(Icons.refresh_rounded),
                        ),
                      ],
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
