import 'package:flutter/material.dart';
import '../../core/storage/app_state.dart';
import '../../core/theme/app_themes.dart';

class AppearanceSettingsScreen extends StatelessWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = state.currentTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('المظاهر والسمات والخطوط')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('اختر المظهر (5 سمات متكاملة)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...AppThemes.presets.map((p) {
            final selected = p.id == state.themeId;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: p.primary,
                  child: Icon(
                    p.brightness == Brightness.dark
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    color: p.goldAccent,
                  ),
                ),
                title: Text(p.nameAr,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(p.subtitleAr),
                trailing: selected
                    ? Icon(Icons.check_circle_rounded, color: theme.primary)
                    : null,
                onTap: () => state.setTheme(p.id),
              ),
            );
          }),
          const SizedBox(height: 16),
          const Text('خط المصحف والآيات (5 خطوط)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...AppThemes.fonts.map((f) => RadioListTile<String>(
                value: f.id,
                groupValue: state.quranFontId,
                activeColor: theme.primary,
                title: Text(f.nameAr,
                    style: AppThemes.buildTextStyle(
                        fontId: f.id, fontSize: 18, fontWeight: FontWeight.bold)),
                subtitle: Text(f.descriptionAr),
                onChanged: (v) {
                  if (v != null) state.setQuranFont(v);
                },
              )),
          const SizedBox(height: 12),
          const Text('خط القوائم والواجهات',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ...AppThemes.fonts.map((f) => RadioListTile<String>(
                value: f.id,
                groupValue: state.uiFontId,
                activeColor: theme.primary,
                title: Text(f.nameAr),
                onChanged: (v) {
                  if (v != null) state.setUiFont(v);
                },
              )),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('حجم خط القرآن: ${state.quranFontSize.round()}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  Slider(
                    value: state.quranFontSize,
                    min: 18,
                    max: 38,
                    divisions: 20,
                    activeColor: theme.primary,
                    onChanged: state.setQuranFontSize,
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
