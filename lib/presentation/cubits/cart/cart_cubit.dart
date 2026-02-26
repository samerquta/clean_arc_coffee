/// Cart Cubit
///
/// Manages shopping cart state using Cubit pattern.
///
/// **Why Cubit Instead of BLoC?**
///
/// Cubit is simpler when:
/// 1. **No complex event logic**: Cart operations are direct method calls
/// 2. **No event transformation**: No need for debouncing, throttling
/// 3. **Straightforward state changes**: Each method maps to one state change
/// 4. **Less boilerplate**: No separate event classes needed
///
/// BLoC would be better if:
/// - You needed to replay events
/// - Complex event transformations were required
/// - You wanted to log/track individual events
///
/// **Cart Business Rules:**
/// - Items can only come from one shop at a time
/// - Same item + same customizations = increment quantity
/// - Different customizations = new cart item
/// - Empty cart clears the shop ID
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/entities/cart_item.dart';
import '../../../domain/entities/menu_item.dart';
import 'cart_state.dart';

/// Cubit for managing shopping cart.
///
/// **Usage:**
/// ```dart
/// // Add item
/// context.read<CartCubit>().addItem(latte, 'shop_123', {'size': 'large'});
///
/// // Update quantity
/// context.read<CartCubit>().updateQuantity('cart_item_1', 3);
///
/// // Access state
/// final total = context.read<CartCubit>().state.total;
/// ```
class CartCubit extends Cubit<CartState> {
  final Uuid _uuid = const Uuid();

  CartCubit() : super(CartState.initial());

  /// Adds an item to the cart.
  ///
  /// [item] - The menu item to add.
  /// [shopId] - The shop this item belongs to.
  /// [customizations] - Optional customizations (size, milk, etc.).
  ///
  /// **Behavior:**
  /// - If cart has items from a different shop, shows error
  /// - If same item with same customizations exists, increments quantity
  /// - Otherwise, adds as new cart item
  void addItem(
    MenuItem item,
    String shopId, {
    Map<String, dynamic>? customizations,
  }) {
    final itemCustomizations = customizations ?? {};

    // Check if cart belongs to a different shop
    if (state.shopId != null && state.shopId != shopId) {
      // In a real app, you might emit an error state or show a dialog
      // For now, we'll clear the cart and add the new item
      _log('Cart belongs to different shop. Clearing and adding new item.');
      emit(CartState.initial());
    }

    // Check if same item with same customizations exists
    final existingIndex = state.items.indexWhere((cartItem) =>
        cartItem.menuItem.id == item.id &&
        customizationsMatch(cartItem.customizations, itemCustomizations));

    if (existingIndex != -1) {
      // Increment quantity of existing item
      final updatedItems = List<CartItem>.from(state.items);
      final existing = updatedItems[existingIndex];
      updatedItems[existingIndex] = existing.copyWith(
        quantity: existing.quantity + 1,
      );

      emit(state.copyWith(items: updatedItems));
      _log('Incremented quantity for ${item.name}');
    } else {
      // Add as new item
      final newItem = CartItem(
        id: _uuid.v4(),
        menuItem: item,
        quantity: 1,
        customizations: itemCustomizations,
      );

      emit(state.copyWith(
        items: [...state.items, newItem],
        shopId: shopId,
      ));
      _log('Added ${item.name} to cart');
    }
  }

  /// Removes an item from the cart.
  ///
  /// [itemId] - The cart item ID to remove.
  void removeItem(String itemId) {
    final updatedItems = state.items.where((item) => item.id != itemId).toList();

    if (updatedItems.isEmpty) {
      // Cart is now empty - reset to initial state
      emit(CartState.initial());
      _log('Cart is now empty');
    } else {
      emit(state.copyWith(items: updatedItems));
      _log('Removed item from cart');
    }
  }

  /// Updates the quantity of a cart item.
  ///
  /// [itemId] - The cart item ID to update.
  /// [quantity] - The new quantity. If <= 0, removes the item.
  void updateQuantity(String itemId, int quantity) {
    if (quantity <= 0) {
      removeItem(itemId);
      return;
    }

    final updatedItems = state.items.map((item) {
      if (item.id == itemId) {
        return item.copyWith(quantity: quantity);
      }
      return item;
    }).toList();

    emit(state.copyWith(items: updatedItems));
    _log('Updated quantity to $quantity');
  }

  /// Increments the quantity of a cart item by 1.
  void incrementQuantity(String itemId) {
    final item = state.items.firstWhere(
      (item) => item.id == itemId,
      orElse: () => throw ArgumentError('Item not found'),
    );
    updateQuantity(itemId, item.quantity + 1);
  }

  /// Decrements the quantity of a cart item by 1.
  ///
  /// If quantity becomes 0, removes the item.
  void decrementQuantity(String itemId) {
    final item = state.items.firstWhere(
      (item) => item.id == itemId,
      orElse: () => throw ArgumentError('Item not found'),
    );
    updateQuantity(itemId, item.quantity - 1);
  }

  /// Clears all items from the cart.
  void clearCart() {
    emit(CartState.initial());
    _log('Cart cleared');
  }

  /// Applies a discount to the cart.
  ///
  /// [discount] - The discount amount to apply.
  /// [promoCode] - Optional promo code associated with the discount.
  void applyDiscount(double discount, {String? promoCode}) {
    if (discount < 0) {
      _log('Invalid discount amount');
      return;
    }

    // Discount cannot exceed subtotal
    final maxDiscount = state.subtotal;
    final appliedDiscount = discount > maxDiscount ? maxDiscount : discount;

    emit(state.copyWith(
      discount: appliedDiscount,
      promoCode: promoCode,
    ));
    _log('Applied discount: $appliedDiscount');
  }

  /// Removes any applied discount.
  void removeDiscount() {
    emit(state.copyWith(
      discount: 0.0,
      clearPromoCode: true,
    ));
    _log('Discount removed');
  }

  /// Sets the delivery fee.
  ///
  /// [fee] - The delivery fee amount.
  void setDeliveryFee(double fee) {
    if (fee < 0) {
      _log('Invalid delivery fee');
      return;
    }

    emit(state.copyWith(deliveryFee: fee));
    _log('Set delivery fee: $fee');
  }

  /// Gets a cart item by ID.
  CartItem? getItemById(String itemId) {
    try {
      return state.items.firstWhere((item) => item.id == itemId);
    } catch (_) {
      return null;
    }
  }

  /// Checks if a menu item is in the cart.
  bool containsMenuItem(String menuItemId) {
    return state.items.any((item) => item.menuItem.id == menuItemId);
  }

  /// Gets the total quantity of a specific menu item in the cart.
  int getMenuItemQuantity(String menuItemId) {
    return state.items
        .where((item) => item.menuItem.id == menuItemId)
        .fold(0, (sum, item) => sum + item.quantity);
  }

  /// Logs debug messages.
  void _log(String message) {
    // TODO: Replace with proper logging
    print('[CartCubit] $message');
  }
}
