import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_state.dart';
import '../theme/aquapulse_theme.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final now = DateTime.now();
        final first = DateTime(now.year, now.month, 1);
        final days = DateUtils.getDaysInMonth(now.year, now.month);
        final selected = 25;
        final selectedEntries = state.entries;
        final selectedTotal = selectedEntries.fold(
          0,
          (sum, entry) => sum + entry.ml,
        );
        return Scaffold(
          appBar: AppBar(title: const Text('History')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AquaPulseColors.seafoamPale,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AquaPulseColors.oceanLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_monthName(now.month)} ${now.year}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: const [
                        Text('M'),
                        Text('T'),
                        Text('W'),
                        Text('T'),
                        Text('F'),
                        Text('S'),
                        Text('S'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: 6,
                            crossAxisSpacing: 6,
                          ),
                      itemCount: first.weekday - 1 + days,
                      itemBuilder: (context, index) {
                        final dayIndex = index - (first.weekday - 2);
                        if (dayIndex < 1 || dayIndex > days) {
                          return const SizedBox();
                        }
                        final isSelected = dayIndex == selected;
                        return Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? AquaPulseColors.ocean
                                : AquaPulseColors.mist,
                          ),
                          child: Text(
                            '$dayIndex',
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : AquaPulseColors.oceanDeep,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_monthName(now.month)} $selected · ${selectedTotal == 0 ? state.todayTotal : selectedTotal} ml',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Chip(
                    label: Text(
                      '${(state.todayTotal / state.dailyGoal * 100).clamp(0, 100).round()}%',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...selectedEntries.map(
                (entry) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AquaPulseColors.mist,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AquaPulseColors.oceanLight),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: AquaPulseColors.seafoamPale,
                        child: Icon(
                          Icons.water_drop,
                          color: AquaPulseColors.ocean,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(entry.label),
                            Text(
                              TimeOfDay.fromDateTime(
                                entry.time,
                              ).format(context),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '+${entry.ml} ml',
                        style: const TextStyle(
                          color: AquaPulseColors.ocean,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _monthName(int month) {
    const names = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return names[month - 1];
  }
}
