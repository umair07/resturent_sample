import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'order_decision_prototype.dart';
import '../widget/widget_screen.dart';

class SpiceScreen extends StatelessWidget {
  const SpiceScreen({
    super.key,
    required this.orderCount,
    required this.selected,
    required this.onBackToIntro,
    required this.onNext,
  });

  static const routeName = '/spice';

  final int orderCount;
  final SpiceLevel? selected;
  final VoidCallback onBackToIntro;
  final ValueChanged<SpiceLevel> onNext;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Spice level'),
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
                StepProgress(current: 1, total: 3),
                const SizedBox(height: 18),
                Text(
                  'How spicy do you want it?',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                ChoiceCard(
                  title: 'Mild',
                  subtitle: 'Gentle flavor, family-friendly',
                  selected: selected == SpiceLevel.mild,
                  onTap: () => onNext(SpiceLevel.mild),
                ),
                const SizedBox(height: 12),
                ChoiceCard(
                  title: 'Medium',
                  subtitle: 'Comfortable heat',
                  selected: selected == SpiceLevel.medium,
                  onTap: () => onNext(SpiceLevel.medium),
                ),
                const SizedBox(height: 12),
                ChoiceCard(
                  title: 'Hot',
                  subtitle: 'Bold spice and extra bite',
                  selected: selected == SpiceLevel.hot,
                  onTap: () => onNext(SpiceLevel.hot),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: onBackToIntro,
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
