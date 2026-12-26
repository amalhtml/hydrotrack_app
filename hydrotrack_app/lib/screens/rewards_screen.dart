import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_state.dart';
import '../theme/aquapulse_theme.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final offers = [
          (
            'Campus Coffee Co.',
            'Free Reusable Cup Refill',
            'Show your student ID and code at the Student Union cafe.',
            150,
            true,
          ),
          (
            'University Bookstore',
            '20% Off Insulated Bottles',
            'Valid on all campus-branded reusable bottles this semester.',
            250,
            true,
          ),
          (
            'Campus Rec Center',
            '2-for-1 Berry Smoothie Pass',
            'Unlocks when you reach a 14-day hydration streak.',
            500,
            false,
          ),
        ];
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.maybePop(context),
            ),
            title: const Text('Campus Rewards'),
            actions: [
              Chip(
                avatar: const Icon(Icons.stars, size: 18),
                label: Text('${state.points} pts'),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: offers.map((offer) {
              final claimed = state.claimedRewards.contains(offer.$2);
              final enough = state.points >= offer.$4;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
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
                          offer.$1,
                          style: const TextStyle(color: AquaPulseColors.ocean),
                        ),
                        Chip(label: Text('${offer.$4} Pearls')),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      offer.$2,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(offer.$3),
                    const SizedBox(height: 10),
                    if (!offer.$5)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AquaPulseColors.seafoam,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        alignment: Alignment.center,
                        child: const Text('Need 80 more Pearls'),
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: claimed || !enough
                              ? null
                              : () => state.claimReward(offer.$4, offer.$2),
                          style: FilledButton.styleFrom(
                            shape: const StadiumBorder(),
                            minimumSize: const Size.fromHeight(48),
                          ),
                          child: Text(claimed ? 'Claimed' : 'Claim Offer'),
                        ),
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
