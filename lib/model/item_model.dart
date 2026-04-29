import '../view/screen/order_decision_prototype.dart';

class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.description,
    required this.spice,
    required this.portion,
    required this.diet,
  });

  final String id;
  final String name;
  final double price;
  final String imageUrl;
  final String description;
  final SpiceLevel spice;
  final PortionSize portion;
  final DietPreference diet;
}