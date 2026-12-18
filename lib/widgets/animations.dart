import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core.dart';
import 'dart:ui';

/// انیمیشن‌های بازی. همه‌ی مدت‌ها و منحنی‌ها این‌جا متمرکز شده‌اند.
/// اگر کاربر «کاهش حرکت» را در تنظیمات سیستم فعال کرده باشد، انیمیشن‌ها کوتاه یا حذف می‌شوند.
class GameMotion {
  GameMotion._();

  static const Duration blurReveal = Duration(milliseconds: 500);
  static const Duration feedback = Duration(milliseconds: 420);
  static const Duration floatUp = Duration(milliseconds: 900);
  static const Duration trophy = Duration(milliseconds: 1400);

  static const String timerItemAsset = 'assets/ui/timer_item.webp';
  static const double warningSeconds = 3; // رنگ تایمر در ۳ ثانیه‌ی آخر تغییر می‌کند

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  static Duration scaled(BuildContext context, Duration d) =>
      reduced(context) ? Duration.zero : d;

  /// رنگ حلقه‌ی تایمر بر اساس ثانیه‌ی باقی‌مانده (تابع خالص برای تست).
  static Color timerColor(double secondsLeft) {
    if (secondsLeft <= warningSeconds) return const Color(0xFFE5484D);
    if (secondsLeft <= kQuestionSeconds / 2) return const Color(0xFFF5A524);
    return violet;
  }
}

/// حلقه‌ی پیشرفت تایمر ده‌ثانیه‌ای. با رسیدن به صفر onTimeout صدا زده می‌شود.
class TimerRing extends StatefulWidget {
  const TimerRing({
    super.key,
    required this.running,
    required this.onTimeout,
    this.size = 72,
    this.resetKey,
  });

  final bool running;
  final VoidCallback onTimeout;
  final double size;

  /// با تغییر این کلید (مثلاً شماره‌ی سوال) تایمر از نو شروع می‌شود.
  final Object? resetKey;

  @override
  State<TimerRing> createState() => _TimerRingState();
}

class _TimerRingState extends State<TimerRing> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: kQuestionSeconds),
  );

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onTimeout();
    });
    if (widget.running) _c.forward();
  }

  @override
  void didUpdateWidget(covariant TimerRing old) {
    super.didUpdateWidget(old);
    if (old.resetKey != widget.resetKey) {
      _c
        ..stop()
        ..reset();
      if (widget.running) _c.forward();
    } else if (old.running != widget.running) {
      widget.running ? _c.forward() : _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final left = kQuestionSeconds * (1 - _c.value);
        final color = GameMotion.timerColor(left);
        final warn = left <= GameMotion.warningSeconds;
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(alignment: Alignment.center, children: [
            CustomPaint(
              size: Size.square(widget.size),
              painter: _RingPainter(progress: 1 - _c.value, color: color),
            ),
            // آیتم تایمر طراحی‌شده (assets/ui/timer_item.webp) در مرکز حلقه؛ در ۳ ثانیه‌ی آخر می‌تپد.
            ClipOval(
              child: SizedBox(
                width: widget.size * 0.72,
                height: widget.size * 0.72,
                child: Transform.scale(
                  scale: warn && !GameMotion.reduced(context)
                      ? 1 + 0.05 * math.sin(_c.value * math.pi * 40).abs()
                      : 1,
                  child: Image.asset(GameMotion.timerItemAsset, fit: BoxFit.cover, gaplessPlayback: true),
                ),
              ),
            ),
            Text(
              faNum(left.ceil()),
              style: TextStyle(
                color: Colors.white,
                fontSize: widget.size * 0.3,
                fontWeight: FontWeight.w800,
                shadows: const [Shadow(blurRadius: 6, color: Colors.black87)],
              ),
            ),
          ]),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.color});
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.09;
    final rect = Offset(stroke / 2, stroke / 2) & Size(size.width - stroke, size.height - stroke);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = Colors.white12;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(rect, 0, math.pi * 2, false, track);
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress || old.color != color;
}

/// تصویر از محو به واضح. با تغییر child دوباره اجرا می‌شود.
class BlurReveal extends StatefulWidget {
  const BlurReveal({super.key, required this.child, this.startSigma = 14});
  final Widget child;
  final double startSigma;

  @override
  State<BlurReveal> createState() => _BlurRevealState();
}

class _BlurRevealState extends State<BlurReveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: GameMotion.blurReveal)..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (GameMotion.reduced(context)) return widget.child;
    final curve = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: curve,
      builder: (context, child) {
        final sigma = widget.startSigma * (1 - curve.value);
        return ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma, tileMode: TileMode.decal),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// بازخورد پاسخ: درست = بزرگ‌شدن و سبز، غلط = لرزش و قرمز.
class AnswerFeedback extends StatefulWidget {
  const AnswerFeedback({super.key, required this.state, required this.child});

  /// null = بدون بازخورد، true = درست، false = غلط
  final bool? state;
  final Widget child;

  @override
  State<AnswerFeedback> createState() => _AnswerFeedbackState();
}

class _AnswerFeedbackState extends State<AnswerFeedback> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: GameMotion.feedback);

  @override
  void didUpdateWidget(covariant AnswerFeedback old) {
    super.didUpdateWidget(old);
    if (widget.state != null && widget.state != old.state) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (GameMotion.reduced(context)) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = _c.value;
        double dx = 0, scale = 1;
        if (widget.state == false) {
          // لرزش میرا با کاهش دامنه
          dx = 12 * math.sin(t * math.pi * 4) * (1 - t);
        } else if (widget.state == true) {
          scale = 1 + 0.06 * math.sin(t * math.pi) * (1 - t * 0.5);
        }
        final tint = widget.state == null
            ? null
            : (widget.state! ? const Color(0xFF30A46C) : const Color(0xFFE5484D));
        final opacity = widget.state == null ? 0.0 : 0.35 * (1 - t);
        return Transform.translate(
          offset: Offset(dx, 0),
          child: Transform.scale(
            scale: scale,
            child: Stack(children: [
              child!,
              if (tint != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: tint.withValues(alpha: opacity),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
            ]),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// عدد شناور (مثلاً «۵-» هنگام کسر سکه). با نمایش، بالا می‌رود و محو می‌شود.
class FloatingDelta extends StatefulWidget {
  const FloatingDelta({super.key, required this.text, this.color = const Color(0xFFE5484D)});
  final String text;
  final Color color;

  @override
  State<FloatingDelta> createState() => _FloatingDeltaState();
}

class _FloatingDeltaState extends State<FloatingDelta> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: GameMotion.floatUp)..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    return AnimatedBuilder(
      animation: curve,
      builder: (context, _) => Opacity(
        opacity: 1 - curve.value,
        child: Transform.translate(
          offset: Offset(0, -40 * curve.value),
          child: Text(
            widget.text,
            style: TextStyle(
              color: widget.color,
              fontSize: 26,
              fontWeight: FontWeight.w900,
              shadows: const [Shadow(blurRadius: 8, color: Colors.black54)],
            ),
          ),
        ),
      ),
    );
  }
}

/// جام برنده: ظاهرشدن با جهش و ذرات طلایی.
class TrophyReveal extends StatefulWidget {
  const TrophyReveal({super.key, required this.child});
  final Widget child;

  @override
  State<TrophyReveal> createState() => _TrophyRevealState();
}

class _TrophyRevealState extends State<TrophyReveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: GameMotion.trophy)..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (GameMotion.reduced(context)) return widget.child;
    return Stack(alignment: Alignment.center, children: [
      Positioned.fill(
        child: IgnorePointer(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) => CustomPaint(painter: _SparklePainter(_c.value)),
          ),
        ),
      ),
      AnimatedBuilder(
        animation: _c,
        builder: (_, child) {
          final s = Curves.elasticOut.transform(_c.value.clamp(0.0, 1.0));
          return Transform.scale(scale: s, child: Opacity(opacity: _c.value.clamp(0.0, 1.0), child: child));
        },
        child: widget.child,
      ),
    ]);
  }
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.t);
  final double t;

  static const _count = 28;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final center = size.center(Offset.zero);
    final rnd = math.Random(7); // ثابت، تا ذرات هر بار یکسان باشند
    final paint = Paint();
    for (var i = 0; i < _count; i++) {
      final angle = rnd.nextDouble() * math.pi * 2;
      final dist = (size.shortestSide * 0.3) + rnd.nextDouble() * size.shortestSide * 0.35;
      final p = Curves.easeOut.transform(t);
      final pos = center + Offset(math.cos(angle), math.sin(angle)) * dist * p;
      final alpha = (1 - t).clamp(0.0, 1.0);
      paint.color = (i.isEven ? const Color(0xFFFFD166) : const Color(0xFFF5A524))
          .withValues(alpha: alpha);
      canvas.drawCircle(pos, 3 + rnd.nextDouble() * 3, paint);
    }
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.t != t;
}
