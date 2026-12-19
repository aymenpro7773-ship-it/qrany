import 'package:flutter/material.dart';
import '../../core/storage/app_state.dart';
import '../../core/theme/app_themes.dart';
import '../../data/islamic_data.dart';
import '../../widgets/athar_card_sheet.dart';

class AyatNotificationsScreen extends StatelessWidget {
  const AyatNotificationsScreen({super.key});

  void _openTadabburFlow(
      BuildContext context, AyatNotificationItem item, AppState state) {
    final theme = state.currentTheme;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        maxChildSize: 0.94,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.textSecondary.withAlpha(80),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _TadabburStepCard(
              stepNumber: '١',
              title: 'الآية الكريمة',
              accent: theme.goldAccent,
              child: Column(
                children: [
                  Text(
                    item.ayah,
                    textAlign: TextAlign.center,
                    style: AppThemes.quranTextStyle(
                      quranFontId: state.quranFontId,
                      fontSize: 23,
                      color: theme.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(item.reference,
                      style: TextStyle(color: theme.textSecondary)),
                ],
              ),
            ),
            _TadabburStepCard(
              stepNumber: '٢',
              title: 'القصة التشبيهية',
              accent: theme.primary,
              child: Text(item.story,
                  style: const TextStyle(fontSize: 15, height: 1.7)),
            ),
            _TadabburStepCard(
              stepNumber: '٣',
              title: 'التفسير الميسّر',
              accent: theme.secondary,
              child: Text(item.tafsir,
                  style: const TextStyle(fontSize: 15, height: 1.7)),
            ),
            _TadabburStepCard(
              stepNumber: '٤',
              title: 'درّة من أقوال العلماء',
              accent: theme.goldAccent,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('«${item.scholarQuote}»',
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          height: 1.6)),
                  const SizedBox(height: 6),
                  Text('—
