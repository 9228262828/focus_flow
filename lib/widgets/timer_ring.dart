import 'dart:math' as math;
import 'package:flutter/material.dart';

class TimerRing extends StatelessWidget {
  final double progress;
  final String time;
  final String label;

  const TimerRing({
    super.key,
    required this.progress,
    required this.time,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 270,
      height: 270,
      child: CustomPaint(
        painter: _RingPainter(progress: progress, color: Theme.of(context).colorScheme.primary),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label.toUpperCase(), style: Theme.of(context).textTheme.labelLarge?.copyWith(letterSpacing: 2)),
            const SizedBox(height: 12),
            Text(time, style: const TextStyle(fontSize:  fifty, fontWeight: FontWeight.w700, letterSpacing: -2)),
            const SizedBox(height: 8),
            Text('Stay in the zone', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

const double fifty = 50;

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  _RingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final stroke = 9.0;
    final bg = Paint()
      ..color = color.withValues(alpha: 0.13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final fg = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final circle = rect.deflate(stroke);
    canvas.drawArc(circle, -math.pi / 2, math.pi * 2, false, bg);
    canvas.drawArc(circle, -math.pi / 2, math.pi * 2 * progress.clamp(0.0, 1.0), false, fg);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
