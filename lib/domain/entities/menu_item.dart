/// MenuItem Abstract Class and Subclasses
///
/// This module demonstrates several key OOP principles through a menu item hierarchy.
///
/// **OOP Principles Used:**
///
/// - **Abstraction**: The [MenuItem] abstract class defines a contract that all menu items
///   must follow, hiding implementation details while exposing a consistent interface.
///
/// - **Polymorphism**: Each subclass ([Coffee], [Pastry], [Sandwich]) implements
///   [calculatePrice] differently based on their specific customizations. This allows
///   treating all menu items uniformly while they behave differently.
///
/// - **Inheritance**: Subclasses inherit common properties (id, name, basePrice, etc.)
///   from [MenuItem], promoting code reuse and establishing an "is-a" relationship.
///
/// - **Encapsulation**: Each class encapsulates its own customization logic and pricing
///   calculations, hiding implementation details from consumers.
///
/// **Design Pattern**: Template Method Pattern is partially applied where the abstract
/// class defines the structure (calculatePrice interface) but lets subclasses provide
/// specific implementations.
library;

import 'package:equatable/equatable.dart';

/// Menu item category enumeration
enum MenuCategory {
  coffee,
  pastry,
  sandwich,
  beverage,
  snack,
}

/// Abstract base class for all menu items.
///
/// This class defines the common interface and properties that all menu items
/// must have. Subclasses must implement [calculatePrice] and [availableCustomizations]
/// to provide their specific behavior.
abstract class MenuItem extends Equatable {
  /// Unique identifier for the menu item
  final String id;

  /// Display name of the menu item
  final String name;

  /// Base price before any customizations
  final double basePrice;

  /// Description of the menu item
  final String description;

  /// URL to the item's image
  final String imageUrl;

  /// Category of the menu item
  final MenuCategory category;

  /// Creates a new [MenuItem] instance.
  const MenuItem({
    required this.id,
    required this.name,
    required this.basePrice,
    required this.description,
    required this.imageUrl,
    required this.category,
  });

  /// Calculates the final price based on customizations.
  ///
  /// Each subclass implements this method differently based on their
  /// specific customization options and pricing rules.
  ///
  /// [customizations] - A map containing customization keys and their values.
  /// Returns the calculated total price.
  double calculatePrice(Map<String, dynamic> customizations);

  /// Returns a map of available customizations for this menu item.
  ///
  /// The map keys represent customization categories (e.g., 'size', 'milk')
  /// and values are lists of available options for each category.
  Map<String, List<String>> get availableCustomizations;

  @override
  List<Object?> get props => [id, name, basePrice, description, imageUrl, category];
}

// =============================================================================
// COFFEE SUBCLASS
// =============================================================================

/// Coffee customization options
class CoffeeCustomizations {
  static const List<String> sizes = ['small', 'medium', 'large'];
  static const List<String> milkTypes = ['whole', 'skim', 'oat', 'almond', 'soy'];
  static const List<String> shots = ['single', 'double', 'triple'];
  static const List<String> syrups = ['vanilla', 'caramel', 'hazelnut', 'mocha', 'none'];

  /// Price additions for different sizes
  static const Map<String, double> sizePrices = {
    'small': 0.0,
    'medium': 0.5,
    'large': 1.0,
  };

  /// Price additions for milk alternatives
  static const Map<String, double> milkPrices = {
    'whole': 0.0,
    'skim': 0.0,
    'oat': 0.75,
    'almond': 0.75,
    'soy': 0.5,
  };

  /// Price per additional shot
  static const double extraShotPrice = 0.75;

  /// Price per syrup
  static const double syrupPrice = 0.5;
}

/// Coffee menu item with specific customization options.
///
/// **Polymorphism Example**: This class overrides [calculatePrice] to handle
/// coffee-specific customizations like size, milk type, extra shots, and syrups.
///
/// ```dart
/// final latte = Coffee(
///   id: '1',
///   name: 'Café Latte',
///   basePrice: 4.50,
///   description: 'Espresso with steamed milk',
///   imageUrl: 'https://example.com/latte.jpg',
///   isIced: false,
/// );
///
/// final price = latte.calculatePrice({
///   'size': 'large',
///   'milk': 'oat',
///   'shots': 'double',
///   'syrup': 'vanilla',
/// }); // Returns: 4.50 + 1.0 (large) + 0.75 (oat) + 0.75 (double) + 0.5 (vanilla) = 7.50
/// ```
class Coffee extends MenuItem {
  /// Whether the coffee is served iced
  final bool isIced;

  /// Default number of espresso shots
  final int defaultShots;

  const Coffee({
    required super.id,
    required super.name,
    required super.basePrice,
    required super.description,
    required super.imageUrl,
    this.isIced = false,
    this.defaultShots = 1,
  }) : super(category: MenuCategory.coffee);

  @override
  double calculatePrice(Map<String, dynamic> customizations) {
    double totalPrice = basePrice;

    // Size adjustment
    final size = customizations['size'] as String? ?? 'medium';
    totalPrice += CoffeeCustomizations.sizePrices[size] ?? 0.0;

    // Milk type adjustment
    final milk = customizations['milk'] as String? ?? 'whole';
    totalPrice += CoffeeCustomizations.milkPrices[milk] ?? 0.0;

    // Extra shots adjustment
    final shots = customizations['shots'] as String? ?? 'single';
    final shotCount = _getShotCount(shots);
    if (shotCount > defaultShots) {
      totalPrice += (shotCount - defaultShots) * CoffeeCustomizations.extraShotPrice;
    }

    // Syrup adjustment
    final syrup = customizations['syrup'] as String? ?? 'none';
    if (syrup != 'none') {
      totalPrice += CoffeeCustomizations.syrupPrice;
    }

    return totalPrice;
  }

  int _getShotCount(String shots) {
    switch (shots) {
      case 'single':
        return 1;
      case 'double':
        return 2;
      case 'triple':
        return 3;
      default:
        return 1;
    }
  }

  @override
  Map<String, List<String>> get availableCustomizations => {
        'size': CoffeeCustomizations.sizes,
        'milk': CoffeeCustomizations.milkTypes,
        'shots': CoffeeCustomizations.shots,
        'syrup': CoffeeCustomizations.syrups,
      };

  /// Creates a copy with modified fields
  Coffee copyWith({
    String? id,
    String? name,
    double? basePrice,
    String? description,
    String? imageUrl,
    bool? isIced,
    int? defaultShots,
  }) {
    return Coffee(
      id: id ?? this.id,
      name: name ?? this.name,
      basePrice: basePrice ?? this.basePrice,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      isIced: isIced ?? this.isIced,
      defaultShots: defaultShots ?? this.defaultShots,
    );
  }

  @override
  List<Object?> get props => [...super.props, isIced, defaultShots];
}

// =============================================================================
// PASTRY SUBCLASS
// =============================================================================

/// Pastry customization options
class PastryCustomizations {
  static const List<String> warming = ['none', 'lightly', 'well-done'];
  static const List<String> toppings = ['none', 'butter', 'cream cheese', 'jam'];

  /// Price for toppings
  static const Map<String, double> toppingPrices = {
    'none': 0.0,
    'butter': 0.25,
    'cream cheese': 0.50,
    'jam': 0.35,
  };
}

/// Pastry menu item with warming and topping options.
///
/// **Polymorphism Example**: Pastries have simpler pricing - base price plus
/// optional toppings. Warming is free.
class Pastry extends MenuItem {
  /// Whether the pastry contains gluten
  final bool containsGluten;

  /// Whether the pastry is vegan
  final bool isVegan;

  const Pastry({
    required super.id,
    required super.name,
    required super.basePrice,
    required super.description,
    required super.imageUrl,
    this.containsGluten = true,
    this.isVegan = false,
  }) : super(category: MenuCategory.pastry);

  @override
  double calculatePrice(Map<String, dynamic> customizations) {
    double totalPrice = basePrice;

    // Topping adjustment (warming is free)
    final topping = customizations['topping'] as String? ?? 'none';
    totalPrice += PastryCustomizations.toppingPrices[topping] ?? 0.0;

    return totalPrice;
  }

  @override
  Map<String, List<String>> get availableCustomizations => {
        'warming': PastryCustomizations.warming,
        'topping': PastryCustomizations.toppings,
      };

  /// Creates a copy with modified fields
  Pastry copyWith({
    String? id,
    String? name,
    double? basePrice,
    String? description,
    String? imageUrl,
    bool? containsGluten,
    bool? isVegan,
  }) {
    return Pastry(
      id: id ?? this.id,
      name: name ?? this.name,
      basePrice: basePrice ?? this.basePrice,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      containsGluten: containsGluten ?? this.containsGluten,
      isVegan: isVegan ?? this.isVegan,
    );
  }

  @override
  List<Object?> get props => [...super.props, containsGluten, isVegan];
}

// =============================================================================
// SANDWICH SUBCLASS
// =============================================================================

/// Sandwich customization options
class SandwichCustomizations {
  static const List<String> breads = ['white', 'wheat', 'sourdough', 'ciabatta', 'gluten-free'];
  static const List<String> proteins = ['none', 'extra chicken', 'extra bacon', 'extra cheese'];
  static const List<String> vegetables = ['lettuce', 'tomato', 'onion', 'pickles', 'jalapeños'];
  static const List<String> sauces = ['none', 'mayo', 'mustard', 'ranch', 'chipotle'];

  /// Price for bread upgrades
  static const Map<String, double> breadPrices = {
    'white': 0.0,
    'wheat': 0.0,
    'sourdough': 0.50,
    'ciabatta': 0.75,
    'gluten-free': 1.00,
  };

  /// Price for extra protein
  static const Map<String, double> proteinPrices = {
    'none': 0.0,
    'extra chicken': 2.00,
    'extra bacon': 1.50,
    'extra cheese': 1.00,
  };
}

/// Sandwich menu item with bread, protein, and topping customizations.
///
/// **Polymorphism Example**: Sandwiches have the most complex pricing with
/// bread upgrades, extra proteins, and multiple optional toppings.
class Sandwich extends MenuItem {
  /// Whether the sandwich is served hot
  final bool isHot;

  /// Default protein included
  final String defaultProtein;

  const Sandwich({
    required super.id,
    required super.name,
    required super.basePrice,
    required super.description,
    required super.imageUrl,
    this.isHot = false,
    this.defaultProtein = 'chicken',
  }) : super(category: MenuCategory.sandwich);

  @override
  double calculatePrice(Map<String, dynamic> customizations) {
    double totalPrice = basePrice;

    // Bread adjustment
    final bread = customizations['bread'] as String? ?? 'white';
    totalPrice += SandwichCustomizations.breadPrices[bread] ?? 0.0;

    // Extra protein adjustment
    final extraProtein = customizations['protein'] as String? ?? 'none';
    totalPrice += SandwichCustomizations.proteinPrices[extraProtein] ?? 0.0;

    // Vegetables and sauces are free (included in base price)

    return totalPrice;
  }

  @override
  Map<String, List<String>> get availableCustomizations => {
        'bread': SandwichCustomizations.breads,
        'protein': SandwichCustomizations.proteins,
        'vegetables': SandwichCustomizations.vegetables,
        'sauce': SandwichCustomizations.sauces,
      };

  /// Creates a copy with modified fields
  Sandwich copyWith({
    String? id,
    String? name,
    double? basePrice,
    String? description,
    String? imageUrl,
    bool? isHot,
    String? defaultProtein,
  }) {
    return Sandwich(
      id: id ?? this.id,
      name: name ?? this.name,
      basePrice: basePrice ?? this.basePrice,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      isHot: isHot ?? this.isHot,
      defaultProtein: defaultProtein ?? this.defaultProtein,
    );
  }

  @override
  List<Object?> get props => [...super.props, isHot, defaultProtein];
}
