import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'order_decision_prototype.dart';
import '../widget/widget_screen.dart';

class PortionScreen extends StatelessWidget {
  const PortionScreen({
    super.key,
    required this.orderCount,
    required this.selected,
    required this.onBackToSpice,
    required this.onNext,
  });

  static const routeName = '/portion';

  final int orderCount;
  final PortionSize? selected;
  final VoidCallback onBackToSpice;
  final ValueChanged<PortionSize> onNext;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Portion size'),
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
                StepProgress(current: 2, total: 3),
                const SizedBox(height: 18),
                Text(
                  'What size should your meal be?',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                ChoiceCard(
                  title: 'Small',
                  subtitle: 'Light and quick',
                  selected: selected == PortionSize.small,
                  onTap: () => onNext(PortionSize.small),
                ),
                const SizedBox(height: 12),
                ChoiceCard(
                  title: 'Regular',
                  subtitle: 'Balanced and filling',
                  selected: selected == PortionSize.regular,
                  onTap: () => onNext(PortionSize.regular),
                ),
                const SizedBox(height: 12),
                ChoiceCard(
                  title: 'Large',
                  subtitle: 'Big appetite mode',
                  selected: selected == PortionSize.large,
                  onTap: () => onNext(PortionSize.large),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: onBackToSpice,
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
