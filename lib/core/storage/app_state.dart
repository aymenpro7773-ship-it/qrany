import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_themes.dart';

class AppState extends ChangeNotifier {
  SharedPreferences? _prefs;

  // Theme & Fonts
  AppThemeId _themeId = AppThemeId.nabawiEmerald;
  String _uiFontId = 'cairo';
  String _quranFontId = 'scheherazade';
  double _quranFontSize = 24.0;
  bool _isTafsirMode = false;

  // Wird (الورد اليومي)
  String _wirdGoal = '5 صفحات';
  int _wirdCurrentPage = 1;
  int _wirdStreak = 3;
  bool _wirdDoneToday = false;

  // Notifications
  int _dailyNotifCount = 12;
  int _quietStartHour = 22;
  int _quietEndHour = 6;

  // Hifz & Gamification
  int _hifzPoints = 120;
  int _recitedAyahs = 14;
  List<String> _unlockedBadges = ['بداية مباركة'];

  // Seerah & Sahabah
  final Set<String> _readSeerahIds = {};
  final Set<String> _readSahabahIds = {};

  // Tasbih & Adhkar
  int _tasbihCount = 0;
  int _totalTasbihLifetime = 33;
  String _selectedDhikr = 'سبحان الله وبحمده';
  final Map<String, int> _adhkarCounts = {};

  // Getters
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

  Set<String> get readSeerahIds => Set.unmodifiable(_readSeerahIds);
  Set<String> get readSahabahIds => Set.unmodifiable(_readSahabahIds);

  int get tasbihCount => _tasbihCount;
  int get totalTasbihLifetime => _totalTasbihLifetime;
  String get selectedDhikr => _selectedDhikr;
  int adhkarRemaining(String id, int target) =>
      (target - (_adhkarCounts[id] ?? 0)).clamp(0, target);

  String get userLevelTitle {
    if (_hifzPoints >= 500) return 'حافظ متقن';
    if (_hifzPoints >= 250) return 'مرابط في التلاوة';
    if (_hifzPoints >= 100) return 'طالب تدبر';
    return 'مبتدئ مبارك';
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final themeIndex = _prefs?.getInt('themeId') ?? 0;
    if (themeIndex >= 0 && themeIndex < AppThemeId.values.length) {
      _themeId = AppThemeId.values[themeIndex];
    }
    _uiFontId = _prefs?.getString('uiFontId') ?? 'cairo';
    _quranFontId = _prefs?.getString('quranFontId') ?? 'scheherazade';
    _quranFontSize = _prefs?.getDouble('quranFontSize') ?? 24.0;
    _isTafsirMode = _prefs?.getBool('isTafsirMode') ?? false;

    _wirdGoal = _prefs?.getString('wirdGoal') ?? '5 صفحات';
    _wirdCurrentPage = _prefs?.getInt('wirdCurrentPage') ?? 1;
    _wirdStreak = _prefs?.getInt('wirdStreak') ?? 3;
    _wirdDoneToday = _prefs?.getBool('wirdDoneToday') ?? false;

    _dailyNotifCount = _prefs?.getInt('dailyNotifCount') ?? 12;
    _quietStartHour = _prefs?.getInt('quietStartHour') ?? 22;
    _quietEndHour = _prefs?.getInt('quietEndHour') ?? 6;

    _hifzPoints = _prefs?.getInt('hifzPoints') ?? 120;
    _recitedAyahs = _prefs?.getInt('recitedAyahs') ?? 14;
    _unlockedBadges =
        _prefs?.getStringList('unlockedBadges') ?? ['بداية مباركة'];

    _readSeerahIds.addAll(_prefs?.getStringList('readSeerahIds') ?? []);
    _readSahabahIds.addAll(_prefs?.getStringList('readSahabahIds') ?? []);

    _tasbihCount = _prefs?.getInt('tasbihCount') ?? 0;
    _totalTasbihLifetime = _prefs?.getInt('totalTasbihLifetime') ?? 33;
    _selectedDhikr = _prefs?.getString('selectedDhikr') ?? 'سبحان الله وبحمده';
    notifyListeners();
  }

  void setTheme(AppThemeId id) {
    _themeId = id;
    _prefs?.setInt('themeId', id.index);
    notifyListeners();
  }

  void setUiFont(String fontId) {
    _uiFontId = fontId;
    _prefs?.setString('uiFontId', fontId);
    notifyListeners();
  }

  void setQuranFont(String fontId) {
    _quranFontId = fontId;
    _prefs?.setString('quranFontId', fontId);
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
      _prefs?.setStringList('unlockedBadges', _unlockedBadges);
    }
    if (_recitedAyahs >= 20 && !_unlockedBadges.contains('حافظ مثابر')) {
      _unlockedBadges.add('حافظ مثابر');
      _prefs?.setStringList('unlockedBadges', _unlockedBadges);
    }
    _prefs?.setInt('hifzPoints', _hifzPoints);
    _prefs?.setInt('recitedAyahs', _recitedAyahs);
    notifyListeners();
  }

  void toggleSeerahRead(String id) {
    if (_readSeerahIds.contains(id)) {
      _readSeerahIds.remove(id);
    } else {
      _readSeerahIds.add(id);
      _hifzPoints += 10;
    }
    _prefs?.setStringList('readSeerahIds', _readSeerahIds.toList());
    _prefs?.setInt('hifzPoints', _hifzPoints);
    notifyListeners();
  }

  void toggleSahabahRead(String id) {
    if (_readSahabahIds.contains(id)) {
      _readSahabahIds.remove(id);
    } else {
      _readSahabahIds.add(id);
      _hifzPoints += 10;
    }
    _prefs?.setStringList('readSahabahIds', _readSahabahIds.toList());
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

  void decrementAdhkar(String id, int target) {
    final current = _adhkarCounts[id] ?? 0;
    if (current < target) {
      _adhkarCounts[id] = current + 1;
      notifyListeners();
    }
  }

  void resetAllAdhkar() {
    _adhkarCounts.clear();
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in context');
    return scope!.notifier!;
  }
}
