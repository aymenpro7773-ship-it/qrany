import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../../core/database/library_db.dart';
import '../../core/quran/arabic_matcher.dart';
import '../../core/storage/app_state.dart';
import '../../core/theme/app_themes.dart';

class HifzRecitationScreen extends StatefulWidget {
  const HifzRecitationScreen({super.key});

  @override
  State<HifzRecitationScreen> createState() => _HifzRecitationScreenState();
}

class _HifzRecitationScreenState extends State<HifzRecitationScreen> {
  final SpeechToText _stt = SpeechToText();
  final FlutterTts _tts = FlutterTts();

  List<Map<String, dynamic>> _surahs = [];
  List<Map<String, dynamic>> _ayahs = [];
  int _selectedSurahId = 1;
  int _selectedAyahIdx = 0;

  bool _sttReady = false;
  bool _isListening = false;
  bool _talqinMode = true;
  bool _hideAyah = false;
  String _spokenText = '';
  String _statusMessage = 'اضغط على الميكروفون وابدأ التلاوة بصوت واضح';
  RecitationEvaluation? _evaluation;
  bool _rewardedCurrent = false;

  @override
  void initState() {
    super.initState();
    _initAudioAndData();
  }

  Future<void> _initAudioAndData() async {
    final surahs = await LibraryDb.instance.getSurahs();
    final ayahs = await LibraryDb.instance.getAyahsBySurah(_selectedSurahId);
    final available = await _stt.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (mounted) setState(() => _isListening = false);
        }
      },
      onError: (err) {
        if (mounted) {
          setState(() {
            _isListening = false;
            _statusMessage = 'تنبيه الصوت: ${err.errorMsg}';
          });
        }
      },
    );
    await _tts.setLanguage('ar-SA');
    await _tts.setSpeechRate(0.42);

    if (mounted) {
      setState(() {
        _surahs = surahs;
        _ayahs = ayahs;
        _sttReady = available;
        _resetEvaluation();
      });
    }
  }

  Future<void> _changeSurah(int surahId) async {
    final ayahs = await LibraryDb.instance.getAyahsBySurah(surahId);
    setState(() {
      _selectedSurahId = surahId;
      _selectedAyahIdx = 0;
      _ayahs = ayahs;
      _resetEvaluation();
    });
  }

  void _resetEvaluation() {
    _spokenText = '';
    _rewardedCurrent = false;
    if (_ayahs.isNotEmpty) {
      final text = _ayahs[_selectedAyahIdx]['text_uthmani'] as String;
      _evaluation = ArabicQuranMatcher.evaluate(text, '');
    }
  }

  Future<void> _toggleListening(AppState state) async {
    if (!_sttReady) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('خدمة التعرف الصوتي غير مفعلة أو إذن الميكروفون مرفوض')));
      return;
    }
    if (_isListening) {
      await _stt.stop();
      setState(() => _isListening = false);
      return;
    }
    setState(() {
      _isListening = true;
      _spokenText = '';
      _statusMessage = 'جارٍ الاستماع لتلاوتك...';
    });

    await _stt.listen(
      localeId: 'ar_SA',
      listenOptions: SpeechListenOptions(
        listenMode: ListenMode.dictation,
        partialResults: true,
      ),
      onResult: (result) {
        if (_ayahs.isEmpty) return;
        final target = _ayahs[_selectedAyahIdx]['text_uthmani'] as String;
        final eval = ArabicQuranMatcher.evaluate(target, result.recognizedWords);

        setState(() {
          _spokenText = result.recognizedWords;
          _evaluation = eval;
        });

        if (eval.isCompleted && !_rewardedCurrent) {
          _rewardedCurrent = true;
          state.awardRecitationPoints(15);
          _stt.stop();
          setState(() {
            _isListening = false;
            _statusMessage = 'أحسنت! تلاوة متقنة (+15 نقطة)';
          });
        } else if (result.finalResult && _talqinMode && !eval.isCompleted) {
          final hint = eval.nextExpectedWord;
          if (hint != null) {
            _tts.speak(hint);
            setState(() => _statusMessage = 'التلقين الصوتي للكلمة التالية: $hint');
          }
        }
      },
    );
  }

  @override
  void dispose() {
    _stt.stop();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = state.currentTheme;
    final currentAyah = _ayahs.isNotEmpty ? _ayahs[_selectedAyahIdx] : null;

    return Scaffold(
      appBar: AppBar(title: const Text('التسميع والتلقين الصوتي')),
      body: _surahs.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  color: theme.highlight,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.stars_rounded,
                                color: theme.goldAccent, size: 30),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${state.hifzPoints} نقطة',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16)),
                                Text(state.userLevelTitle,
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: theme.textSecondary)),
                              ],
                            ),
                          ],
                        ),
                        Chip(label: Text('${state.recitedAyahs} آية مُسمّعة')),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<int>(
                        value: _selectedSurahId,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'السورة (114 سورة)',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                        ),
                        items: _surahs
                            .map((s) => DropdownMenuItem<int>(
                                  value: s['id'] as int,
                                  child: Text('${s['id']}. ${s['name']}'),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) _changeSurah(v);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: _selectedAyahIdx,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'الآية',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                        ),
                        items: List.generate(
                          _ayahs.length,
                          (i) => DropdownMenuItem<int>(
                            value: i,
                            child: Text('آية ${_ayahs[i]['ayah_number']}'),
                          ),
                        ),
                        onChanged: (v) {
                          if (v != null) {
                            setState(() {
                              _selectedAyahIdx = v;
                              _resetEvaluation();
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('وضع التلقين الصوتي'),
                      selected: _talqinMode,
                      onSelected: (v) => setState(() => _talqinMode = v),
                    ),
                    FilterChip(
                      label: const Text('إخفاء نص الآية (اختبار)'),
                      selected: _hideAyah,
                      onSelected: (v) => setState(() => _hideAyah = v),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (currentAyah != null && _evaluation != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 6,
                            runSpacing: 8,
                            textDirection: TextDirection.rtl,
                            children: _evaluation!.words.map((w) {
                              Color textColor = theme.textPrimary;
                              Color bgColor = Colors.transparent;
                              if (w.status == WordMatchStatus.correct) {
                                textColor = const Color(0xFF15803D);
                                bgColor = const Color(0xFFDCFCE7);
                              } else if (w.status == WordMatchStatus.incorrect) {
                                textColor = const Color(0xFFB91C1C);
                                bgColor = const Color(0xFFFEE2E2);
                              } else if (_hideAyah) {
                                textColor = Colors.transparent;
                                bgColor = theme.highlight;
                              }
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: bgColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  w.originalWord,
                                  style: AppThemes.quranTextStyle(
                                    quranFontId: state.quranFontId,
                                    fontSize: state.quranFontSize,
                                    color: textColor,
                                    height: 1.7,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const Divider(height: 24),
                          Text(_statusMessage,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: theme.primary,
                                  fontWeight: FontWeight.bold)),
                          if (_spokenText.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text('ما التقطه الميكروفون: $_spokenText',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 13, color: theme.textSecondary)),
                          ],
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              FloatingActionButton.extended(
                                heroTag: 'micBtn',
                                backgroundColor: _isListening
                                    ? Colors.redAccent
                                    : theme.primary,
                                foregroundColor: Colors.white,
                                onPressed: () => _toggleListening(state),
                                icon: Icon(_isListening
                                    ? Icons.stop_rounded
                                    : Icons.mic_rounded),
                                label: Text(_isListening
                                    ? 'إيقاف الاستماع'
                                    : 'ابدأ التسميع الصوتي'),
                              ),
                              const SizedBox(width: 10),
                              IconButton.filledTonal(
                                tooltip: 'لقّني الكلمة التالية صوتياً',
                                onPressed: () {
                                  final next = _evaluation?.nextExpectedWord;
                                  if (next != null) _tts.speak(next);
                                },
                                icon: const Icon(Icons.volume_up_rounded),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      onPressed: _selectedAyahIdx > 0
                          ? () => setState(() {
                                _selectedAyahIdx--;
                                _resetEvaluation();
                              })
                          : null,
                      icon: const Icon(Icons.arrow_back_ios_rounded, size: 16),
                      label: const Text('الآية السابقة'),
                    ),
                    TextButton.icon(
                      onPressed: _selectedAyahIdx < _ayahs.length - 1
                          ? () => setState(() {
                                _selectedAyahIdx++;
                                _resetEvaluation();
                              })
                          : null,
                      icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                      label: const Text('الآية التالية'),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
