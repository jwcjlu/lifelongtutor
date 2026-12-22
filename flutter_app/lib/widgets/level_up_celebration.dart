import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Clearing a knowledge point's gate is the one real payoff Mastery Path
/// offers. This makes that moment visible: three confetti cannons fired from
/// the bottom edge, drawing over the whole screen for ~3 seconds.
///
/// Ported from Web `LevelUpCelebration`: the pieces tumble (vertical squash),
/// sway while falling, and bleed horizontal speed faster than vertical so the
/// burst "shoots out, then hangs and drifts down".
class LevelUpCelebration extends StatefulWidget {
  const LevelUpCelebration({super.key});

  @override
  State<LevelUpCelebration> createState() => _LevelUpCelebrationState();
}

class _LevelUpCelebrationState extends State<LevelUpCelebration>
    with SingleTickerProviderStateMixin {
  static const _colors = [
    Color(0xFFFF4D6D),
    Color(0xFFFF8A3D),
    Color(0xFFFFC53D),
    Color(0xFF3DD68C),
    Color(0xFF38BDF8),
    Color(0xFF7C7CFF),
    Color(0xFFF472B6),
  ];

  late final AnimationController _controller;
  final List<_Particle> _particles = [];
  bool _seeded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )
      ..addListener(() => setState(() {}))
      ..forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_seeded) {
      _seeded = true;
      _seed(MediaQuery.of(context).size);
    }
  }

  void _seed(Size size) {
    _particles.clear();
    final rng = math.Random();
    final cannons = [
      (x: size.width * 0.12, aim: 0.38, delay: 0.0),
      (x: size.width * 0.5, aim: 0.0, delay: 0.12),
      (x: size.width * 0.88, aim: -0.38, delay: 0.26),
    ];
    for (final cannon in cannons) {
      for (var i = 0; i < 70; i++) {
        final nearField = rng.nextDouble() < 0.18;
        final speed = nearField
            ? 6 + rng.nextDouble() * 7
            : 17 + math.sqrt(rng.nextDouble()) * 17;
        final angle =
            -math.pi / 2 + cannon.aim + (rng.nextDouble() - 0.5) * 0.9;
        final w = 7 + rng.nextDouble() * 5;
        _particles.add(
          _Particle(
            x: cannon.x + (rng.nextDouble() - 0.5) * 26,
            y: size.height + 8,
            vx: math.cos(angle) * speed,
            vy: math.sin(angle) * speed,
            w: w,
            h: w * (0.5 + rng.nextDouble() * 0.35),
            color: _colors[rng.nextInt(_colors.length)],
            tilt: rng.nextDouble() * math.pi * 2,
            tiltSpin: (rng.nextDouble() - 0.5) * 0.3,
            flip: rng.nextDouble() * math.pi * 2,
            flipSpeed: 0.12 + rng.nextDouble() * 0.22,
            wobble: rng.nextDouble() * math.pi * 2,
            wobbleSpeed: 0.05 + rng.nextDouble() * 0.06,
            wobbleStrength: 0.5 + rng.nextDouble() * 1.4,
            delay: cannon.delay,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _ConfettiPainter(
          particles: _particles,
          t: _controller.value,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _Particle {
  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.w,
    required this.h,
    required this.color,
    required this.tilt,
    required this.tiltSpin,
    required this.flip,
    required this.flipSpeed,
    required this.wobble,
    required this.wobbleSpeed,
    required this.wobbleStrength,
    required this.delay,
  });

  final double x;
  final double y;
  final double vx;
  final double vy;
  final double w;
  final double h;
  final Color color;
  final double tilt;
  final double tiltSpin;

  double flip;
  final double flipSpeed;
  final double wobble;
  final double wobbleSpeed;
  final double wobbleStrength;
  final double delay;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.particles, required this.t});

  final List<_Particle> particles;
  final double t; // 0..1 over 3.2 s

  static const _gravity = 0.38;
  static const _dragX = 0.972;
  static const _dragY = 0.994;
  static const _tailFade = 0.82; // last ~18 % fades out

  @override
  void paint(Canvas canvas, Size size) {
    final frames = t * 192; // 60fps * 3.2s
    if (t <= 0 || t >= 1) {
      return;
    }
    final opacity = t < _tailFade ? 1.0 : ((1 - t) / (1 - _tailFade)).clamp(0.0, 1.0);
    for (final p in particles) {
      final local = frames - p.delay * 192;
      if (local <= 0) {
        continue;
      }
      // Investigate the trajectory with a lightweight closed form.
      var x = p.x;
      var y = p.y;
      var vx = p.vx;
      var vy = p.vy;
      for (var i = 0; i < local; i++) {
        vx *= _dragX;
        vy = vy * _dragY + _gravity;
        x += vx + math.sin(p.wobble + i * p.wobbleSpeed) * p.wobbleStrength * 0.2;
        y += vy;
      }
      if (y > size.height + 30) {
        continue;
      }
      final flip = p.flip + local * p.flipSpeed;
      final squash = math.cos(flip).abs().clamp(0.2, 1.0);
      final tilt = p.tilt + local * p.tiltSpin;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(tilt);
      canvas.scale(1, squash);
      final paint = Paint()
        ..color = p.color.withValues(alpha: opacity);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: p.w, height: p.h),
          const Radius.circular(1),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
