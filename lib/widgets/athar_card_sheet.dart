import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../core/storage/app_state.dart';
import '../core/theme/app_themes.dart';

class AtharCardSheet extends StatefulWidget {
  final String categoryLabel;
  final String mainText;
  final String sourceText;

  const AtharCardSheet({
    super.key,
    required this.categoryLabel,
    required this.mainText,
    required this.sourceText,
  });

  static Future<void> show(
    BuildContext context, {
    required String categoryLabel,
    required String mainText,
    required String sourceText,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AtharCardSheet(
        categoryLabel: categoryLabel,
        mainText: mainText,
        sourceText: sourceText,
      ),
    );
  }

  @override
  State<AtharCardSheet> createState() => _AtharCardSheetState();
}

class _AtharCardSheetState extends State<AtharCardSheet> {
  final GlobalKey _cardKey = GlobalKey();
  bool _isSharing = false;
  int _styleIndex = 0;

  Future<void> _shareAsImage() async {
    setState(() => _isSharing = true);
    try {
      final boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary != null) {
        final image = await boundary.toImage(pixelRatio: 3.0);
        final byteData =
            await image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData != null) {
          final bytes = byteData.buffer.asUint8List();
          final dir = await getTemporaryDirectory();
          final file = File(
              '${dir.path}/athar_${DateTime.now().millisecondsSinceEpoch}.png');
          await file.writeAsBytes(bytes);
          await Share.shareXFiles(
            [XFile(file.path)],
            text: '${widget.mainText}\n— ${widget.sourceText}\nعبر تطبيق آيات',
          );
          if (mounted) setState(() => _isSharing = false);
          return;
        }
      }
      await Share.share(
          '${widget.mainText}\n— ${widget.sourceText}\nعبر تطبيق آيات');
    } catch (_) {
      await Share.share(
          '${widget.mainText}\n— ${widget.sourceText}\nعبر تطبيق آيات');
    }
    if (mounted) setState(() => _isSharing = false);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = state.currentTheme;

    final gradients = [
      [const Color(0xFF0E4D40), const Color(0xFF06251F)],
      [const Color(0xFF282019), const Color(0xFF14100C)],
      [const Color(0xFF1B2347), const Color(0xFF0D1126)],
      [const Color(0xFF6B4226), const Color(0xFF3E2412)],
    ];
    final activeGradient = gradients[_styleIndex % gradients.length];

    return Container(
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: theme.textSecondary.withAlpha(80),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'بطاقة «أثر» للمشاركة (مقاس ستوري)',
              style: AppThemes.buildTextStyle(
                fontId: state.uiFontId,
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: theme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: List.generate(gradients.length, (i) {
                return GestureDetector(
                  onTap: () => setState(() => _styleIndex = i),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: gradients[i]),
                      border: Border.all(
                        color: _styleIndex == i
                            ? theme.goldAccent
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            RepaintBoundary(
              key: _cardKey,
              child: Container(
                width: 300,
                height: 420,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: activeGradient,
                  ),
                  border: Border.all(
                    color: const Color(0xFFD8AF56).withAlpha(180),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD8AF56).withAlpha(40),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: const Color(0xFFD8AF56).withAlpha(130)),
                      ),
                      child: Text(
                        widget.categoryLabel,
                        style: AppThemes.buildTextStyle(
                          fontId: state.uiFontId,
                          fontSize: 12,
                          color: const Color(0xFFF3D58D),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      widget.mainText,
                      textAlign: TextAlign.center,
                      style: AppThemes.quranTextStyle(
                        quranFontId: state.quranFontId,
                        fontSize: 21,
                        color: Colors.white,
                        height: 1.85,
                      ),
                    ),
                    Column(
                      children: [
                        Text(
                          widget.sourceText,
                          textAlign: TextAlign.center,
                          style: AppThemes.buildTextStyle(
                            fontId: state.uiFontId,
                            fontSize: 13,
                            color: const Color(0xFFF3D58D),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Divider(
                            color: Colors.white.withAlpha(45), thickness: 1),
                        const SizedBox(height: 6),
                        Text(
                          'تطبيق آيات • رفيق القرآن والتدبر',
                          style: AppThemes.buildTextStyle(
                            fontId: state.uiFontId,
                            fontSize: 11,
                            color: Colors.white.withAlpha(185),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isSharing ? null : _shareAsImage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: _isSharing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.share_rounded),
                    label: const Text('مشاركة كصورة'),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(
                        text: '${widget.mainText}\n— ${widget.sourceText}'));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم نسخ النص بنجاح')),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('نسخ'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
