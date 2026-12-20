import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_themes.dart';

class AppState extends ChangeNotifier {
  SharedPreferences? _prefs;

  AppThemeId _themeId = AppThemeId.nabawiEmerald;
  String _uiFontId = 'cairo';
  String _quranFontId = 'uthmani';
  double _quranFontSize = 25.0;
  bool _isMushafPageMode = true;

  // Daily Wird
  int _wirdPagesPerDay = 5;
  int _wirdCurrentPage = 1;
  int _wirdStreak = 0;
  String _lastWirdDate = '';
  int _lastReadSurahId = 1;

  // Advanced Notifications
  int _dailyNotifCount = 12;
  int _quietStartHour = 22;
  int _quietEndHour = 6;
  String _notifStyle = 'tadabbur'; // compact | tadabbur | full
  String _notifDeliveryMode = 'sound'; // sound | silent | popup
  List<String> _notifCategories = [
    'الرحمة والأمل',
    'القصص والعبر',
    'الرزق والبركة',
    'السكينة والطمأنينة',
  ];

  // Hifz & Gamification
  int _hifzPoints = 0;
  int _recitedAyahs = 0;
  List<String> _unlockedBadges = ['بداية مباركة'];

  // Quiz & Kids
  int _quizTotalAnswered = 0;
  int _quizTotalCorrect = 0;
  String _lastDailyQuizDate = '';
  int _dailyQuizBest = 0;
  int _kidsStars = 0;
  final Set<String> _completedKidsLessons = {};

  final Set<int> _readSeerahIds = {};
  final Set<int> _readSahabahIds = {};

  int _tasbihCount = 0;
  int _totalTasbihLifetime = 0;
  String _selectedDhikr = 'سبحان الله وبحمده';
  final Map<String, int> _adhkarProgress = {};

  AppThemeId get themeId => _themeId;
  AppThemePreset get currentTheme => AppThemes.byId(_themeId);
  String get uiFontId => _uiFontId;
  String get quranFontId => _quranFontId;
  double get quranFontSize => _quranFontSize;
  bool get isMushafPageMode => _isMushafPageMode;

  int get wirdPagesPerDay => _wirdPagesPerDay;
  int get wirdCurrentPage => _wirdCurrentPage;
  int get wirdEndPageToday =>
      (_wirdCurrentPage + _wirdPagesPerDay - 1).clamp(1, 604);
  int get wirdStreak => _wirdStreak;
  int get lastReadSurahId => _lastReadSurahId;
  bool get wirdDoneToday => _lastWirdDate == _todayKey();
  double get khatmahProgress => (_wirdCurrentPage / 604).clamp(0.0, 1.0);

  int get dailyNotifCount => _dailyNotifCount;
  int get quietStartHour => _quietStartHour;
  int get quietEndHour => _quietEndHour;
  String get notifStyle => _notifStyle;
  String get notifDeliveryMode => _notifDeliveryMode;
  List<String> get notifCategories => List.unmodifiable(_notifCategories);

  int get hifzPoints => _hifzPoints;
  int get recitedAyahs => _recitedAyahs;
  List<String> get unlockedBadges => List.unmodifiable(_unlockedBadges);

  int get quizTotalAnswered => _quizTotalAnswered;
  int get quizTotalCorrect => _quizTotalCorrect;
  bool get dailyQuizDoneToday => _lastDailyQuizDate == _todayKey();
  int get dailyQuizBest => _dailyQuizBest;

  int get kidsStars => _kidsStars;
  Set<String> get completedKidsLessons => Set.unmodifiable(_completedKidsLessons);

  Set<int> get readSeerahIds => Set.unmodifiable(_readSeerahIds);
  Set<int> get readSahabahIds => Set.unmodifiable(_readSahabahIds);

  int get tasbihCount => _tasbihCount;
  int get totalTasbihLifetime => _totalTasbihLifetime;
  String get selectedDhikr => _selectedDhikr;

  int adhkarRemaining(String key, int target) =>
      (target - (_adhkarProgress[key] ?? 0)).clamp(0, target);

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  String get userLevelTitle {
    if (_hifzPoints >= 1000) return 'حافظ متقن';
    if (_hifzPoints >= 400) return 'مرابط في التلاوة';
    if (_hifzPoints >= 150) return 'طالب تدبّر';
    return 'مبتدئ مبارك';
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final tIdx = _prefs?.getInt('themeId') ?? 0;
    if (tIdx >= 0 && tIdx < AppThemeId.values.length) {
      _themeId = AppThemeId.values[tIdx];
    }
    _uiFontId = _prefs?.getString('uiFontId') ?? 'cairo';
    _quranFontId = _prefs?.getString('quranFontId') ?? 'uthmani';
    _quranFontSize = _prefs?.getDouble('quranFontSize') ?? 25.0;
    _isMushafPageMode = _prefs?.getBool('isMushafPageMode') ?? true;

    _wirdPagesPerDay = _prefs?.getInt('wirdPagesPerDay') ?? 5;
    _wirdCurrentPage = (_prefs?.getInt('wirdCurrentPage') ?? 1).clamp(1, 604);
    _wirdStreak = _prefs?.getInt('wirdStreak') ?? 0;
    _lastWirdDate = _prefs?.getString('lastWirdDate') ?? '';
    _lastReadSurahId = _prefs?.getInt('lastReadSurahId') ?? 1;

    _dailyNotifCount = _prefs?.getInt('dailyNotifCount') ?? 12;
    _quietStartHour = _prefs?.getInt('quietStartHour') ?? 22;
    _quietEndHour = _prefs?.getInt('quietEndHour') ?? 6;
    _notifStyle = _prefs?.getString('notifStyle') ?? 'tadabbur';
    _notifDeliveryMode = _prefs?.getString('notifDeliveryMode') ?? 'sound';
    _notifCategories = _prefs?.getStringList('notifCategories') ??
        [
          'الرحمة والأمل',
          'القصص والعبر',
          'الرزق والبركة',
          'السكينة والطمأنينة',
        ];

    _hifzPoints = _prefs?.getInt('hifzPoints') ?? 0;
    _recitedAyahs = _prefs?.getInt('recitedAyahs') ?? 0;
    _unlockedBadges =
        _prefs?.getStringList('unlockedBadges') ?? ['بداية مباركة'];

    _quizTotalAnswered = _prefs?.getInt('quizTotalAnswered') ?? 0;
    _quizTotalCorrect = _prefs?.getInt('quizTotalCorrect') ?? 0;
    _lastDailyQuizDate = _prefs?.getString('lastDailyQuizDate') ?? '';
    _dailyQuizBest = _prefs?.getInt('dailyQuizBest') ?? 0;

    _kidsStars = _prefs?.getInt('kidsStars') ?? 0;
    _completedKidsLessons
        .addAll(_prefs?.getStringList('completedKidsLessons') ?? []);

    _readSeerahIds.addAll(
        (_prefs?.getStringList('readSeerahIds') ?? []).map(int.parse));
    _readSahabahIds.addAll(
        (_prefs?.getStringList('readSahabahIds') ?? []).map(int.parse));

    _tasbihCount = _prefs?.getInt('tasbihCount') ?? 0;
    _totalTasbihLifetime = _prefs?.getInt('totalTasbihLifetime') ?? 0;
    _selectedDhikr = _prefs?.getString('selectedDhikr') ?? 'سبحان الله وبحمده';
    notifyListeners();
  }

  void setTheme(AppThemeId id) {
    _themeId = id;
    _prefs?.setInt('themeId', id.index);
    notifyListeners();
  }

  void setUiFont(String id) {
    _uiFontId = id;
    _prefs?.setString('uiFontId', id);
    notifyListeners();
  }

  void setQuranFont(String id) {
    _quranFontId = id;
    _prefs?.setString('quranFontId', id);
    notifyListeners();
  }

  void setQuranFontSize(double size) {
    _quranFontSize = size.clamp(18.0, 38.0);
    _prefs?.setDouble('quranFontSize', _quranFontSize);
    notifyListeners();
  }

  void toggleMushafPageMode(bool val) {
    _isMushafPageMode = val;
    _prefs?.setBool('isMushafPageMode', val);
    notifyListeners();
  }

  void setWirdPagesPerDay(int pages) {
    _wirdPagesPerDay = pages.clamp(1, 30);
    _prefs?.setInt('wirdPagesPerDay', _wirdPagesPerDay);
    notifyListeners();
  }

  void setWirdBookmark(int page, {int? surahId}) {
    _wirdCurrentPage = page.clamp(1, 604);
    _prefs?.setInt('wirdCurrentPage', _wirdCurrentPage);
    if (surahId != null) {
      _lastReadSurahId = surahId;
      _prefs?.setInt('lastReadSurahId', surahId);
    }
    notifyListeners();
  }

  void completeWirdToday() {
    final today = _todayKey();
    if (_lastWirdDate != today) {
      _lastWirdDate = today;
      _wirdStreak += 1;
      _hifzPoints += 30;
      final nextStart = _wirdCurrentPage + _wirdPagesPerDay;
      _wirdCurrentPage = nextStart > 604 ? 1 : nextStart;
      if (_wirdStreak >= 7 && !_unlockedBadges.contains('أسبوع التزام')) {
        _unlockedBadges.add('أسبوع التزام');
      }
      _prefs?.setString('lastWirdDate', today);
      _prefs?.setInt('wirdStreak', _wirdStreak);
      _prefs?.setInt('wirdCurrentPage', _wirdCurrentPage);
      _prefs?.setInt('hifzPoints', _hifzPoints);
      _prefs?.setStringList('unlockedBadges', _unlockedBadges);
      notifyListeners();
    }
  }

  void updateNotificationSettings({
    int? count,
    int? quietStart,
    int? quietEnd,
    String? style,
    String? deliveryMode,
  }) {
    if (count != null) {
      _dailyNotifCount = count.clamp(5, 50);
      _prefs?.setInt('dailyNotifCount', _dailyNotifCount);
    }
    if (quietStart != null) {
      _quietStartHour = quietStart;
      _prefs?.setInt('quietStartHour', quietStart);
    }
    if (quietEnd != null) {
      _quietEndHour = quietEnd;
      _prefs?.setInt('quietEndHour', quietEnd);
    }
    if (style != null) {
      _notifStyle = style;
      _prefs?.setString('notifStyle', style);
    }
    if (deliveryMode != null) {
      _notifDeliveryMode = deliveryMode;
      _prefs?.setString('notifDeliveryMode', deliveryMode);
    }
    notifyListeners();
  }

  void toggleNotifCategory(String category) {
    if (_notifCategories.contains(category)) {
      if (_notifCategories.length > 1) {
        _notifCategories.remove(category);
      }
    } else {
      _notifCategories.add(category);
    }
    _prefs?.setStringList('notifCategories', _notifCategories);
    notifyListeners();
  }

  void recordQuizResult(int correct, int total, {bool isDaily = false}) {
    _quizTotalAnswered += total;
    _quizTotalCorrect += correct;
    _hifzPoints += correct * 5;
    if (isDaily) {
      _lastDailyQuizDate = _todayKey();
      if (correct > _dailyQuizBest) _dailyQuizBest = correct;
      _prefs?.setString('lastDailyQuizDate', _lastDailyQuizDate);
      _prefs?.setInt('dailyQuizBest', _dailyQuizBest);
    }
    if (_quizTotalCorrect >= 100 && !_unlockedBadges.contains('موسوعة العلم')) {
      _unlockedBadges.add('موسوعة العلم');
      _prefs?.setStringList('unlockedBadges', _unlockedBadges);
    }
    _prefs?.setInt('quizTotalAnswered', _quizTotalAnswered);
    _prefs?.setInt('quizTotalCorrect', _quizTotalCorrect);
    _prefs?.setInt('hifzPoints', _hifzPoints);
    notifyListeners();
  }

  void completeKidsLesson(String lessonId) {
    if (_completedKidsLessons.add(lessonId)) {
      _kidsStars += 1;
      _prefs?.setInt('kidsStars', _kidsStars);
      _prefs?.setStringList(
          'completedKidsLessons', _completedKidsLessons.toList());
      notifyListeners();
    }
  }

  void awardRecitationPoints(int points, {int ayahsCount = 1, String? badge}) {
    _hifzPoints += points;
    _recitedAyahs += ayahsCount;
    if (badge != null && !_unlockedBadges.contains(badge)) {
      _unlockedBadges.add(badge);
    }
    if (_recitedAyahs >= 10 && !_unlockedBadges.contains('تلاوة متقنة')) {
      _unlockedBadges.add('تلاوة متقنة');
    }
    if (_recitedAyahs >= 50 && !_unlockedBadges.contains('حافظ مثابر')) {
      _unlockedBadges.add('حافظ مثابر');
    }
    _prefs?.setInt('hifzPoints', _hifzPoints);
    _prefs?.setInt('recitedAyahs', _recitedAyahs);
    _prefs?.setStringList('unlockedBadges', _unlockedBadges);
    notifyListeners();
  }

  void toggleSeerahRead(int id) {
    if (_readSeerahIds.contains(id)) {
      _readSeerahIds.remove(id);
    } else {
      _readSeerahIds.add(id);
      _hifzPoints += 10;
    }
    _prefs?.setStringList(
        'readSeerahIds', _readSeerahIds.map((e) => e.toString()).toList());
    _prefs?.setInt('hifzPoints', _hifzPoints);
    notifyListeners();
  }

  void toggleSahabahRead(int id) {
    if (_readSahabahIds.contains(id)) {
      _readSahabahIds.remove(id);
    } else {
      _readSahabahIds.add(id);
      _hifzPoints += 10;
    }
    _prefs?.setStringList(
        'readSahabahIds', _readSahabahIds.map((e) => e.toString()).toList());
    _prefs?.setInt('hifzPoints', _hifzPoints);
    notifyListeners();
  }

  void incrementTasbih() {
    _tasbihCount += 1;
    _totalTasbihLifetime += 1;
    _prefs?.setInt('tasbihCount', _tasbihCount);
    _prefs?.setInt('totalTasbihLifetime', _totalTasbihLifetime);
    notifyListeners();
  }

  void resetTasbih() {
    _tasbihCount = 0;
    _prefs?.setInt('tasbihCount', 0);
    notifyListeners();
  }

  void setSelectedDhikr(String dhikr) {
    _selectedDhikr = dhikr;
    _tasbihCount = 0;
    _prefs?.setString('selectedDhikr', dhikr);
    _prefs?.setInt('tasbihCount', 0);
    notifyListeners();
  }

  void decrementAdhkar(String key, int target) {
    final current = _adhkarProgress[key] ?? 0;
    if (current < target) {
      _adhkarProgress[key] = current + 1;
      notifyListeners();
    }
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found');
    return scope!.notifier!;
  }
}
