import 'package:flutter/material.dart';
import 'package:restaurant/view/screen/diet_screen.dart';
import 'package:restaurant/view/screen/intro_screen.dart';
import 'package:restaurant/view/screen/portion_screen.dart';
import 'package:restaurant/view/screen/spice_screen.dart';
import 'package:restaurant/view/widget/widget_screen.dart';

import '../../model/item_model.dart';

enum SpiceLevel { mild, medium, hot }

enum PortionSize { small, regular, large }

enum DietPreference { vegetarian, nonVegetarian, any }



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



class RecommendationScreen extends StatelessWidget {
  const RecommendationScreen({
    super.key,
    required this.orderCount,
    required this.spice,
    required this.portion,
    required this.diet,
    required this.recommendations,
    required this.onBackToDiet,
    required this.onAddToOrder,
    required this.onStartOver,
  });

  static const routeName = '/recommendations';

  final int orderCount;
  final SpiceLevel? spice;
  final PortionSize? portion;
  final DietPreference? diet;
  final List<MenuItem> recommendations;
  final VoidCallback onBackToDiet;
  final ValueChanged<MenuItem> onAddToOrder;
  final VoidCallback onStartOver;

  @override
  Widget build(BuildContext context) {
    return RecommendationScreenBody(
      orderCount: orderCount,
      spice: spice,
      portion: portion,
      diet: diet,
      recommendations: recommendations,
      onBackToDiet: onBackToDiet,
      onAddToOrder: onAddToOrder,
      onStartOver: onStartOver,
    );
  }
}

class RecommendationScreenBody extends StatefulWidget {
  const RecommendationScreenBody({
    required this.orderCount,
    required this.spice,
    required this.portion,
    required this.diet,
    required this.recommendations,
    required this.onBackToDiet,
    required this.onAddToOrder,
    required this.onStartOver,
  });

  final int orderCount;
  final SpiceLevel? spice;
  final PortionSize? portion;
  final DietPreference? diet;
  final List<MenuItem> recommendations;
  final VoidCallback onBackToDiet;
  final ValueChanged<MenuItem> onAddToOrder;
  final VoidCallback onStartOver;

  @override
  State<RecommendationScreenBody> createState() =>
      RecommendationScreenBodyState();
}

class RecommendationScreenBodyState extends State<RecommendationScreenBody>
    with TickerProviderStateMixin {
  int _highlightIndex = 0;
  int _chipIndex = 0;
  String _query = '';
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _favoriteIds = <String>{};
  int _navIndex = 1;

  List<MenuItem> _visibleItems() {
    var items = widget.recommendations;

    if (_chipIndex == 1) {
      items = items.where((i) => i.spice == SpiceLevel.hot).toList();
    } else if (_chipIndex == 0) {
      items = items.where((i) => i.portion != PortionSize.small).toList();
    } else if (_chipIndex == 2) {
      items = items;
    }

    if (_query.trim().isNotEmpty) {
      final q = _query.trim().toLowerCase();
      items = items
          .where(
            (i) =>
                i.name.toLowerCase().contains(q) ||
                i.description.toLowerCase().contains(q),
          )
          .toList();
    }

    return items;
  }

  MenuItem? _highlightedItem(List<MenuItem> visible) {
    if (visible.isEmpty) return null;
    final idx = _highlightIndex.clamp(0, visible.length - 1);
    return visible[idx];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spiceLabel = widget.spice == null
        ? null
        : OrderDecisionPrototypeHomeState._spiceLabel(widget.spice!);
    final portionLabel = widget.portion == null
        ? null
        : OrderDecisionPrototypeHomeState._portionLabel(widget.portion!);
    final dietLabel = widget.diet == null
        ? null
        : OrderDecisionPrototypeHomeState._dietLabel(widget.diet!);

    final visible = _visibleItems();
    final highlighted = _highlightedItem(visible);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Color(0xFFEDE7F6),
        elevation: 0,
        actions: [
          if (widget.orderCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Chip(
                label: Text('${widget.orderCount}'),
                side: BorderSide(color: Theme.of(context).colorScheme.primary),
              ),
            ),
        ],
      ),
      bottomNavigationBar: PrototypeBottomNavBar(
        currentIndex: _navIndex,
        onTap: (i) {
          setState(() => _navIndex = i);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              content: Text(
                'Prototype tab: ${['Home', 'Cart', 'Nearby', 'Fav', 'Me'][i]}',
              ),
            ),
          );
        },
      ),
      body: GradientBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 720;
              return SingleChildScrollView(
                // Changed to ScrollView for full page scrolling
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Find good food around you',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 10),
                    if (spiceLabel != null &&
                        portionLabel != null &&
                        dietLabel != null)
                      Wrap(
                        spacing: 5,
                        runSpacing: 5,
                        children: [
                          Tag(text: spiceLabel),
                          Tag(text: portionLabel),
                          Tag(text: dietLabel),
                        ],
                      ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        FilterChip(
                          label: 'Set meal',
                          selected: _chipIndex == 0,
                          onTap: () => setState(() {
                            _chipIndex = 0;
                            _highlightIndex = 0;
                          }),
                        ),
                        FilterChip(
                          label: 'Hot meal',
                          selected: _chipIndex == 1,
                          onTap: () => setState(() {
                            _chipIndex = 1;
                            _highlightIndex = 0;
                          }),
                        ),
                        FilterChip(
                          label: 'Popular',
                          selected: _chipIndex == 2,
                          onTap: () => setState(() {
                            _chipIndex = 2;
                            _highlightIndex = 0;
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: _searchController,
                      onChanged: (v) => setState(() => _query = v),
                      decoration: InputDecoration(
                        hintText: 'Search your food here',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest.withAlpha(200),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(999),
                          borderSide: BorderSide.none,
                        ),
                        suffixIcon: IconButton(
                          tooltip: 'Reset search',
                          icon: const Icon(Icons.tune_rounded),
                          onPressed: () {
                            setState(() {
                              _query = '';
                              _searchController.clear();
                              _highlightIndex = 0;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Removed Expanded to allow Column to grow naturally inside ScrollView
                    if (highlighted == null)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40),
                          child: Text(
                            'No recommendations match your search.',
                            style: Theme.of(context).textTheme.bodyLarge,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    else if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 4,
                            child: FoodDetailsCard(
                              item: highlighted,
                              isFavorite: _favoriteIds.contains(highlighted.id),
                              onToggleFavorite: () {
                                setState(() {
                                  if (_favoriteIds.contains(highlighted.id)) {
                                    _favoriteIds.remove(highlighted.id);
                                  } else {
                                    _favoriteIds.add(highlighted.id);
                                  }
                                });
                              },
                              onBack: widget.onBackToDiet,
                              onAddToOrder: () =>
                                  widget.onAddToOrder(highlighted),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 4,
                            child: FoodCatalogGrid(
                              items: visible,
                              highlightIndex: _highlightIndex,
                              onSelect: (idx) =>
                                  setState(() => _highlightIndex = idx),
                            ),
                          ),
                        ],
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedDetailsSwitcher(
                            key: ValueKey(highlighted.id),
                            child: FoodDetailsCard(
                              item: highlighted,
                              isFavorite: _favoriteIds.contains(highlighted.id),
                              onToggleFavorite: () {
                                setState(() {
                                  if (_favoriteIds.contains(highlighted.id)) {
                                    _favoriteIds.remove(highlighted.id);
                                  } else {
                                    _favoriteIds.add(highlighted.id);
                                  }
                                });
                              },
                              onBack: widget.onBackToDiet,
                              onAddToOrder: () =>
                                  widget.onAddToOrder(highlighted),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // No Expanded here: let the GridView shrinkWrap naturally
                          FoodCatalogGrid(
                            items: visible,
                            highlightIndex: _highlightIndex,
                            onSelect: (idx) =>
                                setState(() => _highlightIndex = idx),
                          ),
                        ],
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class AnimatedDetailsSwitcher extends StatefulWidget {
  const AnimatedDetailsSwitcher({required super.key, required this.child});
  final Widget child;

  @override
  State<AnimatedDetailsSwitcher> createState() =>
      AnimatedDetailsSwitcherState();
}

class AnimatedDetailsSwitcherState extends State<AnimatedDetailsSwitcher>
    with TickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 260),
      builder: (context, t, _) {
        final opacity = t;
        final dy = (1 - t) * 12;
        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, dy),
            child: widget.child,
          ),
        );
      },
    );
  }
}


class FilterChip extends StatelessWidget {
  const FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: scheme.primaryContainer,
      backgroundColor: scheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
    );
  }
}
