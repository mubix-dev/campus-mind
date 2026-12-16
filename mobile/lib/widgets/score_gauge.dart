import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models.dart';
import '../theme.dart';
import 'common_widgets.dart';

/// Card with the round score gauge, the band and "Model v1.0.0 · 15 Oct, 12:10".
class ScoreGaugeCard extends StatelessWidget {
  const ScoreGaugeCard(this.result, {super.key});
  final Assessment result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
        child: Column(
          children: [
            SizedBox(
              width: 180,
              height: 150,
              child: CustomPaint(
                painter: GaugePainter(score: result.score, color: AppColors.band(result.band)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      result.score.toStringAsFixed(1),
                      style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800, height: 1),
                    ),
                    Text('out of 10', style: TextStyle(color: muted)),
                  ],
                ),
              ),
            ),
            BandChip(result.band),
            const SizedBox(height: 10),
            Text(
              'Model v$modelVersion · ${DateFormat('d MMM, HH:mm').format(result.createdAt)}',
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Draws the ring: a light 270° arc, then a colored arc on top that is as long as the score.
class GaugePainter extends CustomPainter {
  GaugePainter({required this.score, required this.color});
  final double score; // 0 to 10
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final circle = Rect.fromCircle(center: const Offset(90, 82.5), radius: 82);
    const start = 0.75 * pi; // bottom-left
    const fullArc = 1.5 * pi; // 270°, open at the bottom

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    paint.color = color.withValues(alpha: 0.15);
    canvas.drawArc(circle, start, fullArc, false, paint);

    paint.color = color;
    canvas.drawArc(circle, start, fullArc * score / 10, false, paint);
  }

  @override
  bool shouldRepaint(GaugePainter old) => old.score != score || old.color != color;
}
