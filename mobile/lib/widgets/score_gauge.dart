import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models.dart';
import '../theme.dart';
import 'common_widgets.dart';

class ScoreGaugeCard extends StatelessWidget {
  const ScoreGaugeCard(this.log, {super.key});
  final DailyLog log;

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
                painter: GaugePainter(score: log.score, color: AppColors.band(log.band)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      log.score.toStringAsFixed(1),
                      style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800, height: 1),
                    ),
                    Text('out of 10', style: TextStyle(color: muted)),
                  ],
                ),
              ),
            ),
            BandChip(log.band),
            const SizedBox(height: 10),
            Text(
              DateFormat('EEEE, d MMM').format(log.date) + (log.estimated ? ' · Estimated' : ''),
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ],
        ),
      ),
    );
  }
}

class GaugePainter extends CustomPainter {
  GaugePainter({required this.score, required this.color});
  final double score;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final circle = Rect.fromCircle(center: const Offset(90, 82.5), radius: 82);
    const start = 0.75 * pi;
    const fullArc = 1.5 * pi;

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
