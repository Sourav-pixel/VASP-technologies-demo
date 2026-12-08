import 'dart:math' as math;
import 'package:flutter/material.dart';

const primaryRed = Color(0xFF8E0038);
const darkText = Colors.black87;
final grayText = Colors.grey.shade600;
final boxBorder = Colors.grey.shade300;

class HeaderBanner extends StatefulWidget {
  const HeaderBanner({super.key});

  @override
  State<HeaderBanner> createState() => _HeaderBannerState();
}

class _HeaderBannerState extends State<HeaderBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController animCtrl;

  @override
  void initState() {
    super.initState();
    animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var h = MediaQuery.sizeOf(context).height;
    var bannerH = (h * 0.42).clamp(260.0, 360.0);

    var bgImg = Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/school_hallway.jpg',
          fit: BoxFit.cover,
          errorBuilder: (ctx, err, st) => Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFE09F3E),
                  Color(0xFF335C67),
                  Color(0xFF540B0E),
                ],
              ),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Colors.black.withValues(alpha: 0.12),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ],
    );

    return SizedBox(
      height: bannerH,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Stack(
              fit: StackFit.expand,
              children: [
                bgImg,
                AnimatedBuilder(
                  animation: animCtrl,
                  builder: (context, child) {
                    var p = animCtrl.value * 2 * math.pi;
                    return CustomPaint(
                      painter: WavePainter(p),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class WavePainter extends CustomPainter {
  WavePainter(this.p);

  final double p;

  double getRedY(double t, double h) {
    var base = h * (0.86 - 0.62 * t);
    var w = 15.0 * math.sin(2.0 * math.pi * t + p);
    return (base - w).clamp(0.0, h - 14.0);
  }

  double getWhiteY(double t, double h) {
    var base = h * (0.86 - 0.62 * t);
    var w = 15.0 * math.sin(2.0 * math.pi * t + p + 1.7);
    return (base - 12.0 * t - w).clamp(0.0, h);
  }

  double thick(double t) => 8.5 + 3.5 * math.sin(math.pi * t);

  @override
  void paint(Canvas canvas, Size size) {
    var n = 56;

    var whitePath = Path()..moveTo(0, getWhiteY(0, size.height));
    for (var i = 1; i <= n; i++) {
      var t = i / n;
      whitePath.lineTo(size.width * t, getWhiteY(t, size.height));
    }
    whitePath
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    var whitePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.55),
          Colors.white.withValues(alpha: 0.72),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(whitePath, whitePaint);

    var bgPath = Path()
      ..moveTo(0, (getRedY(0, size.height) + thick(0)).clamp(0.0, size.height));
    for (var i = 1; i <= n; i++) {
      var t = i / n;
      var y = (getRedY(t, size.height) + thick(t)).clamp(0.0, size.height);
      bgPath.lineTo(size.width * t, y);
    }
    bgPath
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(bgPath, Paint()..color = Colors.white);

    var redPath = Path();
    for (var i = 0; i <= n; i++) {
      var t = i / n;
      var x = size.width * t;
      var y = getRedY(t, size.height);
      if (i == 0) {
        redPath.moveTo(x, y);
      } else {
        redPath.lineTo(x, y);
      }
    }
    for (var i = n; i >= 0; i--) {
      var t = i / n;
      var x = size.width * t;
      var y = (getRedY(t, size.height) + thick(t)).clamp(0.0, size.height);
      redPath.lineTo(x, y);
    }
    redPath.close();

    canvas.drawPath(redPath, Paint()..color = primaryRed);
  }

  @override
  bool shouldRepaint(covariant WavePainter oldDelegate) => oldDelegate.p != p;
}
