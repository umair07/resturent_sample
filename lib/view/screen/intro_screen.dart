import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'order_decision_prototype.dart';
import '../widget/widget_screen.dart';

class IntroScreen extends StatelessWidget {
  const IntroScreen({
    super.key,
    required this.orderCount,
    required this.onStart,
    required this.onContinueIfSaved,
  });

  static const routeName = '/';

  final int orderCount;
  final VoidCallback onStart;
  final VoidCallback onContinueIfSaved;

  @override
  Widget build(BuildContext context) {
    // Ensuring responsiveness using the screen width
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Restaurant helper'),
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
            padding: const EdgeInsets.all(24), // Slightly more padding for the new look
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center, // Center the content vertically
              children: [
                const Spacer(flex: 2),
                // The Fork, Plate, Knife Icon/Image
                const Center(
                  child: Text(
                    '🍽️',
                    style: TextStyle(fontSize: 80),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'What Should I Order?',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Answer a few quick questions and we\'ll recommend the perfect dish for you',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.blueGrey[700],
                    height: 1.5,
                  ),
                ),
                const Spacer(flex: 3),

                // Get Started Button (Using your PrimaryButton design from memory)
                Center(
                  child: PrimaryButton(
                    title: 'Get Started',
                    onTap: onStart,
                  ),
                ),

                const SizedBox(height: 16),

                // Continue Button (Outlined variant of the new design)
                Center(
                  child: SizedBox(
                    width: screenWidth * 0.9,
                    height: 56,
                    child: OutlinedButton(
                      onPressed: onContinueIfSaved,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFFF6D00), width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Continue',
                        style: TextStyle(
                          color: Color(0xFFFF6D00),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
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
