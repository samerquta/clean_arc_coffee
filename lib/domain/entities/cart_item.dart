/// Cart Item Entity
///
/// Represents a single item in the shopping cart with its customizations.
///
/// **Design Decisions:**
/// - Stored in domain layer as it represents a business concept
/// - Contains MenuItem reference for price calculation
/// - Supports customizations (size, milk type, extras, etc.)
library;

import 'package:equatable/equatable.dart';
import 'package:collection/collection.dart';

import 'menu_item.dart';

/// Represents an item in the shopping cart.
///
/// **Example:**
/// ```dart
/// final cartItem = CartItem(
///   id: 'cart_1',
///   menuItem: latte,
///   quantity: 2,
///   customizations: {'size': 'large', 'milk': 'oat'},
/// );
/// print(cartItem.totalPrice); // Price for 2 large oat lattes
/// ```
class CartItem extends Equatable {
  /// Unique identifier for this cart item.
  final String id;

  /// The menu item being ordered.
  final MenuItem menuItem;

  /// Number of this item in the cart.
  final int quantity;

  /// Customizations applied to this item.
  ///
  /// Keys depend on item type:
  /// - Coffee: 'size', 'milk', 'extras' (list)
  /// - Pastry: 'heated', 'extras'
  /// - Sandwich: 'bread', 'extras' (removed ingredients)
  final Map<String, dynamic> customizations;

  const CartItem({
    required this.id,
    required this.menuItem,
    this.quantity = 1,
    this.customizations = const {},
  });

  /// Calculates the total price for this cart item.
  ///
  /// Uses the menu item's calculatePrice method with customizations,
  /// then multiplies by quantity.
  double get totalPrice {
    return menuItem.calculatePrice(customizations) * quantity;
  }

  /// The name to display for this item.
  String get displayName => menuItem.name;

  /// A summary of customizations for display.
  String get customizationSummary {
    if (customizations.isEmpty) return '';

    final parts = <String>[];
    customizations.forEach((key, value) {
      if (value is List) {
        if (value.isNotEmpty) {
          parts.add('${key.capitalize()}: ${value.join(", ")}');
        }
      } else if (value is bool) {
        if (value) parts.add(key.capitalize());
      } else if (value != null && value.toString().isNotEmpty) {
        parts.add('${key.capitalize()}: $value');
      }
    });

    return parts.join(' • ');
  }

  /// Creates a copy with updated properties.
  CartItem copyWith({
    String? id,
    MenuItem? menuItem,
    int? quantity,
    Map<String, dynamic>? customizations,
  }) {
    return CartItem(
      id: id ?? this.id,
      menuItem: menuItem ?? this.menuItem,
      quantity: quantity ?? this.quantity,
      customizations: customizations ?? this.customizations,
    );
  }

  /// Creates a unique key for this item based on menu item and customizations.
  ///
  /// Used to check if the same item with same customizations already exists.
  String get uniqueKey {
    final sortedCustomizations = Map.fromEntries(
      customizations.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
    return '${menuItem.id}:${sortedCustomizations.toString()}';
  }

  @override
  List<Object?> get props => [id, menuItem, quantity, customizations];
}

/// Extension to capitalize strings.
extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}

/// Checks if two customization maps are equal.
///
/// Handles nested lists and maps.
bool customizationsMatch(
  Map<String, dynamic> a,
  Map<String, dynamic> b,
) {
  if (a.length != b.length) return false;

  for (final key in a.keys) {
    if (!b.containsKey(key)) return false;

    final valueA = a[key];
    final valueB = b[key];

    if (valueA is List && valueB is List) {
      if (!const DeepCollectionEquality().equals(valueA, valueB)) {
        return false;
      }
    } else if (valueA is Map && valueB is Map) {
      if (!const DeepCollectionEquality().equals(valueA, valueB)) {
        return false;
      }
    } else if (valueA != valueB) {
      return false;
    }
  }

  return true;
}
