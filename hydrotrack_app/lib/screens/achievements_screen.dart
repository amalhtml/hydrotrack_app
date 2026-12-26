import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_state.dart';
import '../theme/aquapulse_theme.dart';
import 'rewards_screen.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  String filter = 'All';

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final challenges =
            [
              (
                'Daily',
                'Easy',
                'Ends in 6h',
                'Water First',
                'Drink a glass of water before morning coffee.',
                40,
                1.0,
                'Seafoam Bow',
              ),
              (
                'Daily',
                'Easy',
                'Ends tonight',
                'Daily Water Logging',
                'Log 4 steady sips spaced across your day.',
                30,
                .75,
                null,
              ),
              (
                'Weekly',
                'Medium',
                '2 days left',
                'No Sugary Drinks',
                'Swap soda for water or herbal tea for 7 days.',
                120,
                .71,
                'Shell Pack',
              ),
              (
                'Limited',
                'Balanced',
                'Ends Dec 31',
                '7-Day Hydration Streak',
                'Reach your balanced daily goal 7 days in a row.',
                180,
                1.0,
                'Pearl Crown',
              ),
            ].where((challenge) {
              if (filter == 'All') return true;
              if (filter == 'Limited') return challenge.$1 == 'Limited';
              return challenge.$1 == filter;
            }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Achievements'),
            actions: [
              Chip(
                avatar: const Icon(Icons.stars, size: 18),
                label: Text('${state.points} pts'),
              ),
              IconButton(
                icon: const Icon(Icons.redeem),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const RewardsScreen()),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'My Streaks',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _StreakCard(
                      title: 'Current Streak',
                      value: '${state.currentStreak} days',
                      warm: true,
                      icon: Icons.local_fire_department,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StreakCard(
                      title: 'Longest Streak',
                      value: '${state.longestStreak} days',
                      icon: Icons.military_tech,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Challenges',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['All', 'Daily', 'Weekly', 'Limited'].map((name) {
                    final selected = filter == name;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(name),
                        selected: selected,
                        onSelected: (_) => setState(() => filter = name),
                        selectedColor: AquaPulseColors.ocean,
                        labelStyle: TextStyle(
                          color: selected
                              ? Colors.white
                              : AquaPulseColors.oceanDeep,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
              ...challenges.map(
                (challenge) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: challenge.$1 == 'Limited'
                        ? AquaPulseColors.cream.withValues(alpha: .45)
                        : AquaPulseColors.mist,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: challenge.$1 == 'Limited'
                          ? AquaPulseColors.creamWarm
                          : AquaPulseColors.oceanLight,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${challenge.$1} · ${challenge.$2}  ·  ${challenge.$3}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                Text(
                                  challenge.$4,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(challenge.$5),
                              ],
                            ),
                          ),
                          Chip(label: Text('+${challenge.$6} pts')),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: challenge.$7,
                          minHeight: 8,
                          backgroundColor: AquaPulseColors.seafoamPale,
                          color: AquaPulseColors.ocean,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (challenge.$8 != null)
                            FilledButton(
                              onPressed: () => state.claimChallenge(
                                challenge.$6,
                                challenge.$8!,
                              ),
                              style: FilledButton.styleFrom(
                                shape: const StadiumBorder(),
                              ),
                              child: const Text('Claim Reward'),
                            )
                          else
                            const Text(
                              'Joined',
                              style: TextStyle(color: AquaPulseColors.ocean),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AquaPulseColors.seafoamPale,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AquaPulseColors.oceanLight),
                ),
                child: Column(
                  children: [
                    const Text('Friendly Reef Leaderboard'),
                    const SizedBox(height: 8),
                    _Leader('1. Maya Lin (You)', '${state.points} pts', true),
                    _Leader('2. Leo Tran', '395 pts', false),
                    _Leader('3. Priya Kapoor', '360 pts', false),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Badge Collection',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 2.5,
                children: const [
                  _Badge(
                    title: 'Early Tide',
                    subtitle: 'Water First',
                    icon: Icons.wb_sunny,
                  ),
                  _Badge(
                    title: 'Pearl Diver',
                    subtitle: '7-day streak',
                    icon: Icons.workspace_premium,
                  ),
                  _Badge(
                    title: 'Study Flow',
                    subtitle: '10L milestone',
                    icon: Icons.school,
                  ),
                  _Badge(
                    title: 'Finals Hero',
                    subtitle: '14-day streak',
                    icon: Icons.lock,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({
    required this.title,
    required this.value,
    required this.icon,
    this.warm = false,
  });
  final String title;
  final String value;
  final IconData icon;
  final bool warm;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: warm ? AquaPulseColors.cream : AquaPulseColors.seafoamPale,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: warm ? AquaPulseColors.creamWarm : AquaPulseColors.oceanLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 4),
              Text(title),
            ],
          ),
          const Spacer(),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

class _Leader extends StatelessWidget {
  const _Leader(this.name, this.points, this.me);
  final String name;
  final String points;
  final bool me;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: me ? AquaPulseColors.cream : AquaPulseColors.mist,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(name), Text(points)],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AquaPulseColors.seafoamPale,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AquaPulseColors.oceanLight),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AquaPulseColors.mist,
            child: Icon(icon),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(subtitle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
