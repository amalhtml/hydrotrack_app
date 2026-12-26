import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_state.dart';
import '../theme/aquapulse_theme.dart';

class WaterLoggingScreen extends StatefulWidget {
  const WaterLoggingScreen({super.key});

  @override
  State<WaterLoggingScreen> createState() => _WaterLoggingScreenState();
}

class _WaterLoggingScreenState extends State<WaterLoggingScreen> {
  final custom = TextEditingController();

  @override
  void dispose() {
    custom.dispose();
    super.dispose();
  }

  Future<void> editEntry(BuildContext context, HydrationEntry entry) async {
    final controller = TextEditingController(text: entry.ml.toString());
    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit water amount'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(suffixText: 'ml'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, int.tryParse(controller.text)),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null && result > 0 && context.mounted) {
      await context.read<AppState>().editEntry(entry.id, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final remaining = (state.dailyGoal - state.todayTotal).clamp(
          0,
          state.dailyGoal,
        );
        final presets = [
          (150, 'Small Sip', Icons.water_drop),
          (250, 'Campus Glass', Icons.local_drink),
          (350, 'Thermos Mug', Icons.coffee),
          (500, 'Water Bottle', Icons.water),
        ];
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.maybePop(context),
            ),
            title: const Text('Water Logging'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Chip(
                  avatar: const Icon(Icons.cloud_done, size: 18),
                  label: Text(state.synced ? 'Synced' : 'Offline'),
                  backgroundColor: AquaPulseColors.cream,
                  side: BorderSide.none,
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AquaPulseColors.seafoamPale,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: AquaPulseColors.oceanLight),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Today's Total"),
                          Text(
                            '${state.todayTotal} ml / ${state.dailyGoal} ml',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            remaining == 0
                                ? 'Daily goal reached!'
                                : '$remaining ml remaining',
                          ),
                        ],
                      ),
                    ),
                    const CircleAvatar(
                      radius: 32,
                      backgroundColor: AquaPulseColors.mist,
                      child: Icon(
                        Icons.pets,
                        size: 38,
                        color: AquaPulseColors.ocean,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Quick Presets',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.9,
                children: presets.map((preset) {
                  return InkWell(
                    onTap: () => state.addEntry(preset.$1, preset.$2),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AquaPulseColors.mist,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AquaPulseColors.oceanLight),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AquaPulseColors.seafoam,
                            child: Icon(
                              preset.$3,
                              color: AquaPulseColors.ocean,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '+${preset.$1} ml',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(preset.$2),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              Text(
                'Custom Amount',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: custom,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: 'e.g. 400 ml',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      final ml = int.tryParse(custom.text);
                      if (ml == null || ml < 25 || ml > 2000) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Enter an amount from 25 to 2000 ml'),
                          ),
                        );
                        return;
                      }
                      state.addEntry(ml, 'Custom Amount');
                      custom.clear();
                    },
                    style: FilledButton.styleFrom(shape: const StadiumBorder()),
                    child: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Today's Entries",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text('${state.entries.length} entries'),
                ],
              ),
              const SizedBox(height: 8),
              ...state.entries.reversed.map(
                (entry) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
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
                            Text(
                              '${entry.ml} ml',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${entry.label} · ${TimeOfDay.fromDateTime(entry.time).format(context)}',
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => editEntry(context, entry),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => state.deleteEntry(entry.id),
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
}
