/// Order Entity and Related Classes
///
/// This module demonstrates OOP principles through an order management system.
///
/// **OOP Principles Used:**
///
/// - **Composition**: [Order] is composed of [OrderItem] objects, establishing
///   a "has-a" relationship. This allows orders to contain multiple items while
///   each item maintains its own state.
///
/// - **Encapsulation**: Order calculations (total price, item count) are
///   encapsulated within the class, hiding implementation details.
///
/// - **Type Safety**: Using enums ([OrderStatus], [OrderType]) instead of strings
///   ensures type safety and prevents invalid states.
///
/// - **Immutability**: All fields are final, and modifications create new instances
///   via copyWith methods, preventing side effects.
library;

import 'package:equatable/equatable.dart';

// =============================================================================
// ENUMS
// =============================================================================

/// Represents the current status of an order.
///
/// The order lifecycle flows: pending → confirmed → preparing → ready →
/// (delivering for delivery orders) → completed
///
/// An order can be cancelled at any point before completion.
enum OrderStatus {
  /// Order has been placed but not yet confirmed by the shop
  pending,

  /// Order has been confirmed by the shop
  confirmed,

  /// Order is being prepared
  preparing,

  /// Order is ready for pickup or delivery
  ready,

  /// Order is out for delivery (delivery orders only)
  delivering,

  /// Order has been completed successfully
  completed,

  /// Order has been cancelled
  cancelled,
}

/// Represents the type of order fulfillment.
enum OrderType {
  /// Customer will pick up the order at the shop
  pickup,

  /// Order will be delivered to the customer
  delivery,

  /// Customer will dine in at the shop
  dinein,
}

// =============================================================================
// ORDER ITEM
// =============================================================================

/// Represents a single item within an order.
///
/// **OOP Principles:**
/// - **Encapsulation**: Contains all data related to a line item including
///   customizations and calculated price.
/// - **Immutability**: Final fields ensure the item cannot be modified after creation.
///
/// ```dart
/// final orderItem = OrderItem(
///   menuItemId: 'latte-001',
///   quantity: 2,
///   customizations: {'size': 'large', 'milk': 'oat'},
///   unitPrice: 5.25,
/// );
///
/// print(orderItem.totalPrice); // 10.50
/// ```
class OrderItem extends Equatable {
  /// ID of the menu item
  final String menuItemId;

  /// Name of the menu item (for display purposes)
  final String menuItemName;

  /// Quantity ordered
  final int quantity;

  /// Map of customizations applied to this item
  final Map<String, dynamic> customizations;

  /// Price per unit after customizations
  final double unitPrice;

  /// Optional special instructions
  final String? notes;

  const OrderItem({
    required this.menuItemId,
    required this.menuItemName,
    required this.quantity,
    required this.customizations,
    required this.unitPrice,
    this.notes,
  });

  /// Total price for this line item (quantity × unit price)
  double get totalPrice => quantity * unitPrice;

  /// Creates a copy with modified fields
  OrderItem copyWith({
    String? menuItemId,
    String? menuItemName,
    int? quantity,
    Map<String, dynamic>? customizations,
    double? unitPrice,
    String? notes,
  }) {
    return OrderItem(
      menuItemId: menuItemId ?? this.menuItemId,
      menuItemName: menuItemName ?? this.menuItemName,
      quantity: quantity ?? this.quantity,
      customizations: customizations ?? this.customizations,
      unitPrice: unitPrice ?? this.unitPrice,
      notes: notes ?? this.notes,
    );
  }

  /// Returns a formatted customizations string
  String get formattedCustomizations {
    if (customizations.isEmpty) return 'No customizations';
    return customizations.entries
        .map((e) => '${e.key}: ${e.value}')
        .join(', ');
  }

  @override
  List<Object?> get props => [
        menuItemId,
        menuItemName,
        quantity,
        customizations,
        unitPrice,
        notes,
      ];

  @override
  String toString() {
    return 'OrderItem($menuItemName x$quantity @ \$${unitPrice.toStringAsFixed(2)})';
  }
}

// =============================================================================
// ORDER ABSTRACT CLASS
// =============================================================================

/// Abstract base class for orders.
///
/// **OOP Principles:**
/// - **Abstraction**: Defines the common interface for all order types while
///   allowing subclasses to provide specific implementations.
/// - **Composition**: Contains a list of [OrderItem] objects.
/// - **Encapsulation**: Provides computed properties (totalPrice, itemCount)
///   that hide the calculation logic.
///
/// This class can be extended for different order types with specific
/// requirements (e.g., DeliveryOrder with delivery address, DineInOrder with table number).
abstract class Order extends Equatable {
  /// Unique identifier for the order
  final String id;

  /// ID of the user who placed the order
  final String userId;

  /// ID of the coffee shop
  final String shopId;

  /// List of items in the order
  final List<OrderItem> items;

  /// Current status of the order
  final OrderStatus status;

  /// Type of order (pickup, delivery, dine-in)
  final OrderType type;

  /// When the order was created
  final DateTime createdAt;

  /// When the order was last updated
  final DateTime? updatedAt;

  /// Optional notes for the entire order
  final String? orderNotes;

  const Order({
    required this.id,
    required this.userId,
    required this.shopId,
    required this.items,
    required this.status,
    required this.type,
    required this.createdAt,
    this.updatedAt,
    this.orderNotes,
  });

  /// Calculates the subtotal (sum of all item prices)
  double get subtotal => items.fold(0.0, (sum, item) => sum + item.totalPrice);

  /// Abstract method for calculating the total price.
  /// Subclasses implement this to include fees, taxes, discounts, etc.
  double get totalPrice;

  /// Total number of items in the order
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  /// Whether the order can be cancelled
  bool get canBeCancelled =>
      status == OrderStatus.pending || status == OrderStatus.confirmed;

  /// Whether the order is active (not completed or cancelled)
  bool get isActive =>
      status != OrderStatus.completed && status != OrderStatus.cancelled;

  /// Returns a human-readable status string
  String get statusText {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.ready:
        return 'Ready';
      case OrderStatus.delivering:
        return 'On the way';
      case OrderStatus.completed:
        return 'Completed';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        shopId,
        items,
        status,
        type,
        createdAt,
        updatedAt,
        orderNotes,
      ];
}

// =============================================================================
// PICKUP ORDER
// =============================================================================

/// Order for in-store pickup.
class PickupOrder extends Order {
  /// Estimated pickup time
  final DateTime? estimatedPickupTime;

  const PickupOrder({
    required super.id,
    required super.userId,
    required super.shopId,
    required super.items,
    required super.status,
    required super.createdAt,
    super.updatedAt,
    super.orderNotes,
    this.estimatedPickupTime,
  }) : super(type: OrderType.pickup);

  @override
  double get totalPrice => subtotal; // No additional fees for pickup

  PickupOrder copyWith({
    String? id,
    String? userId,
    String? shopId,
    List<OrderItem>? items,
    OrderStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? orderNotes,
    DateTime? estimatedPickupTime,
  }) {
    return PickupOrder(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      shopId: shopId ?? this.shopId,
      items: items ?? this.items,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      orderNotes: orderNotes ?? this.orderNotes,
      estimatedPickupTime: estimatedPickupTime ?? this.estimatedPickupTime,
    );
  }

  @override
  List<Object?> get props => [...super.props, estimatedPickupTime];
}

// =============================================================================
// DELIVERY ORDER
// =============================================================================

/// Order for delivery to customer's address.
class DeliveryOrder extends Order {
  /// Delivery address
  final String deliveryAddress;

  /// Delivery fee
  final double deliveryFee;

  /// Estimated delivery time
  final DateTime? estimatedDeliveryTime;

  /// Driver's name (when assigned)
  final String? driverName;

  /// Driver's phone (when assigned)
  final String? driverPhone;

  const DeliveryOrder({
    required super.id,
    required super.userId,
    required super.shopId,
    required super.items,
    required super.status,
    required super.createdAt,
    required this.deliveryAddress,
    this.deliveryFee = 0.0,
    super.updatedAt,
    super.orderNotes,
    this.estimatedDeliveryTime,
    this.driverName,
    this.driverPhone,
  }) : super(type: OrderType.delivery);

  @override
  double get totalPrice => subtotal + deliveryFee;

  DeliveryOrder copyWith({
    String? id,
    String? userId,
    String? shopId,
    List<OrderItem>? items,
    OrderStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? orderNotes,
    String? deliveryAddress,
    double? deliveryFee,
    DateTime? estimatedDeliveryTime,
    String? driverName,
    String? driverPhone,
  }) {
    return DeliveryOrder(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      shopId: shopId ?? this.shopId,
      items: items ?? this.items,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      orderNotes: orderNotes ?? this.orderNotes,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      estimatedDeliveryTime: estimatedDeliveryTime ?? this.estimatedDeliveryTime,
      driverName: driverName ?? this.driverName,
      driverPhone: driverPhone ?? this.driverPhone,
    );
  }

  @override
  List<Object?> get props => [
        ...super.props,
        deliveryAddress,
        deliveryFee,
        estimatedDeliveryTime,
        driverName,
        driverPhone,
      ];
}

// =============================================================================
// DINE-IN ORDER
// =============================================================================

/// Order for dining in at the coffee shop.
class DineInOrder extends Order {
  /// Table number
  final String tableNumber;

  /// Number of guests
  final int guestCount;

  const DineInOrder({
    required super.id,
    required super.userId,
    required super.shopId,
    required super.items,
    required super.status,
    required super.createdAt,
    required this.tableNumber,
    this.guestCount = 1,
    super.updatedAt,
    super.orderNotes,
  }) : super(type: OrderType.dinein);

  @override
  double get totalPrice => subtotal; // No additional fees for dine-in

  DineInOrder copyWith({
    String? id,
    String? userId,
    String? shopId,
    List<OrderItem>? items,
    OrderStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? orderNotes,
    String? tableNumber,
    int? guestCount,
  }) {
    return DineInOrder(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      shopId: shopId ?? this.shopId,
      items: items ?? this.items,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      orderNotes: orderNotes ?? this.orderNotes,
      tableNumber: tableNumber ?? this.tableNumber,
      guestCount: guestCount ?? this.guestCount,
    );
  }

  @override
  List<Object?> get props => [...super.props, tableNumber, guestCount];
}
