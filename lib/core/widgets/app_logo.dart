import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final bool showText;

  const AppLogo({super.key, this.size = 80, this.showText = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size(size, size),
          painter: _LogoPainter(),
        ),
        if (showText) ...[
          const SizedBox(height: 12),
          Text(
            'СПОРТМИТ',
            style: GoogleFonts.inter(
              fontSize: size * 0.22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 3,
            ),
          ),
          Text(
            'Найди партнёра',
            style: GoogleFonts.inter(
              fontSize: size * 0.11,
              color: AppColors.textAccent,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = w * 0.22;

    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.gradStart, AppColors.gradEnd],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), Radius.circular(r)),
      bgPaint,
    );

    final whitePaint = Paint()..color = Colors.white.withValues(alpha: 0.28);
    final whiteAlpha = Paint()..color = Colors.white.withValues(alpha: 0.18);

    // Left person head
    canvas.drawCircle(Offset(w * 0.30, h * 0.32), w * 0.09, whitePaint);
    // Left person body
    final leftBody = Path()
      ..moveTo(w * 0.14, h * 0.62)
      ..quadraticBezierTo(w * 0.14, h * 0.52, w * 0.30, h * 0.49)
      ..quadraticBezierTo(w * 0.46, h * 0.52, w * 0.46, h * 0.62);
    canvas.drawPath(leftBody, whiteAlpha);

    // Right person head
    canvas.drawCircle(Offset(w * 0.70, h * 0.32), w * 0.09, whitePaint);
    // Right person body
    final rightBody = Path()
      ..moveTo(w * 0.54, h * 0.62)
      ..quadraticBezierTo(w * 0.54, h * 0.52, w * 0.70, h * 0.49)
      ..quadraticBezierTo(w * 0.86, h * 0.52, w * 0.86, h * 0.62);
    canvas.drawPath(rightBody, whiteAlpha);

    // Lightning bolt (center)
    final boltPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final bolt = Path()
      ..moveTo(w * 0.545, h * 0.18)
      ..lineTo(w * 0.415, h * 0.54)
      ..lineTo(w * 0.50, h * 0.54)
      ..lineTo(w * 0.455, h * 0.82)
      ..lineTo(w * 0.585, h * 0.46)
      ..lineTo(w * 0.50, h * 0.46)
      ..close();
    canvas.drawPath(bolt, boltPaint);

    // Small connector dots
    final dotPaint = Paint()..color = Colors.white.withValues(alpha: 0.55);
    canvas.drawCircle(Offset(w * 0.395, h * 0.54), w * 0.025, dotPaint);
    canvas.drawCircle(Offset(w * 0.605, h * 0.54), w * 0.025, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
