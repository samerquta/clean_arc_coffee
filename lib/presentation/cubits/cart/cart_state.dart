/// Cart State
///
/// Represents the complete state of the shopping cart.
///
/// **Design:**
/// - Immutable state with copyWith
/// - Computed properties for totals
/// - Factory constructor for initial state
library;

import 'package:equatable/equatable.dart';

import '../../../domain/entities/cart_item.dart';

/// Represents the shopping cart state.
///
/// **Business Rules:**
/// - Cart can only contain items from one shop at a time
/// - Subtotal is sum of all item prices
/// - Total includes delivery fee and discounts
class CartState extends Equatable {
  /// Items in the cart.
  final List<CartItem> items;

  /// The shop ID for items in the cart.
  ///
  /// Null when cart is empty. Items from different shops cannot be mixed.
  final String? shopId;

  /// Delivery fee for the order.
  final double deliveryFee;

  /// Applied discount amount.
  final double discount;

  /// Optional promo code applied.
  final String? promoCode;

  const CartState({
    required this.items,
    this.shopId,
    this.deliveryFee = 0.0,
    this.discount = 0.0,
    this.promoCode,
  });

  /// Creates an empty cart state.
  factory CartState.initial() {
    return const CartState(items: []);
  }

  /// Sum of all item prices before delivery and discounts.
  double get subtotal {
    return items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  /// Final total including delivery and discounts.
  double get total {
    final calculatedTotal = subtotal + deliveryFee - discount;
    return calculatedTotal < 0 ? 0 : calculatedTotal;
  }

  /// Total number of items (sum of quantities).
  int get itemCount {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }

  /// Number of unique items (ignoring quantity).
  int get uniqueItemCount => items.length;

  /// Whether the cart is empty.
  bool get isEmpty => items.isEmpty;

  /// Whether the cart has items.
  bool get isNotEmpty => items.isNotEmpty;

  /// Whether a promo code is applied.
  bool get hasPromoCode => promoCode != null && promoCode!.isNotEmpty;

  /// Creates a copy with updated properties.
  CartState copyWith({
    List<CartItem>? items,
    String? shopId,
    double? deliveryFee,
    double? discount,
    String? promoCode,
    // Special flags for nullable fields
    bool clearShopId = false,
    bool clearPromoCode = false,
  }) {
    return CartState(
      items: items ?? this.items,
      shopId: clearShopId ? null : (shopId ?? this.shopId),
      deliveryFee: deliveryFee ?? this.deliveryFee,
      discount: discount ?? this.discount,
      promoCode: clearPromoCode ? null : (promoCode ?? this.promoCode),
    );
  }

  @override
  List<Object?> get props => [items, shopId, deliveryFee, discount, promoCode];
}
