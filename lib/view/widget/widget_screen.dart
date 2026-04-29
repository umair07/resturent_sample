import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../model/item_model.dart';
import '../screen/order_decision_prototype.dart';
import '../screen/diet_screen.dart';
import '../screen/intro_screen.dart';
import '../screen/portion_screen.dart';
import '../screen/spice_screen.dart';


class OrderDecisionPrototypeHome extends StatefulWidget {
  const OrderDecisionPrototypeHome({super.key});

  @override
  State<OrderDecisionPrototypeHome> createState() =>
      OrderDecisionPrototypeHomeState();
}

class OrderDecisionPrototypeHomeState
    extends State<OrderDecisionPrototypeHome> {
  SpiceLevel? _spice;
  PortionSize? _portion;
  DietPreference? _diet;

  final Map<String, int> _orderQtyByItemId = {};

  final List<MenuItem> _menu = const [
    MenuItem(
      id: 'p1',
      name: 'Mild Butter Chicken',
      price: 49.99,
      imageUrl:
      'https://plus.unsplash.com/premium_photo-1723708871094-2c02cf5f5394?q=80&w=764&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
      description: 'Creamy, crowd-pleasing comfort with a gentle kick.',
      spice: SpiceLevel.mild,
      portion: PortionSize.regular,
      diet: DietPreference.nonVegetarian,
    ),
    MenuItem(
      id: 'p2',
      name: 'Spiced Veg Curry',
      price: 38.5,
      imageUrl:
      'https://images.unsplash.com/photo-1519624213695-6819a985fb0b?q=80&w=870&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
      description: 'Roasted veg in a fragrant sauce—hearty and satisfying.',
      spice: SpiceLevel.medium,
      portion: PortionSize.regular,
      diet: DietPreference.vegetarian,
    ),
    MenuItem(
      id: 'p3',
      name: 'Hot Fire Noodles',
      price: 42.0,
      imageUrl:
      'https://images.unsplash.com/photo-1612929633738-8fe44f7ec841?q=80&w=387&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
      description: 'Wok-tossed noodles with a bold, spicy finish.',
      spice: SpiceLevel.hot,
      portion: PortionSize.large,
      diet: DietPreference.nonVegetarian,
    ),
    MenuItem(
      id: 'p4',
      name: 'Garden Paneer Wrap',
      price: 34.25,
      imageUrl:
      'https://plus.unsplash.com/premium_photo-1713084071124-a38a6c647759?q=80&w=388&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
      description: 'Crisp veggies and paneer in a warm handheld wrap.',
      spice: SpiceLevel.mild,
      portion: PortionSize.small,
      diet: DietPreference.vegetarian,
    ),
    MenuItem(
      id: 'p5',
      name: 'Medium Lentil Bowl',
      price: 40.75,
      imageUrl:
      'https://images.unsplash.com/photo-1714062105876-1756a22c4caf?q=80&w=387&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
      description: 'Protein-rich lentils with bright spices and herbs.',
      spice: SpiceLevel.medium,
      portion: PortionSize.large,
      diet: DietPreference.any,
    ),
  ];

  int get _orderCount =>
      _orderQtyByItemId.values.fold<int>(0, (sum, qty) => sum + qty);

  void _addToOrder(MenuItem item) {
    setState(() {
      _orderQtyByItemId[item.id] = (_orderQtyByItemId[item.id] ?? 0) + 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Added “${item.name}” to your order'),
      ),
    );
  }

  void _resetFlow() {
    setState(() {
      _spice = null;
      _portion = null;
      _diet = null;
      _orderQtyByItemId.clear();
    });
  }

  static String _spiceLabel(SpiceLevel v) => switch (v) {
    SpiceLevel.mild => 'Mild',
    SpiceLevel.medium => 'Medium',
    SpiceLevel.hot => 'Hot',
  };

  static String _portionLabel(PortionSize v) => switch (v) {
    PortionSize.small => 'Small portion',
    PortionSize.regular => 'Regular portion',
    PortionSize.large => 'Large portion',
  };

  static String _dietLabel(DietPreference v) => switch (v) {
    DietPreference.vegetarian => 'Vegetarian',
    DietPreference.nonVegetarian => 'Non-veg',
    DietPreference.any => 'Any',
  };

  int _spiceRank(SpiceLevel v) => switch (v) {
    SpiceLevel.mild => 0,
    SpiceLevel.medium => 1,
    SpiceLevel.hot => 2,
  };

  int _dietScore(DietPreference itemDiet, DietPreference choice) {
    if (choice == DietPreference.any) return 1;
    if (itemDiet == DietPreference.any) return 1;
    if (itemDiet == choice) return 2;
    return 0;
  }

  int _spiceScore(SpiceLevel itemSpice, SpiceLevel choice) {
    final delta = _spiceRank(itemSpice) - _spiceRank(choice);
    if (delta == 0) return 3;
    if (delta < 0) return 2; // item is milder than desired
    if (delta == 1) return 1; // slightly hotter
    return 0; // much hotter
  }

  int _portionScore(PortionSize itemPortion, PortionSize choice) {
    if (itemPortion == choice) return 3;
    // allow nearby sizes for a simple MVP feel
    return 1;
  }

  List<MenuItem> _recommendations() {
    final spice = _spice;
    final portion = _portion;
    final diet = _diet;
    if (spice == null || portion == null || diet == null) return const [];

    final scored = _menu.map((item) {
      final score =
          _spiceScore(item.spice, spice) +
              _portionScore(item.portion, portion) +
              _dietScore(item.diet, diet);
      return (item, score);
    }).toList()..sort((a, b) => b.$2.compareTo(a.$2));

    // Return the top 2–3 items to match the prototype requirement.
    final top = scored.take(3).map((e) => e.$1).toList(growable: false);
    return top;
  }

  @override
  Widget build(BuildContext context) {
    return Navigator(
      initialRoute: IntroScreen.routeName,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case IntroScreen.routeName:
            return MaterialPageRoute(
              builder: (ctx) => IntroScreen(
                orderCount: _orderCount,
                onStart: () {
                  _resetFlow();
                  Navigator.of(ctx).pushNamed(SpiceScreen.routeName);
                },
                onContinueIfSaved: () {
                  if (_spice != null && _portion != null && _diet != null) {
                    Navigator.of(ctx).pushNamed(RecommendationScreen.routeName);
                  } else {
                    Navigator.of(ctx).pushNamed(SpiceScreen.routeName);
                  }
                },
              ),
            );
          case SpiceScreen.routeName:
            return MaterialPageRoute(
              builder: (ctx) => SpiceScreen(
                orderCount: _orderCount,
                selected: _spice,
                onBackToIntro: () => Navigator.of(ctx).pop(),
                onNext: (value) {
                  setState(() => _spice = value);
                  Navigator.of(ctx).pushNamed(PortionScreen.routeName);
                },
              ),
            );
          case PortionScreen.routeName:
            return MaterialPageRoute(
              builder: (ctx) => PortionScreen(
                orderCount: _orderCount,
                selected: _portion,
                onBackToSpice: () => Navigator.of(ctx).pop(),
                onNext: (value) {
                  setState(() => _portion = value);
                  Navigator.of(ctx).pushNamed(DietScreen.routeName);
                },
              ),
            );
          case DietScreen.routeName:
            return MaterialPageRoute(
              builder: (ctx) => DietScreen(
                orderCount: _orderCount,
                selected: _diet,
                onBackToPortion: () => Navigator.of(ctx).pop(),
                onNext: (value) {
                  setState(() => _diet = value);
                  Navigator.of(ctx).pushNamed(RecommendationScreen.routeName);
                },
              ),
            );
          case RecommendationScreen.routeName:
            final recs = _recommendations();
            return MaterialPageRoute(
              builder: (ctx) => RecommendationScreen(
                orderCount: _orderCount,
                spice: _spice,
                portion: _portion,
                diet: _diet,
                recommendations: recs,
                onBackToDiet: () => Navigator.of(ctx).pop(),
                onAddToOrder: _addToOrder,
                onStartOver: () {
                  _resetFlow();
                  Navigator.of(ctx).popUntil((r) => r.isFirst);
                },
              ),
            );
          default:
            return MaterialPageRoute(
              builder: (_) => IntroScreen(
                orderCount: _orderCount,
                onStart: () {
                  _resetFlow();
                },
                onContinueIfSaved: () {},
              ),
            );
        }
      },
    );
  }
}

class FoodCatalogGrid extends StatelessWidget {
  const FoodCatalogGrid({
    required this.items,
    required this.highlightIndex,
    required this.onSelect,
  });

  final List<MenuItem> items;
  final int highlightIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio:
        0.78, // Adjusted slightly to give more vertical room for text
      ),
      itemBuilder: (ctx, idx) {
        final item = items[idx];
        final selected = idx == highlightIndex;
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 220),
          builder: (context, t, _) {
            return FoodTileCard(
              item: item,
              selected: selected,
              index: idx,
              onSelect: () => onSelect(idx),
              highlightAnim: t,
            );
          },
        );
      },
    );
  }
}

class FoodTileCard extends StatelessWidget {
  const FoodTileCard({
    required this.item,
    required this.selected,
    required this.index,
    required this.onSelect,
    required this.highlightAnim,
  });

  final MenuItem item;
  final bool selected;
  final int index;
  final VoidCallback onSelect;
  final double highlightAnim;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onSelect,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: scheme.surfaceContainerHighest.withAlpha(selected ? 230 : 200),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 1.6 : 1,
          ),
          boxShadow: selected
              ? [
            BoxShadow(
              color: scheme.primary.withAlpha(60),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Prevents column from over-expanding
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                item.imageUrl,
                height: 110, // Increased slightly for better look, still safe
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (ctx, obj, st) => Container(
                  height: 70,
                  color: scheme.surfaceContainerHighest,
                  alignment: Alignment.center,
                  child: const Icon(Icons.fastfood_rounded),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Text(
              item.name,
              style: Theme.of(context).textTheme.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              item.description,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),

            // Use Flexible to prevent Wrap from pushing everything out of the card
            const Spacer(),
            Text(
              '\$${item.price.toStringAsFixed(2)}',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodDetailsCard extends StatelessWidget {
  const FoodDetailsCard({
    required this.item,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onBack,
    required this.onAddToOrder,
  });

  final MenuItem item;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onBack;
  final VoidCallback onAddToOrder;

  @override
  Widget build(BuildContext context) {
    final spiceLabel = OrderDecisionPrototypeHomeState._spiceLabel(item.spice);
    final portionLabel = OrderDecisionPrototypeHomeState._portionLabel(
      item.portion,
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          color: Theme.of(
            context,
          ).colorScheme.surfaceContainerHighest.withAlpha(235),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height:
                  220, // Reduced height slightly to accommodate smaller screens
                  width: double.infinity,
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: Image.network(
                          item.imageUrl,
                          fit: BoxFit.fill,
                          width: double.infinity,
                          height: double.infinity,
                          errorBuilder: (ctx, obj, st) => Container(
                            color: Theme.of(
                              context,
                            ).colorScheme.surfaceContainerHighest,
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.image_not_supported,
                              size: 40,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 10,
                        left: 10,
                        child: IconCircleButton(
                          icon: Icons.arrow_back_ios_new_rounded,
                          onPressed: onBack,
                          tooltip: 'Back',
                        ),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: IconCircleButton(
                          icon: isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          onPressed: onToggleFavorite,
                          tooltip: 'Favorite',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  item.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  item.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    Tag(text: spiceLabel),
                    Tag(text: portionLabel),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      '\$${item.price.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    // Wrapped in Flexible to avoid overflow on narrow devices
                    Flexible(
                      child: FilledButton.icon(
                        onPressed: onAddToOrder,
                        icon: const Icon(
                          Icons.add_shopping_cart_rounded,
                          size: 18,
                        ),
                        label: const Text('Add to Cart', maxLines: 1),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class IconCircleButton extends StatelessWidget {
  const IconCircleButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withAlpha(80),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: Colors.white),
        ),
      ),
    );
  }
}

class PrototypeBottomNavBar extends StatelessWidget {
  const PrototypeBottomNavBar({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Theme.of(
        context,
      ).colorScheme.surfaceContainerHighest.withAlpha(230),
      selectedItemColor: Theme.of(context).colorScheme.primary,
      unselectedItemColor: Theme.of(context).colorScheme.outline,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_cart_rounded),
          label: 'Cart',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.location_on_rounded),
          label: 'Nearby',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.favorite_border_rounded),
          label: 'Fav',
        ),
        BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Me'),
      ],
    );
  }
}

class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.index = 0, // Used to stagger the entrance animation
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final int index;

  // Logic to map the title to the specific emoji from the new design
  String _getEmoji() {
    final lowerTitle = title.toLowerCase();
    if (lowerTitle.contains('snack')) return '🥨';
    if (lowerTitle.contains('moderately')) return '🍔';
    if (lowerTitle.contains('very hungry')) return '🍕';
    return '🍲'; // Default emoji
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      // Animation duration staggered by the index of the item
      duration: Duration(milliseconds: 400 + (index * 150)),
      tween: Tween(begin: -1.0, end: 0.0),
      curve: Curves.easeOutQuart,
      builder: (context, value, child) {
        return Transform.translate(
          // Horizontal slide offset
          offset: Offset(value * 80, 0),
          child: Opacity(
            opacity: (value + 1.0).clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                // Uses the orange theme color when selected
                color: selected
                    ? const Color(0xFFFF6D00)
                    : Colors.grey.withOpacity(0.2),
                width: selected ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Relevant Emoji Section
                Text(
                  _getEmoji(),
                  style: const TextStyle(fontSize: 32),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                          fontSize: 18,
                        ),
                      ),
                      // Subtitle included if provided, hidden if empty to match clean design
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (selected)
                  const Icon(
                    Icons.check_circle,
                    color: Color(0xFFFF6D00),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Tag extends StatelessWidget {
  const Tag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}

class GradientBackground extends StatelessWidget {
  const GradientBackground({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFEDE7F6), // deep purple lighten
            Color(0xFFF3E5F5), // light purple
            Color(0xFFFFF3E0), // light amber
          ],
        ),
      ),
      child: child,
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final bool isLoading;

  const PrimaryButton({
    super.key,
    required this.title,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            // Updated to the specific Orange from your screenshot
            color: const Color(0xFFFF6D00),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Container(
            width: screenWidth * 0.9,
            height: 56,
            alignment: Alignment.center,
            child: isLoading
                ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
                : Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class StepProgress extends StatelessWidget {
  const StepProgress({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final value = total == 0 ? 0.0 : (current / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step $current of $total',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(value: value, minHeight: 8),
        ),
      ],
    );
  }
}
