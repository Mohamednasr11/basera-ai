import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

/// Dark/light toggle drawn as a lamp with a pull cord.
/// Lamp ON = light mode, lamp OFF = dark mode.
class PullCordLampToggle extends StatefulWidget {
  const PullCordLampToggle({
    super.key,
    required this.isDark,
    required this.onToggle,
    this.width = 120,
    this.height = 140,
    this.shadeColor = const Color(0xFF2A3350),
    this.cordColor = const Color(0xFF8A93A8),
    this.glowColor = const Color(0xFFFFC857),
  });

  final bool isDark;
  final VoidCallback onToggle;
  final double width;
  final double height;
  final Color shadeColor;
  final Color cordColor;
  final Color glowColor;

  @override
  State<PullCordLampToggle> createState() => _PullCordLampToggleState();
}

class _PullCordLampToggleState extends State<PullCordLampToggle>
    with TickerProviderStateMixin {
  static const double _maxPull = 34;
  static const _cordSpring =
      SpringDescription(mass: 1, stiffness: 220, damping: 11);
  static const _swaySpring =
      SpringDescription(mass: 1, stiffness: 45, damping: 1.6);

  late final AnimationController _pull = AnimationController.unbounded(vsync: this);
  late final AnimationController _angle = AnimationController.unbounded(vsync: this);
  late final AnimationController _glow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    reverseDuration: const Duration(milliseconds: 250),
  );

  late bool _on;

  @override
  void initState() {
    super.initState();
    _on = !widget.isDark;
    _glow.value = _on ? 1 : 0;
  }

  @override
  void didUpdateWidget(covariant PullCordLampToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isDark != widget.isDark) {
      _on = !widget.isDark;
      if (_on) {
        _glow.forward(from: 0);
      } else {
        _glow.reverse(from: 1);
      }
    }
  }

  @override
  void dispose() {
    _pull.dispose();
    _angle.dispose();
    _glow.dispose();
    super.dispose();
  }

  Future<void> _tapPull() async {
    await _pull.animateTo(
      0.9,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
    );
    if (mounted) _trigger();
  }

  void _trigger() {
    HapticFeedback.lightImpact();
    widget.onToggle();
    _angle.animateWith(SpringSimulation(_swaySpring, 0.14, 0, 0));
    _pull.animateWith(SpringSimulation(_cordSpring, _pull.value, 0, 0));
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: widget.isDark,
      label: 'تبديل الوضع الليلي',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tapPull,
        onVerticalDragStart: (_) => _pull.stop(),
        onVerticalDragUpdate: (d) {
          _pull.value = (_pull.value + d.delta.dy / _maxPull).clamp(0.0, 1.4);
        },
        onVerticalDragEnd: (_) {
          if (_pull.value > 0.6) {
            _trigger();
          } else {
            _pull.animateWith(SpringSimulation(_cordSpring, _pull.value, 0, 0));
          }
        },
        child: AnimatedBuilder(
          animation: Listenable.merge([_pull, _angle, _glow]),
          builder: (context, _) {
            final t = _glow.value.clamp(0.0, 1.0);
            final glow = _on
                ? const _FlickerCurve().transform(t)
                : Curves.easeIn.transform(t);
            return CustomPaint(
              size: Size(widget.width, widget.height),
              painter: _LampPainter(
                pullPx: _pull.value * _maxPull,
                angle: _angle.value,
                glow: glow,
                shadeColor: widget.shadeColor,
                cordColor: widget.cordColor,
                glowColor: widget.glowColor,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FlickerCurve extends Curve {
  const _FlickerCurve();

  @override
  double transformInternal(double t) {
    if (t < 0.15) return 0.7 * (t / 0.15);
    if (t < 0.30) return 0.7 - 0.55 * ((t - 0.15) / 0.15);
    if (t < 0.50) return 0.15 + 0.75 * ((t - 0.30) / 0.20);
    if (t < 0.62) return 0.9 - 0.4 * ((t - 0.50) / 0.12);
    return 0.5 + 0.5 * ((t - 0.62) / 0.38);
  }
}

class _LampPainter extends CustomPainter {
  const _LampPainter({
    required this.pullPx,
    required this.angle,
    required this.glow,
    required this.shadeColor,
    required this.cordColor,
    required this.glowColor,
  });

  final double pullPx;
  final double angle;
  final double glow;
  final Color shadeColor;
  final Color cordColor;
  final Color glowColor;

  static const double _shadeTop = 24;
  static const double _shadeHeight = 36;
  static const double _topHalf = 10;
  static const double _bottomHalf = 32;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, 0);
    canvas.rotate(angle);

    final shadeBottom = _shadeTop + _shadeHeight;
    final bulbCenter = Offset(0, shadeBottom + 5);

    // 1) Light cone
    if (glow > 0.01) {
      final cone = Path()
        ..moveTo(-_bottomHalf + 4, shadeBottom)
        ..lineTo(_bottomHalf - 4, shadeBottom)
        ..lineTo(size.width * 0.45, size.height)
        ..lineTo(-size.width * 0.45, size.height)
        ..close();
      canvas.drawPath(
        cone,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              glowColor.withValues(alpha: 0.35 * glow),
              glowColor.withValues(alpha: 0),
            ],
          ).createShader(
            Rect.fromLTRB(-size.width / 2, shadeBottom, size.width / 2, size.height),
          ),
      );
    }

    // 2) Ceiling cord
    final linePaint = Paint()
      ..color = cordColor
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset.zero, const Offset(0, _shadeTop), linePaint);

    // 3) Shade
    final shade = Path()
      ..moveTo(-_topHalf, _shadeTop)
      ..lineTo(_topHalf, _shadeTop)
      ..lineTo(_bottomHalf, shadeBottom)
      ..quadraticBezierTo(0, shadeBottom + 6, -_bottomHalf, shadeBottom)
      ..close();
    canvas.drawPath(
      shade,
      Paint()
        ..shader = LinearGradient(colors: [
          Color.lerp(shadeColor, Colors.white, 0.14)!,
          shadeColor,
          Color.lerp(shadeColor, Colors.black, 0.25)!,
        ]).createShader(
          Rect.fromLTRB(-_bottomHalf, _shadeTop, _bottomHalf, shadeBottom),
        ),
    );

    // Lit rim under the shade
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, shadeBottom + 2),
        width: _bottomHalf * 2 - 6,
        height: 6,
      ),
      Paint()..color = glowColor.withValues(alpha: 0.55 * glow),
    );

    // 4) Halo + bulb
    if (glow > 0.01) {
      canvas.drawCircle(
        bulbCenter,
        50,
        Paint()
          ..shader = RadialGradient(colors: [
            glowColor.withValues(alpha: 0.50 * glow),
            glowColor.withValues(alpha: 0),
          ]).createShader(Rect.fromCircle(center: bulbCenter, radius: 50)),
      );
    }
    canvas.drawCircle(
      bulbCenter,
      8,
      Paint()..color = Color.lerp(const Color(0xFF5B6275), glowColor, glow)!,
    );

    // 5) Pull cord + handle
    final anchor = Offset(_bottomHalf - 8, shadeBottom + 2);
    final end = anchor + Offset(0, 20 + pullPx);
    canvas.drawLine(
      anchor,
      end,
      linePaint..strokeWidth = 1.4,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: end + const Offset(0, 6), width: 7, height: 14),
        const Radius.circular(4),
      ),
      Paint()..color = Color.lerp(cordColor, Colors.white, 0.35)!,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LampPainter old) =>
      old.pullPx != pullPx ||
      old.angle != angle ||
      old.glow != glow ||
      old.shadeColor != shadeColor ||
      old.cordColor != cordColor ||
      old.glowColor != glowColor;
}
