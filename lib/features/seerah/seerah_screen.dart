import 'package:flutter/material.dart';
import '../../core/database/library_db.dart';
import '../../core/storage/app_state.dart';

class SeerahScreen extends StatefulWidget {
  const SeerahScreen({super.key});

  @override
  State<SeerahScreen> createState() => _SeerahScreenState();
}

class _SeerahScreenState extends State<SeerahScreen> {
  List<Map<String, dynamic>> _stations = [];

  @override
  void initState() {
    super.initState();
    LibraryDb.instance.getSeerahStations().then((r) {
      if (mounted) setState(() => _stations = r);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = state.currentTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('السيرة النبوية (خط زمني)')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _stations.length,
        itemBuilder: (_, i) {
          final s = _stations[i];
          final id = s['id'] as int;
          final isRead = state.readSeerahIds.contains(id);
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Chip(label: Text('${s['phase']} • ${s['year_label']}')),
                      IconButton(
                        onPressed: () => state.toggleSeerahRead(id),
                        icon: Icon(
                          isRead
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: isRead ? theme.primary : theme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Text(s['title'] as String,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(s['summary'] as String,
                      style: const TextStyle(height: 1.7)),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.highlight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('العبرة اليومية: ${s['daily_lesson']}',
                        style: TextStyle(
                            color: theme.primary, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
