import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'order_decision_prototype.dart';
import '../widget/widget_screen.dart';

class DietScreen extends StatelessWidget {
  const DietScreen({
    super.key,
    required this.orderCount,
    required this.selected,
    required this.onBackToPortion,
    required this.onNext,
  });

  static const routeName = '/diet';

  final int orderCount;
  final DietPreference? selected;
  final VoidCallback onBackToPortion;
  final ValueChanged<DietPreference> onNext;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diet preference'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (orderCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Chip(
                label: Text('$orderCount'),
                side: BorderSide(color: Theme.of(context).colorScheme.primary),
              ),
            ),
        ],
      ),
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StepProgress(current: 3, total: 3),
                const SizedBox(height: 18),
                Text(
                  'What are you in the mood for?',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                ChoiceCard(
                  title: 'Vegetarian',
                  subtitle: 'No meat/seafood',
                  selected: selected == DietPreference.vegetarian,
                  onTap: () => onNext(DietPreference.vegetarian),
                ),
                const SizedBox(height: 12),
                ChoiceCard(
                  title: 'Non-veg',
                  subtitle: 'Meat or seafood',
                  selected: selected == DietPreference.nonVegetarian,
                  onTap: () => onNext(DietPreference.nonVegetarian),
                ),
                const SizedBox(height: 12),
                ChoiceCard(
                  title: 'Any',
                  subtitle: 'Surprise me',
                  selected: selected == DietPreference.any,
                  onTap: () => onNext(DietPreference.any),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: onBackToPortion,
                    child: const Text('Back'),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
