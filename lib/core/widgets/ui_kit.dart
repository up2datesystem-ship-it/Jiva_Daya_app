import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum BadgeTone { success, warning, danger, info, neutral }

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = BadgeTone.neutral,
    this.icon,
  });

  final String label;
  final BadgeTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.jColors;
    final (bg, fg) = switch (tone) {
      BadgeTone.success => (c.successBg, c.successFg),
      BadgeTone.warning => (c.warningBg, c.warningFg),
      BadgeTone.danger => (c.dangerBg, c.dangerFg),
      BadgeTone.info => (c.infoBg, c.infoFg),
      BadgeTone.neutral => (c.warmCream, c.mutedInk),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13, color: fg),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                color: fg,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CurrencyText extends StatelessWidget {
  const CurrencyText(
    this.text, {
    super.key,
    this.style,
  });

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = style ?? Theme.of(context).textTheme.bodyMedium;
    return Text(
      text,
      style: (base ?? const TextStyle()).copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.trailing,
  });

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class JeevadayaLogo extends StatelessWidget {
  const JeevadayaLogo({super.key, this.size = 76});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _LotusBookPainter()),
    );
  }
}

class _LotusBookPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final saffronStroke = Paint()
      ..color = const Color(0xFF9A3412)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.036
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final goldStroke = Paint()
      ..color = const Color(0xFFD97706)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.032
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Open book base
    final bookOuter = Path()
      ..moveTo(w * 0.14, h * 0.54)
      ..lineTo(w * 0.14, h * 0.80)
      ..quadraticBezierTo(w * 0.34, h * 0.82, w * 0.50, h * 0.90)
      ..quadraticBezierTo(w * 0.66, h * 0.82, w * 0.86, h * 0.80)
      ..lineTo(w * 0.86, h * 0.54);
    canvas.drawPath(bookOuter, saffronStroke);

    // Book spine & inner gold pages
    canvas.drawLine(
      Offset(w * 0.50, h * 0.56),
      Offset(w * 0.50, h * 0.89),
      goldStroke,
    );
    final pagesInner = Path()
      ..moveTo(w * 0.21, h * 0.58)
      ..lineTo(w * 0.21, h * 0.74)
      ..quadraticBezierTo(w * 0.37, h * 0.76, w * 0.50, h * 0.82)
      ..quadraticBezierTo(w * 0.63, h * 0.76, w * 0.79, h * 0.74)
      ..lineTo(w * 0.79, h * 0.58);
    canvas.drawPath(pagesInner, goldStroke);

    // Center lotus petal
    final centerPetal = Path()
      ..moveTo(w * 0.50, h * 0.53)
      ..quadraticBezierTo(w * 0.38, h * 0.34, w * 0.50, h * 0.14)
      ..quadraticBezierTo(w * 0.62, h * 0.34, w * 0.50, h * 0.53);
    canvas.drawPath(centerPetal, saffronStroke);

    // Left & right lotus petals
    final leftPetal = Path()
      ..moveTo(w * 0.50, h * 0.53)
      ..quadraticBezierTo(w * 0.27, h * 0.45, w * 0.27, h * 0.24)
      ..quadraticBezierTo(w * 0.42, h * 0.30, w * 0.50, h * 0.53);
    canvas.drawPath(leftPetal, saffronStroke);

    final rightPetal = Path()
      ..moveTo(w * 0.50, h * 0.53)
      ..quadraticBezierTo(w * 0.73, h * 0.45, w * 0.73, h * 0.24)
      ..quadraticBezierTo(w * 0.58, h * 0.30, w * 0.50, h * 0.53);
    canvas.drawPath(rightPetal, saffronStroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
