import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_state.dart';
import '../theme/aquapulse_theme.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  final time = TextEditingController(text: '06:30 PM');
  final label = TextEditingController(text: 'Evening stretch');
  final schedules = <String, bool>{
    'Morning Kickoff': true,
    'Midday Library Refill': true,
    'Afternoon Boost': true,
    'Quiet Hours (Sleep Mode)': true,
  };

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final options = [60, 90, 120];
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.maybePop(context),
            ),
            title: const Text('Reminders'),
            actions: [
              TextButton.icon(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Reminder test sent')),
                ),
                icon: const Icon(Icons.notifications_active),
                label: const Text('Test'),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Recurring Interval',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AquaPulseColors.seafoamPale,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AquaPulseColors.oceanLight),
                ),
                child: Row(
                  children: options.map((minutes) {
                    final selected = state.reminderInterval == minutes;
                    return Expanded(
                      child: InkWell(
                        onTap: () => state.setReminderInterval(minutes),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected
                                ? AquaPulseColors.ocean
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            minutes == 60
                                ? '1 hour'
                                : '${minutes ~/ 60}.${minutes % 60 == 30 ? '5' : '0'} hours',
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : AquaPulseColors.oceanDark,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Campus Schedules',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...schedules.keys.map(
                (name) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AquaPulseColors.mist,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AquaPulseColors.oceanLight),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              name == 'Morning Kickoff'
                                  ? '08:00 AM · Before first lecture'
                                  : name == 'Midday Library Refill'
                                  ? '01:00 PM · Study break'
                                  : name == 'Afternoon Boost'
                                  ? '04:15 PM · Lab / Gym prep'
                                  : '10:30 PM · 07:30 AM',
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: schedules[name]!,
                        onChanged: (value) =>
                            setState(() => schedules[name] = value),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Add Custom Time',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: time,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.access_time),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: label,
                      decoration: const InputDecoration(hintText: 'Label'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: () {
                    setState(() => schedules[label.text] = true);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Saved ${time.text} reminder')),
                    );
                  },
                  style: FilledButton.styleFrom(shape: const StadiumBorder()),
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
