import 'package:flutter/material.dart';
import 'core/notifications/notification_service.dart';
import 'core/storage/app_state.dart';
import 'core/theme/app_themes.dart';
import 'features/home/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  await appState.init();
  await NotificationService.instance.init();
  runApp(AyatSuperApp(appState: appState));
}

class AyatSuperApp extends StatelessWidget {
  final AppState appState;
  const AyatSuperApp({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: appState,
      child: AnimatedBuilder(
        animation: appState,
        builder: (context, _) {
          return MaterialApp(
            title: 'آيات',
            debugShowCheckedModeBanner: false,
            theme: AppThemes.toMaterialTheme(
              appState.currentTheme,
              appState.uiFontId,
            ),
            builder: (context, child) => Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            ),
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
