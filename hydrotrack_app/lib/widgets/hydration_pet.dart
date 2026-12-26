import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/aquapulse_theme.dart';

class HydrationPet extends StatefulWidget {
  const HydrationPet({
    super.key,
    required this.progress,
    required this.stage,
    required this.reactionVersion,
    required this.goalCelebrationVersion,
    required this.evolutionVersion,
    required this.accessory,
    this.width = 220,
    this.height = 210,
  });

  final double progress;
  final int stage;
  final int reactionVersion;
  final int goalCelebrationVersion;
  final int evolutionVersion;
  final String accessory;
  final double width;
  final double height;

  @override
  State<HydrationPet> createState() => _HydrationPetState();
}

class _HydrationPetState extends State<HydrationPet>
    with TickerProviderStateMixin {
  late final AnimationController _idle;
  late final AnimationController _reaction;
  late final AnimationController _celebration;

  @override
  void initState() {
    super.initState();
    _idle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();
    _reaction = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _celebration = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void didUpdateWidget(covariant HydrationPet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reactionVersion != oldWidget.reactionVersion) {
      _reaction.forward(from: 0);
    }
    if (widget.goalCelebrationVersion != oldWidget.goalCelebrationVersion ||
        widget.evolutionVersion != oldWidget.evolutionVersion) {
      _celebration.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _idle.dispose();
    _reaction.dispose();
    _celebration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.progress.clamp(0.0, 1.0);
    final mood = progress < .3
        ? PetMood.sleepy
        : progress < .6
        ? PetMood.waking
        : progress < 1
        ? PetMood.happy
        : PetMood.grinning;
    final moodLabel = switch (mood) {
      PetMood.sleepy => 'sleepy',
      PetMood.waking => 'waking up',
      PetMood.happy => 'happy',
      PetMood.grinning => 'celebrating',
    };

    return Semantics(
      label: 'Pip is $moodLabel, evolution stage ${widget.stage}',
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: AnimatedBuilder(
          animation: Listenable.merge([_idle, _reaction, _celebration]),
          builder: (context, child) {
            final idleAmplitude = switch (mood) {
              PetMood.sleepy => 2.0,
              PetMood.waking => 4.0,
              PetMood.happy => 6.0,
              PetMood.grinning => 6.0,
            };
            final idleOffset =
                math.sin(_idle.value * math.pi * 2) * idleAmplitude;
            final reactionOffset = -math.sin(_reaction.value * math.pi) * 18;
            final celebrationOffset =
                -math.sin(_celebration.value * math.pi * 4) *
                13 *
                (1 - _celebration.value);
            final spin = _celebration.isAnimating
                ? math.sin(_celebration.value * math.pi * 4) * .05
                : 0.0;
            return Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                CustomPaint(
                  size: Size(widget.width, widget.height),
                  painter: _FloatingBubblesPainter(_idle),
                ),
                Transform.translate(
                  offset: Offset(
                    0,
                    idleOffset + reactionOffset + celebrationOffset,
                  ),
                  child: Transform.rotate(
                    angle: spin,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 320),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(scale: animation, child: child),
                      ),
                      child: CustomPaint(
                        key: ValueKey(
                          '${mood.name}-${widget.stage}-${widget.accessory}',
                        ),
                        size: Size(widget.width, widget.height),
                        painter: _AxolotlPainter(
                          mood: mood,
                          stage: widget.stage,
                          accessory: widget.accessory,
                          blink: _idle.value > .93,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_celebration.isAnimating || _reaction.isAnimating)
                  Positioned(
                    top: 8,
                    right: 12,
                    child: Opacity(
                      opacity: _celebration.isAnimating
                          ? 1 - _celebration.value * .55
                          : 1 - _reaction.value,
                      child: Transform.scale(
                        scale: _celebration.isAnimating
                            ? .8 + _celebration.value * .35
                            : 1 + _reaction.value * .3,
                        child: const Icon(
                          Icons.auto_awesome,
                          color: AquaPulseColors.cream,
                          size: 30,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

enum PetMood { sleepy, waking, happy, grinning }

class _AxolotlPainter extends CustomPainter {
  const _AxolotlPainter({
    required this.mood,
    required this.stage,
    required this.accessory,
    required this.blink,
  });

  final PetMood mood;
  final int stage;
  final String accessory;
  final bool blink;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 240, size.height / 220);

    final outline = Paint()
      ..color = AquaPulseColors.oceanDeep
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final bodyColor = stage >= 3
        ? AquaPulseColors.oceanLight
        : stage == 2
        ? const Color(0xFF8DDDD8)
        : AquaPulseColors.seafoam;
    final body = Paint()..color = bodyColor;
    final belly = Paint()..color = AquaPulseColors.cream;
    final dark = Paint()..color = AquaPulseColors.oceanDeep;
    final cheek = Paint()..color = AquaPulseColors.cream;
    final scale = stage >= 3
        ? 1.12
        : stage == 2
        ? 1.05
        : 1.0;

    final tail = Path()
      ..moveTo(164, 141)
      ..quadraticBezierTo(207, 146, 214, 117)
      ..quadraticBezierTo(222, 91, 198, 101)
      ..quadraticBezierTo(180, 111, 168, 133)
      ..close();
    canvas.drawPath(tail, body);
    canvas.drawPath(tail, outline);
    canvas.drawArc(
      const Rect.fromLTWH(185, 106, 27, 30),
      -.9,
      1.6,
      false,
      Paint()
        ..color = AquaPulseColors.ocean
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    final bodyRect = Rect.fromCenter(
      center: const Offset(110, 116),
      width: 132 * scale,
      height: 96 * scale,
    );

    for (var side = 0; side < 2; side++) {
      final direction = side == 0 ? -1.0 : 1.0;
      final root = Offset(
        side == 0 ? bodyRect.left + 4 : bodyRect.right - 4,
        86,
      );
      for (var gill = 0; gill < 3; gill++) {
        final path = Path()
          ..moveTo(root.dx, root.dy + gill * 13)
          ..cubicTo(
            root.dx + direction * 24,
            root.dy - 13 + gill * 13,
            root.dx + direction * 36,
            root.dy - 3 + gill * 13,
            root.dx + direction * 30,
            root.dy + 8 + gill * 13,
          );
        canvas.drawPath(path, body);
        canvas.drawPath(path, outline);
      }
    }

    canvas.drawOval(bodyRect, body);
    canvas.drawOval(bodyRect, outline);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(bodyRect.center.dx, bodyRect.center.dy + 30),
        width: bodyRect.width * .53,
        height: bodyRect.height * .47,
      ),
      belly,
    );

    if (stage >= 2) {
      final spots = Paint()..color = AquaPulseColors.seafoamPale;
      canvas
        ..drawCircle(Offset(bodyRect.left + 24, bodyRect.top + 25), 5, spots)
        ..drawCircle(Offset(bodyRect.right - 24, bodyRect.top + 27), 5, spots)
        ..drawCircle(
          Offset(bodyRect.left + 18, bodyRect.center.dy + 3),
          3,
          spots,
        )
        ..drawCircle(
          Offset(bodyRect.right - 18, bodyRect.center.dy + 3),
          3,
          spots,
        );
    }

    final eyeY = bodyRect.center.dy - 7;
    final leftEye = Offset(bodyRect.center.dx - 26, eyeY);
    final rightEye = Offset(bodyRect.center.dx + 26, eyeY);
    if (mood == PetMood.sleepy || blink) {
      for (final eye in [leftEye, rightEye]) {
        final closedEye = Path()
          ..moveTo(eye.dx - 6, eye.dy)
          ..quadraticBezierTo(eye.dx, eye.dy + 5, eye.dx + 6, eye.dy);
        canvas.drawPath(closedEye, outline);
      }
      if (mood == PetMood.sleepy && !blink) {
        final zPaint = TextPainter(
          text: const TextSpan(
            text: 'zZ',
            style: TextStyle(
              color: AquaPulseColors.oceanDeep,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        zPaint.paint(canvas, Offset(bodyRect.right - 2, bodyRect.top - 15));
      }
    } else {
      final eyeSize = mood == PetMood.grinning ? 6.5 : 5.5;
      canvas
        ..drawCircle(leftEye, eyeSize, dark)
        ..drawCircle(rightEye, eyeSize, dark)
        ..drawCircle(
          leftEye.translate(-1.5, -2),
          1.7,
          Paint()..color = Colors.white,
        )
        ..drawCircle(
          rightEye.translate(-1.5, -2),
          1.7,
          Paint()..color = Colors.white,
        );
    }

    canvas
      ..drawOval(
        Rect.fromCenter(
          center: Offset(bodyRect.center.dx - 42, eyeY + 15),
          width: 15,
          height: 8,
        ),
        cheek,
      )
      ..drawOval(
        Rect.fromCenter(
          center: Offset(bodyRect.center.dx + 42, eyeY + 15),
          width: 15,
          height: 8,
        ),
        cheek,
      );

    final smile = Path();
    if (mood == PetMood.sleepy) {
      smile
        ..moveTo(bodyRect.center.dx - 8, eyeY + 23)
        ..quadraticBezierTo(
          bodyRect.center.dx,
          eyeY + 19,
          bodyRect.center.dx + 8,
          eyeY + 23,
        );
    } else {
      smile
        ..moveTo(bodyRect.center.dx - 13, eyeY + 20)
        ..cubicTo(
          bodyRect.center.dx - 7,
          eyeY + (mood == PetMood.grinning ? 38 : 33),
          bodyRect.center.dx + 7,
          eyeY + (mood == PetMood.grinning ? 38 : 33),
          bodyRect.center.dx + 13,
          eyeY + 20,
        );
    }
    canvas.drawPath(smile, outline);

    if (mood == PetMood.grinning) {
      final grin = Path()
        ..moveTo(bodyRect.center.dx - 10, eyeY + 26)
        ..quadraticBezierTo(
          bodyRect.center.dx,
          eyeY + 32,
          bodyRect.center.dx + 10,
          eyeY + 26,
        )
        ..close();
      canvas.drawPath(grin, Paint()..color = Colors.white);
    }

    if (stage >= 2) {
      final fin = Path()
        ..moveTo(bodyRect.left + 42, bodyRect.bottom - 5)
        ..quadraticBezierTo(
          bodyRect.left + 23,
          bodyRect.bottom + 25,
          bodyRect.left + 47,
          bodyRect.bottom + 13,
        )
        ..close();
      canvas.drawPath(fin, body);
      canvas.drawPath(fin, outline);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(bodyRect.right - 42, bodyRect.bottom + 5),
          width: 14,
          height: 24,
        ),
        body,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(bodyRect.right - 42, bodyRect.bottom + 5),
          width: 14,
          height: 24,
        ),
        outline,
      );
    }

    _drawAccessory(canvas, bodyRect.center.dx, bodyRect.top, outline);
    canvas.restore();
  }

  void _drawAccessory(
    Canvas canvas,
    double centerX,
    double top,
    Paint outline,
  ) {
    if (accessory.contains('Crown') || stage >= 3) {
      final crown = Path()
        ..moveTo(centerX - 19, top + 3)
        ..lineTo(centerX - 23, top - 16)
        ..lineTo(centerX - 9, top - 7)
        ..lineTo(centerX, top - 23)
        ..lineTo(centerX + 9, top - 7)
        ..lineTo(centerX + 23, top - 16)
        ..lineTo(centerX + 19, top + 3)
        ..close();
      canvas.drawPath(crown, Paint()..color = AquaPulseColors.cream);
      canvas.drawPath(crown, outline);
    } else if (accessory.contains('Bow')) {
      final bowPaint = Paint()..color = AquaPulseColors.cream;
      canvas.drawCircle(Offset(centerX - 19, top + 1), 8, bowPaint);
      canvas.drawCircle(Offset(centerX - 19, top + 1), 8, outline);
      canvas.drawCircle(Offset(centerX - 7, top + 1), 8, bowPaint);
      canvas.drawCircle(Offset(centerX - 7, top + 1), 8, outline);
      canvas.drawCircle(
        Offset(centerX - 13, top + 1),
        4,
        Paint()..color = AquaPulseColors.ocean,
      );
    } else {
      final cap = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(centerX, top + 1),
          width: 46,
          height: 15,
        ),
        const Radius.circular(9),
      );
      canvas.drawRRect(cap, Paint()..color = AquaPulseColors.ocean);
      canvas.drawRRect(cap, outline);
      canvas.drawCircle(
        Offset(centerX, top - 10),
        6,
        Paint()..color = AquaPulseColors.cream,
      );
      canvas.drawCircle(Offset(centerX, top - 10), 6, outline);
    }
  }

  @override
  bool shouldRepaint(covariant _AxolotlPainter oldDelegate) =>
      mood != oldDelegate.mood ||
      stage != oldDelegate.stage ||
      accessory != oldDelegate.accessory ||
      blink != oldDelegate.blink;
}

class _FloatingBubblesPainter extends CustomPainter {
  _FloatingBubblesPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    const bubbles = [
      (x: .12, y: .36, r: 5.0, speed: 1.0),
      (x: .85, y: .31, r: 7.0, speed: .8),
      (x: .18, y: .69, r: 8.0, speed: .65),
      (x: .80, y: .72, r: 5.5, speed: 1.2),
      (x: .36, y: .23, r: 4.0, speed: .9),
      (x: .67, y: .48, r: 4.5, speed: .72),
    ];
    for (final bubble in bubbles) {
      final phase = animation.value * math.pi * 2 * bubble.speed;
      final center = Offset(
        size.width * bubble.x + math.sin(phase) * 3,
        size.height * bubble.y + math.cos(phase) * 5,
      );
      final radius = bubble.r * (1 + math.sin(phase) * .06);
      final paint = Paint()
        ..color = AquaPulseColors.mist.withValues(alpha: .42);
      canvas.drawCircle(center, radius, paint);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = AquaPulseColors.seafoamPale.withValues(alpha: .65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FloatingBubblesPainter oldDelegate) => false;
}
