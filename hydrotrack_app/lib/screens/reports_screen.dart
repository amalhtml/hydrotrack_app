import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_state.dart';
import '../theme/aquapulse_theme.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool weekly = true;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final values = weekly
            ? [1950, 2100, 1450, 2250, 2050, 1600, 1320]
            : [1800, 1950, 2050, 1890];
        final labels = weekly
            ? ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
            : ['W1', 'W2', 'W3', 'W4'];
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.maybePop(context),
            ),
            title: const Text('Reports'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AquaPulseColors.seafoamPale,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AquaPulseColors.oceanLight),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _ReportTab(
                        label: 'Weekly',
                        selected: weekly,
                        onTap: () => setState(() => weekly = true),
                      ),
                    ),
                    Expanded(
                      child: _ReportTab(
                        label: 'Monthly',
                        selected: !weekly,
                        onTap: () => setState(() => weekly = false),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                height: 250,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AquaPulseColors.seafoamPale,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AquaPulseColors.oceanLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          weekly ? 'This Week (ml)' : 'This Month (ml)',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text('Goal: ${state.dailyGoal} ml'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(values.length, (index) {
                          final reached = values[index] >= state.dailyGoal;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.bottomCenter,
                                      child: Container(
                                        width: double.infinity,
                                        height: (values[index] / 2500 * 150)
                                            .clamp(30, 150),
                                        decoration: BoxDecoration(
                                          color: reached
                                              ? AquaPulseColors.ocean
                                              : AquaPulseColors.seafoam,
                                          borderRadius:
                                              const BorderRadius.vertical(
                                                top: Radius.circular(12),
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(labels[index]),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.7,
                children: [
                  _Metric(title: 'Daily Average', value: '1,890 ml'),
                  _Metric(title: 'Goal Hit Rate', value: '86%', warm: true),
                  _Metric(title: 'Best Day', value: '2,250 ml'),
                  _Metric(title: 'Total Logged', value: '13.2 L'),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ReportTab extends StatelessWidget {
  const _ReportTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AquaPulseColors.ocean : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AquaPulseColors.oceanDeep,
          ),
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.title, required this.value, this.warm = false});
  final String title;
  final String value;
  final bool warm;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: warm ? AquaPulseColors.cream : AquaPulseColors.seafoamPale,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AquaPulseColors.oceanLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}
