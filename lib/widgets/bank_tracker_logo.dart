import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Crisp geometric BankTracker logo matching the Android & Linux app icon.
class BankTrackerLogo extends StatelessWidget {
  final double size;

  const BankTrackerLogo({super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.26),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.12)
              : const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.08),
            blurRadius: 4,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
      child: CustomPaint(
        size: Size.square(size),
        painter: _BankTrackerLogoPainter(),
      ),
    );
  }
}

class _BankTrackerLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 108.0;
    canvas.save();
    canvas.scale(s, s);

    // 1. Emerald back card peeking out at top (-7 degrees)
    canvas.save();
    canvas.translate(53, 39);
    canvas.rotate(-7 * math.pi / 180);
    canvas.translate(-53, -39);
    final backCardPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF34D399), Color(0xFF059669)],
      ).createShader(const Rect.fromLTWH(27, 25, 52, 28));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(27, 25, 52, 28),
        const Radius.circular(7),
      ),
      backCardPaint,
    );
    canvas.restore();

    // 2. Deep Midnight Slate wallet body
    final walletPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
      ).createShader(const Rect.fromLTWH(21, 36, 64, 45));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(21, 36, 64, 45),
        const Radius.circular(11),
      ),
      walletPaint,
    );

    // 3. Right clasp pill
    final claspRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(65, 51, 22, 15),
      const Radius.circular(7.5),
    );
    canvas.drawRRect(claspRect, Paint()..color = const Color(0xFF1E293B));
    canvas.drawRRect(
      claspRect,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    canvas.drawCircle(
      const Offset(72.5, 58.5),
      3.5,
      Paint()..color = const Color(0xFF10B981),
    );

    // 4. Upward trend line inside wallet
    final trendPath = Path()
      ..moveTo(31, 67)
      ..lineTo(40, 58.5)
      ..lineTo(47, 63.5)
      ..lineTo(58, 51.5);
    canvas.drawPath(
      trendPath,
      Paint()
        ..color = const Color(0xFF34D399)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(
      const Offset(58, 51.5),
      2.8,
      Paint()..color = Colors.white,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
