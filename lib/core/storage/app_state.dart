import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_themes.dart';

class AppState extends ChangeNotifier {
  SharedPreferences? _prefs;

  AppThemeId _themeId = AppThemeId.nabawiEmerald;
  String _uiFontId = 'cairo';
  String _quranFontId = 'scheherazade';
  double _quranFontSize = 24.0;
  bool _isTafsirMode = false;

  String _wirdGoal = '5 صفحات';
  int _wirdCurrentPage = 1;
  int _wirdStreak = 0;
  bool _wirdDoneToday = false;

  int _dailyNotifCount = 12;
  int _quietStartHour = 22;
  int _quietEndHour = 6;

  int _hifzPoints = 0;
  int _recitedAyahs = 0;
  List<String> _unlockedBadges = ['بداية مباركة'];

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
  bool get isTafsirMode => _isTafsirMode;

  String get wirdGoal => _wirdGoal;
  int get wirdCurrentPage => _wirdCurrentPage;
  int get wirdStreak => _wirdStreak;
  bool get wirdDoneToday => _wirdDoneToday;

  int get dailyNotifCount => _dailyNotifCount;
  int get quietStartHour => _quietStartHour;
  int get quietEndHour => _quietEndHour;

  int get hifzPoints => _hifzPoints;
  int get recitedAyahs => _recitedAyahs;
  List<String> get unlockedBadges => List.unmodifiable(_unlockedBadges);

  Set<int> get readSeerahIds => Set.unmodifiable(_readSeerahIds);
  Set<int> get readSahabahIds => Set.unmodifiable(_readSahabahIds);

  int get tasbihCount => _tasbihCount;
  int get totalTasbihLifetime => _totalTasbihLifetime;
  String get selectedDhikr => _selectedDhikr;

  int adhkarRemaining(String key, int target) =>
      (target - (_adhkarProgress[key] ?? 0)).clamp(0, target);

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
    _quranFontId = _prefs?.getString('quranFontId') ?? 'scheherazade';
    _quranFontSize = _prefs?.getDouble('quranFontSize') ?? 24.0;
    _isTafsirMode = _prefs?.getBool('isTafsirMode') ?? false;

    _wirdGoal = _prefs?.getString('wirdGoal') ?? '5 صفحات';
    _wirdCurrentPage = _prefs?.getInt('wirdCurrentPage') ?? 1;
    _wirdStreak = _prefs?.getInt('wirdStreak') ?? 0;
    _wirdDoneToday = _prefs?.getBool('wirdDoneToday') ?? false;

    _dailyNotifCount = _prefs?.getInt('dailyNotifCount') ?? 12;
    _quietStartHour = _prefs?.getInt('quietStartHour') ?? 22;
    _quietEndHour = _prefs?.getInt('quietEndHour') ?? 6;

    _hifzPoints = _prefs?.getInt('hifzPoints') ?? 0;
    _recitedAyahs = _prefs?.getInt('recitedAyahs') ?? 0;
    _unlockedBadges =
        _prefs?.getStringList('unlockedBadges') ?? ['بداية مباركة'];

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

  void toggleTafsirMode(bool val) {
    _isTafsirMode = val;
    _prefs?.setBool('isTafsirMode', val);
    notifyListeners();
  }

  void setWirdGoal(String goal) {
    _wirdGoal = goal;
    _prefs?.setString('wirdGoal', goal);
    notifyListeners();
  }

  void setWirdBookmark(int page) {
    _wirdCurrentPage = page.clamp(1, 604);
    _prefs?.setInt('wirdCurrentPage', _wirdCurrentPage);
    notifyListeners();
  }

  void completeWirdToday() {
    if (!_wirdDoneToday) {
      _wirdDoneToday = true;
      _wirdStreak += 1;
      _hifzPoints += 25;
      if (_wirdStreak >= 7 && !_unlockedBadges.contains('أسبوع التزام')) {
        _unlockedBadges.add('أسبوع التزام');
      }
      _prefs?.setBool('wirdDoneToday', true);
      _prefs?.setInt('wirdStreak', _wirdStreak);
      _prefs?.setInt('hifzPoints', _hifzPoints);
      _prefs?.setStringList('unlockedBadges', _unlockedBadges);
      notifyListeners();
    }
  }

  void updateNotificationSettings({int? count, int? quietStart, int? quietEnd}) {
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
    notifyListeners();
  }

  void awardRecitationPoints(int points, {String? badge}) {
    _hifzPoints += points;
    _recitedAyahs += 1;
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
