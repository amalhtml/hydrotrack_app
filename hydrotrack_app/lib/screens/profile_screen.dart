import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_state.dart';
import '../theme/aquapulse_theme.dart';
import 'reminders_screen.dart';
import 'reports_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final goal = TextEditingController(text: '2000');

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        goal.text = state.dailyGoal.toString();
        final email = Firebase.apps.isEmpty
            ? 'maya.lin@pacific.edu'
            : FirebaseAuth.instance.currentUser?.email ??
                  'maya.lin@pacific.edu';
        return Scaffold(
          appBar: AppBar(
            title: const Text('Profile & Settings'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Chip(
                  avatar: const Icon(Icons.cloud_done, size: 18),
                  label: Text(state.synced ? 'Synced' : 'Offline'),
                  backgroundColor: AquaPulseColors.mist,
                  side: BorderSide.none,
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AquaPulseColors.seafoamPale,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AquaPulseColors.oceanLight),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 36,
                      backgroundColor: AquaPulseColors.seafoam,
                      child: Icon(
                        Icons.pets,
                        size: 38,
                        color: AquaPulseColors.oceanDeep,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(email),
                          Text('Companion: Pip (${state.accessory})'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AquaPulseColors.mist,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AquaPulseColors.oceanLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Goal',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: goal,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () {
                            final value = int.tryParse(goal.text);
                            if (value == null || value < 500 || value > 5000) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Goal must be from 500 to 5000 ml',
                                  ),
                                ),
                              );
                              return;
                            }
                            state.setGoal(value);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Daily goal updated'),
                              ),
                            );
                          },
                          style: FilledButton.styleFrom(
                            shape: const StadiumBorder(),
                          ),
                          child: const Text('Update'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _SettingTile(
                icon: Icons.notifications,
                title: 'Reminders & Schedules',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const RemindersScreen()),
                ),
              ),
              _SettingTile(
                icon: Icons.sync,
                title: 'Offline Data & Resync',
                subtitle: 'All records backed up locally',
                onTap: () => state.syncToFirebase(),
              ),
              _SettingTile(
                icon: Icons.bar_chart,
                title: 'Hydration Reports',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ReportsScreen()),
                ),
              ),
              _SettingTile(
                icon: Icons.logout,
                title: 'Log Out',
                warm: true,
                onTap: () async => FirebaseAuth.instance.signOut(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.warm = false,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool warm;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: warm ? AquaPulseColors.cream : AquaPulseColors.mist,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: warm ? AquaPulseColors.creamWarm : AquaPulseColors.oceanLight,
        ),
      ),
      child: ListTile(
        leading: Icon(icon, color: AquaPulseColors.ocean),
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
