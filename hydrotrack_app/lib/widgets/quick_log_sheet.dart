import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_state.dart';
import '../theme/aquapulse_theme.dart';
import 'hydration_pet.dart';

Future<bool> showQuickLogSheet(BuildContext context) async {
  return await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: AquaPulseColors.mist,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        builder: (_) => const _QuickLogSheet(),
      ) ??
      false;
}

class _QuickLogSheet extends StatefulWidget {
  const _QuickLogSheet();

  @override
  State<_QuickLogSheet> createState() => _QuickLogSheetState();
}

class _QuickLogSheetState extends State<_QuickLogSheet> {
  final _customAmount = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _customAmount.dispose();
    super.dispose();
  }

  Future<void> _log(int amount, String label) async {
    setState(() => _saving = true);
    try {
      await context.read<AppState>().addEntry(amount, label);
      if (mounted) Navigator.of(context).pop(false);
    } catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save this water entry: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * .82;
    final amounts = [
      (150, 'Small Sip', Icons.water_drop),
      (250, 'Campus Glass', Icons.local_drink),
      (350, 'Thermos Mug', Icons.coffee),
      (500, 'Water Bottle', Icons.water),
    ];

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AquaPulseColors.oceanLight,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Quick Log',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AquaPulseColors.seafoamPale,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AquaPulseColors.oceanLight),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${state.todayTotal} / ${state.dailyGoal} ml',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            '${(state.dailyGoal - state.todayTotal).clamp(0, state.dailyGoal)} ml remaining',
                          ),
                        ],
                      ),
                    ),
                    HydrationPet(
                      progress: state.todayTotal / state.dailyGoal,
                      stage: state.petStage,
                      reactionVersion: state.petReactionVersion,
                      goalCelebrationVersion: state.goalCelebrationVersion,
                      evolutionVersion: state.evolutionVersion,
                      accessory: state.accessory,
                      width: 110,
                      height: 106,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Quick Presets',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: amounts.map((amount) {
                  return SizedBox(
                    width: (MediaQuery.sizeOf(context).width - 44) / 2,
                    child: OutlinedButton.icon(
                      onPressed: _saving
                          ? null
                          : () => _log(amount.$1, amount.$2),
                      icon: Icon(amount.$3, size: 19),
                      label: Text('+${amount.$1} ml'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        foregroundColor: AquaPulseColors.oceanDeep,
                        side: const BorderSide(
                          color: AquaPulseColors.oceanLight,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Text(
                'Custom Amount',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customAmount,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: 'e.g. 400 ml',
                        suffixText: 'ml',
                      ),
                      onSubmitted: (_) => _submitCustom(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _saving ? null : _submitCustom,
                    style: FilledButton.styleFrom(shape: const StadiumBorder()),
                    child: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => Navigator.of(context).pop(true),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Open Full Log'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitCustom() async {
    final amount = int.tryParse(_customAmount.text);
    if (amount == null || amount < 25 || amount > 2000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter an amount from 25 to 2000 ml')),
      );
      return;
    }
    await _log(amount, 'Custom Amount');
  }
}
