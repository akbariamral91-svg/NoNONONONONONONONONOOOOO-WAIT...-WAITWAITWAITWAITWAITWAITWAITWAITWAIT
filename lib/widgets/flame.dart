import 'dart:math' as math;

import 'package:flutter/material.dart';

/// پالت شعلهٔ استریک (بیرونی نارنجی‌مایل‌به‌قرمز، میانی زرد، هستهٔ زرد روشن).
class FlamePalette {
  const FlamePalette({
    required this.outerTop,
    required this.outerBottom,
    required this.midTop,
    required this.midBottom,
    required this.coreTop,
    required this.coreBottom,
    required this.glow,
  });

  final Color outerTop;
  final Color outerBottom;
  final Color midTop;
  final Color midBottom;
  final Color coreTop;
  final Color coreBottom;
  final Color glow;

  static const FlamePalette classic = FlamePalette(
    outerTop: Color(0xFFFF7A1C),
    outerBottom: Color(0xFFE8321C),
    midTop: Color(0xFFFFB81F),
    midBottom: Color(0xFFFFD83D),
    coreTop: Color(0xFFFFF0A0),
    coreBottom: Color(0xFFFFFBE3),
    glow: Color(0xFFFF8A3D),
  );
}

/// شعلهٔ زندهٔ استریک؛ کاملاً با Path/CustomPainter رسم می‌شود (بدون تصویر و پکیج)،
/// پس‌زمینه‌اش شفاف است و در تم روشن و تاریک یکسان دیده می‌شود.
///
/// - [size]: اندازهٔ مربع کامپوننت
/// - [lit]: اگر false باشد اخگر خاموش و بدون انیمیشن نمایش داده می‌شود
/// - [tier]: 0..2؛ فقط شدت نور و تعداد ذرات را کمی بیشتر می‌کند
/// - [particles]: نمایش ذرات نورانی؛ پیش‌فرض: فقط برای اندازه‌های بزرگ‌تر از ۴۰
/// - [palette]: رنگ‌ها (برای استفادهٔ مجدد در جاهای دیگر قابل تغییر است)
class FlameView extends StatefulWidget {
  const FlameView({
    super.key,
    this.size = 96,
    this.lit = true,
    this.tier = 0,
    this.particles,
    this.palette = FlamePalette.classic,
  });

  final double size;
  final bool lit;
  final int tier;
  final bool? particles;
  final FlamePalette palette;

  @override
  State<FlameView> createState() => _FlameViewState();
}

class _FlameViewState extends State<FlameView> with SingleTickerProviderStateMixin {
  // همهٔ حرکت‌ها مضرب صحیحی از این دوره‌اند؛ بنابراین حلقه بدون پرش تکرار می‌شود.
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 3600));

  @override
  void initState() {
    super.initState();
    if (widget.lit) _c.repeat();
  }

  @override
  void didUpdateWidget(FlameView old) {
    super.didUpdateWidget(old);
    if (widget.lit && !_c.isAnimating) {
      _c.repeat();
    } else if (!widget.lit && _c.isAnimating) {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showParticles = widget.particles ?? widget.size >= 40;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _FlamePainter(
            t: _c,
            lit: widget.lit,
            tier: widget.tier.clamp(0, 2),
            particles: showParticles,
            palette: widget.palette,
          ),
        ),
      ),
    );
  }
}

class _FlamePainter extends CustomPainter {
  _FlamePainter({
    required this.t,
    required this.lit,
    required this.tier,
    required this.particles,
    required this.palette,
  }) : super(repaint: t);

  final Animation<double> t;
  final bool lit;
  final int tier;
  final bool particles;
  final FlamePalette palette;

  static const double _tau = math.pi * 2;

  // نقطه در مختصات واحد (۰..۱) با خمیدگی نوک: هرچه بالاتر، انحراف بیشتر.
  Offset _pt(Rect r, double x, double y, double sway) {
    final s = 1 - y;
    return Offset(r.left + (x + sway * 0.11 * s * s) * r.width, r.top + y * r.height);
  }

  /// شعلهٔ بیرونی: بدنهٔ قطره‌ای با زبانهٔ کوچک سمت چپ.
  Path _outer(Rect r, double sway) {
    final path = Path();
    final s = _pt(r, 0.50, 1.00, sway);
    path.moveTo(s.dx, s.dy);
    void c(double x1, double y1, double x2, double y2, double x, double y) {
      final a = _pt(r, x1, y1, sway), b = _pt(r, x2, y2, sway), e = _pt(r, x, y, sway);
      path.cubicTo(a.dx, a.dy, b.dx, b.dy, e.dx, e.dy);
    }

    c(0.24, 1.00, 0.08, 0.84, 0.10, 0.63);
    c(0.12, 0.50, 0.20, 0.42, 0.26, 0.27);
    c(0.28, 0.34, 0.32, 0.40, 0.38, 0.43);
    c(0.40, 0.30, 0.50, 0.17, 0.56, 0.00);
    c(0.60, 0.17, 0.74, 0.30, 0.80, 0.43);
    c(0.88, 0.54, 0.93, 0.62, 0.90, 0.74);
    c(0.86, 0.91, 0.72, 1.00, 0.50, 1.00);
    path.close();
    return path;
  }

  /// شعلهٔ میانی و هسته: قطرهٔ ساده.
  Path _tear(Rect r, double sway) {
    final path = Path();
    final s = _pt(r, 0.50, 1.00, sway);
    path.moveTo(s.dx, s.dy);
    void c(double x1, double y1, double x2, double y2, double x, double y) {
      final a = _pt(r, x1, y1, sway), b = _pt(r, x2, y2, sway), e = _pt(r, x, y, sway);
      path.cubicTo(a.dx, a.dy, b.dx, b.dy, e.dx, e.dy);
    }

    c(0.20, 1.00, 0.10, 0.74, 0.28, 0.50);
    c(0.38, 0.36, 0.48, 0.22, 0.54, 0.00);
    c(0.60, 0.22, 0.66, 0.34, 0.74, 0.48);
    c(0.90, 0.74, 0.80, 1.00, 0.50, 1.00);
    path.close();
    return path;
  }

  Rect _layer(Rect main, double k, double stretch) {
    final w = main.width * k;
    final h = main.height * k * stretch;
    return Rect.fromLTWH(main.center.dx - w / 2, main.bottom - h, w, h);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final main = Rect.fromLTWH(w * 0.14, h * 0.05, w * 0.72, h * 0.91);

    if (!lit) {
      final p = _outer(main, 0);
      canvas.drawPath(
        p,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3A3F55), Color(0xFF242838)],
          ).createShader(main),
      );
      canvas.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.025
          ..color = Colors.white.withOpacity(0.10),
      );
      return;
    }

    final v = t.value;

    // حرکت‌ها: همگی مضرب صحیح دوره‌اند (حلقهٔ بدون پرش) و هر لایه کمی فاز متفاوت دارد.
    final swayOuter = 0.70 * math.sin(v * _tau) + 0.30 * math.sin(v * _tau * 2 + 1.1);
    final swayMid = 0.70 * math.sin(v * _tau - 0.45) + 0.30 * math.sin(v * _tau * 2 + 0.6);
    final swayCore = 0.70 * math.sin(v * _tau - 0.9) + 0.30 * math.sin(v * _tau * 2 + 0.1);
    final breathe = 1 + 0.022 * math.sin(v * _tau * 2 + 0.4) + 0.010 * math.sin(v * _tau * 3);
    final pulse = 0.5 + 0.5 * math.sin(v * _tau * 2 - 0.8);

    // نور ملایم پشت شعله
    final gStrength = 0.34 + 0.07 * tier;
    final gc = Offset(w / 2, h * 0.62);
    final gr = w * (0.46 + 0.04 * pulse);
    canvas.drawCircle(
      gc,
      gr,
      Paint()
        ..shader = RadialGradient(
          colors: [
            palette.glow.withOpacity(gStrength * (0.75 + 0.25 * pulse)),
            palette.glow.withOpacity(gStrength * 0.35 * (0.6 + 0.4 * pulse)),
            palette.glow.withOpacity(0),
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromCircle(center: gc, radius: gr)),
    );

    // بیرونی
    final rOuter = _layer(main, 1.0, breathe);
    canvas.drawPath(
      _outer(rOuter, swayOuter),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.outerTop, palette.outerBottom],
        ).createShader(rOuter),
    );

    // میانی (زرد)
    final rMid = _layer(main, 0.66, 1 + (breathe - 1) * 1.3);
    canvas.drawPath(
      _tear(rMid, swayMid),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.midTop, palette.midBottom],
        ).createShader(rMid),
    );

    // هستهٔ زرد روشن
    final rCore = _layer(main, 0.36, 1 + (breathe - 1) * 1.6);
    canvas.drawPath(
      _tear(rCore, swayCore),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.coreTop, palette.coreBottom],
        ).createShader(rCore),
    );

    if (particles) _paintParticles(canvas, size, v);
  }

  // ذرات کوچک نورانی که بالا می‌روند و محو می‌شوند.
  void _paintParticles(Canvas canvas, Size size, double v) {
    final w = size.width, h = size.height;
    final n = 6 + tier;
    final halo = Paint();
    final dot = Paint();
    for (var i = 0; i < n; i++) {
      final ph = (v * 2 + i / n) % 1.0; // ۲ چرخه در هر دوره → حلقهٔ بی‌درز
      final fade = math.sin(math.pi * ph); // آرام ظاهر شدن و محو شدن
      if (fade <= 0.01) continue;
      final seed = i * 2.399;
      final x = w * (0.5 + math.sin(seed + ph * 3.2) * (0.10 + 0.12 * ph));
      final y = h * (0.78 - ph * 0.74);
      final r = w * (0.014 + 0.010 * ((i * 7) % 3) / 2) * (1 - 0.45 * ph);
      halo.color = palette.glow.withOpacity(0.30 * fade);
      canvas.drawCircle(Offset(x, y), r * 2.6, halo);
      dot.color = palette.midTop.withOpacity(0.55 + 0.4 * fade);
      canvas.drawCircle(Offset(x, y), r, dot);
    }
  }

  @override
  bool shouldRepaint(_FlamePainter old) =>
      old.lit != lit ||
      old.tier != tier ||
      old.particles != particles ||
      old.palette != palette;
}
