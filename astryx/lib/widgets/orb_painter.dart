import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/session.dart';
import '../theme/astryx_theme.dart';

class OrbPainter extends CustomPainter {
  final double breathValue;   // 0.0–1.0 easeInOut
  final double pulseValue;    // 0.0–1.0
  final double crackProgress; // 0.0–1.0 (for failed state)
  final double healProgress;  // 0.0–1.0 (for recovering state)
  final OrbState state;
  final bool isWitch;

  OrbPainter({
    required this.breathValue,
    required this.pulseValue,
    required this.crackProgress,
    required this.healProgress,
    required this.state,
    required this.isWitch,
  });

  Color get _coreColor  => isWitch ? WitchPalette.orbCore  : WizardPalette.orbCore;
  Color get _midColor   => isWitch ? WitchPalette.orbMid   : WizardPalette.orbMid;
  Color get _outerColor => isWitch ? WitchPalette.orbOuter : WizardPalette.orbOuter;
  Color get _glowColor  => isWitch ? WitchPalette.orbGlow  : WizardPalette.orbGlow;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Base radius varies with breathing
    final baseR = math.min(cx, cy) * 0.68;
    final breathExpand = breathValue * 0.06;
    final pulseExpand  = pulseValue * 0.018;
    final r = baseR * (1.0 + breathExpand + pulseExpand);

    // Glow intensity
    double glowAlpha = state == OrbState.paused
        ? 0.25
        : state == OrbState.failed
            ? 0.1 * (1 - crackProgress)
            : 0.35 + breathValue * 0.18;

    // Outer diffuse glow — multiple passes for softness
    for (int i = 4; i >= 1; i--) {
      final glowR = r * (1.2 + i * 0.28);
      final alpha = (glowAlpha / (i * i)) * 255;
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            _glowColor.withAlpha(alpha.round().clamp(0, 255)),
            _glowColor.withAlpha(0),
          ],
          stops: const [0.0, 1.0],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: glowR))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, glowR * 0.4);
      canvas.drawCircle(Offset(cx, cy), glowR, paint);
    }

    // Main orb body — gradient sphere
    final bodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.25, -0.3),
        radius: 1.0,
        colors: [
          _coreColor.withAlpha(state == OrbState.failed
              ? (200 * (1 - crackProgress * 0.7)).round()
              : 220),
          _midColor.withAlpha(200),
          _outerColor.withAlpha(180),
          _outerColor.withAlpha(80),
        ],
        stops: const [0.0, 0.4, 0.75, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));

    canvas.drawCircle(Offset(cx, cy), r, bodyPaint);

    // Inner mist layers — subtle, slow-moving feel baked in
    _drawMistLayer(canvas, cx, cy, r, breathValue, 0.55, 0.08);
    _drawMistLayer(canvas, cx, cy, r, breathValue, 0.7, 0.05);

    // Soft edge blur — makes orb look like contained mist
    final edgePaint = Paint()
      ..shader = RadialGradient(
        radius: 1.0,
        colors: [
          Colors.transparent,
          Colors.transparent,
          _outerColor.withAlpha(60),
          Colors.black.withAlpha(120),
        ],
        stops: const [0.0, 0.65, 0.85, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(Offset(cx, cy), r, edgePaint);

    // Specular highlight — top-left soft spot
    final specPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.4, -0.5),
        radius: 0.55,
        colors: [
          Colors.white.withAlpha(state == OrbState.paused ? 18 : 30),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));
    canvas.drawCircle(Offset(cx, cy), r, specPaint);

    // Cracks — organic, slightly curved
    if ((state == OrbState.failed || state == OrbState.recovering) &&
        crackProgress > 0) {
      final crackAlpha = state == OrbState.recovering
          ? (1.0 - healProgress).clamp(0.0, 1.0)
          : crackProgress;
      _drawCracks(canvas, cx, cy, r * 0.9, crackAlpha);
    }
  }

  void _drawMistLayer(Canvas canvas, double cx, double cy, double r,
      double breath, double radiusFactor, double alpha) {
    final mistR = r * radiusFactor;
    // Slightly offset center for organic feel
    final mistOffset = Offset(cx + r * 0.05, cy - r * 0.05);
    final mistAlpha = (alpha + breath * 0.04) * 255;

    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          (_coreColor.withAlpha(mistAlpha.round().clamp(0, 255))),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: mistOffset, radius: mistR))
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, mistR * 0.6);
    canvas.drawCircle(mistOffset, mistR, paint);
  }

  void _drawCracks(Canvas canvas, double cx, double cy, double maxR, double alpha) {
    // Deterministic "random" cracks — always same shape
    final rng = math.Random(42);
    final numCracks = 5;

    final crackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    for (int i = 0; i < numCracks; i++) {
      final angle = (i / numCracks) * math.pi * 2 + rng.nextDouble() * 0.8;
      final len   = maxR * (0.35 + rng.nextDouble() * 0.45) * alpha;

      final path = Path();
      path.moveTo(cx, cy);

      // Slightly curved path
      double x = cx, y = cy;
      const steps = 6;
      for (int s = 0; s < steps; s++) {
        final t = (s + 1) / steps;
        final wobble = (rng.nextDouble() - 0.5) * 0.3;
        final a = angle + wobble;
        x = cx + math.cos(a) * len * t;
        y = cy + math.sin(a) * len * t;
        if (s == 0) {
          path.lineTo(x, y);
        } else {
          final prevX = cx + math.cos(angle + (rng.nextDouble() - 0.5) * 0.2) * len * ((s) / steps);
          final prevY = cy + math.sin(angle + (rng.nextDouble() - 0.5) * 0.2) * len * ((s) / steps);
          path.cubicTo(
            prevX + (rng.nextDouble() - 0.5) * 6,
            prevY + (rng.nextDouble() - 0.5) * 6,
            x + (rng.nextDouble() - 0.5) * 4,
            y + (rng.nextDouble() - 0.5) * 4,
            x, y,
          );
        }

        // Branch at roughly middle
        if (s == 3 && rng.nextBool()) {
          final branchAngle = a + (rng.nextDouble() - 0.5) * 1.2;
          final branchLen = len * 0.3;
          final bPath = Path()
            ..moveTo(x, y)
            ..lineTo(
              x + math.cos(branchAngle) * branchLen,
              y + math.sin(branchAngle) * branchLen,
            );
          final bAlpha = (alpha * 150).round().clamp(0, 255);
          glowPaint.color = (isWitch ? const Color(0xFF9B6FD4) : const Color(0xFFF5C842))
              .withAlpha((bAlpha * 0.3).round().clamp(0, 255));
          crackPaint.color = Colors.white.withAlpha((bAlpha * 0.5).round().clamp(0, 255));
          canvas.drawPath(bPath, glowPaint);
          canvas.drawPath(bPath, crackPaint);
        }
      }

      final a = (alpha * 200).round().clamp(0, 255);
      glowPaint.color = (isWitch ? const Color(0xFF9B6FD4) : const Color(0xFFF5C842))
          .withAlpha((a * 0.4).round().clamp(0, 255));
      crackPaint.color = Colors.white.withAlpha((a * 0.7).round().clamp(0, 255));

      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, crackPaint);
    }
  }

  @override
  bool shouldRepaint(OrbPainter old) =>
      old.breathValue != breathValue ||
      old.pulseValue != pulseValue ||
      old.crackProgress != crackProgress ||
      old.healProgress != healProgress ||
      old.state != state ||
      old.isWitch != isWitch;
}
