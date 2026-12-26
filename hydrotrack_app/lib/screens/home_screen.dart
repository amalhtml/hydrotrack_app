import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_state.dart';
import '../theme/aquapulse_theme.dart';
import '../widgets/hydration_pet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bubbles;

  @override
  void initState() {
    super.initState();
    _bubbles = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _bubbles.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final total = state.todayTotal;
        final progress = total / state.dailyGoal;
        final percent = (progress * 100).clamp(0, 100).round();
        final remaining = (state.dailyGoal - total).clamp(0, state.dailyGoal);
        return Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'reference/stitch_aquapulse_underwater_tracker/aquapulse_home/images/image_1.png',
                  fit: BoxFit.cover,
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _HomeBubblesPainter(_bubbles)),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _Pill(
                            color: AquaPulseColors.cream,
                            border: AquaPulseColors.creamWarm,
                            child: Text(
                              '🔥 ${state.currentStreak} day streak',
                              style: const TextStyle(
                                color: AquaPulseColors.oceanDeep,
                              ),
                            ),
                          ),
                          _Pill(
                            color: AquaPulseColors.mist.withValues(alpha: .85),
                            border: AquaPulseColors.oceanLight,
                            child: Text(
                              '🏅 Pearl Diver   ${state.claimedRewards.length}',
                              style: const TextStyle(
                                color: AquaPulseColors.oceanDeep,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AquaPulseColors.mist.withValues(alpha: .82),
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(color: AquaPulseColors.oceanLight),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '$total ml',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge,
                                  ),
                                ),
                                Text(
                                  '/ ${state.dailyGoal} ml',
                                  style: const TextStyle(
                                    color: AquaPulseColors.oceanDark,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _Pill(
                                  color: AquaPulseColors.cream,
                                  border: AquaPulseColors.creamWarm,
                                  child: Text('$percent%'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: progress.clamp(0, 1),
                                minHeight: 10,
                                backgroundColor: AquaPulseColors.seafoamPale,
                                color: AquaPulseColors.ocean,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                remaining == 0
                                    ? 'Daily goal reached!'
                                    : '$remaining ml left today',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _Pill(
                              color: AquaPulseColors.cream.withValues(
                                alpha: .9,
                              ),
                              border: AquaPulseColors.creamWarm,
                              child: Text(_stageLabel(state.petStage)),
                            ),
                            const SizedBox(height: 4),
                            HydrationPet(
                              progress: progress,
                              stage: state.petStage,
                              reactionVersion: state.petReactionVersion,
                              goalCelebrationVersion:
                                  state.goalCelebrationVersion,
                              evolutionVersion: state.evolutionVersion,
                              accessory: state.accessory,
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: AquaPulseColors.mist,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(_petMessage(progress)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _stageLabel(int stage) => switch (stage) {
    1 => 'Stage 1 · Coral Hatchling',
    2 => 'Stage 2 · Pearl Diver',
    _ => 'Stage 3 · Reef Guardian',
  };

  String _petMessage(double progress) {
    if (progress < .3) return 'Pip is a little sleepy...';
    if (progress < .6) return 'Pip is waking up!';
    if (progress < 1) return 'Pip is swimming happily!';
    return 'Pip is celebrating!';
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.color, required this.border, required this.child});
  final Color color;
  final Color border;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(fontWeight: FontWeight.w600),
        child: child,
      ),
    );
  }
}

class _HomeBubblesPainter extends CustomPainter {
  _HomeBubblesPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    const bubbles = [
      (x: .06, y: .47, radius: 5.0, speed: .8),
      (x: .95, y: .29, radius: 8.0, speed: 1.0),
      (x: .10, y: .34, radius: 7.0, speed: .65),
      (x: .93, y: .55, radius: 9.0, speed: 1.15),
      (x: .17, y: .62, radius: 5.0, speed: .9),
      (x: .85, y: .68, radius: 6.0, speed: .7),
      (x: .04, y: .72, radius: 8.0, speed: .55),
      (x: .89, y: .4, radius: 4.0, speed: 1.25),
    ];
    for (final bubble in bubbles) {
      final phase = animation.value * 2 * math.pi * bubble.speed;
      final center = Offset(
        size.width * bubble.x + 3 * math.sin(phase),
        size.height * bubble.y + 5 * math.cos(phase),
      );
      canvas.drawCircle(
        center,
        bubble.radius,
        Paint()..color = AquaPulseColors.mist.withValues(alpha: .38),
      );
      canvas.drawCircle(
        center,
        bubble.radius,
        Paint()
          ..color = AquaPulseColors.seafoamPale.withValues(alpha: .75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HomeBubblesPainter oldDelegate) => false;
}
