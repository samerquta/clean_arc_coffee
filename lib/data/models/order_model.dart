/// Order Data Models
///
/// This module provides data models for Order and OrderItem with JSON serialization.
///
/// **Handling Polymorphic Orders:**
///
/// Since Order is abstract with concrete subclasses (PickupOrder, DeliveryOrder, DineInOrder),
/// the model layer must:
/// 1. Parse the order type from JSON
/// 2. Create the appropriate model instance
/// 3. Convert to the correct domain entity type
///
/// **JSON Type Discrimination:**
/// ```json
/// {
///   "type": "delivery",
///   "delivery_address": "123 Main St",
///   "delivery_fee": 5.00
/// }
/// ```
library;

import '../../domain/entities/order.dart';

// =============================================================================
// ORDER ITEM MODEL
// =============================================================================

/// Data model for OrderItem with JSON serialization.
class OrderItemModel extends OrderItem {
  const OrderItemModel({
    required super.menuItemId,
    required super.menuItemName,
    required super.quantity,
    required super.customizations,
    required super.unitPrice,
    super.notes,
  });

  /// Creates an [OrderItemModel] from a JSON map.
  ///
  /// **Example JSON:**
  /// ```json
  /// {
  ///   "menu_item_id": "cof_001",
  ///   "menu_item_name": "Café Latte",
  ///   "quantity": 2,
  ///   "customizations": {
  ///     "size": "large",
  ///     "milk": "oat"
  ///   },
  ///   "unit_price": 5.50,
  ///   "notes": "Extra hot please"
  /// }
  /// ```
  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      menuItemId: json['menu_item_id'] as String? ?? '',
      menuItemName: json['menu_item_name'] as String? ?? '',
      quantity: json['quantity'] as int? ?? 1,
      customizations: Map<String, dynamic>.from(
        json['customizations'] as Map<String, dynamic>? ?? {},
      ),
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0.0,
      notes: json['notes'] as String?,
    );
  }

  /// Creates an [OrderItemModel] from a domain entity.
  factory OrderItemModel.fromEntity(OrderItem entity) {
    return OrderItemModel(
      menuItemId: entity.menuItemId,
      menuItemName: entity.menuItemName,
      quantity: entity.quantity,
      customizations: Map<String, dynamic>.from(entity.customizations),
      unitPrice: entity.unitPrice,
      notes: entity.notes,
    );
  }

  /// Converts this model to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'menu_item_id': menuItemId,
      'menu_item_name': menuItemName,
      'quantity': quantity,
      'customizations': customizations,
      'unit_price': unitPrice,
      if (notes != null) 'notes': notes,
    };
  }

  /// Converts this model to a domain entity.
  OrderItem toEntity() {
    return OrderItem(
      menuItemId: menuItemId,
      menuItemName: menuItemName,
      quantity: quantity,
      customizations: Map<String, dynamic>.from(customizations),
      unitPrice: unitPrice,
      notes: notes,
    );
  }

  /// Parses a list of order items from JSON.
  static List<OrderItemModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((json) => OrderItemModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}

// =============================================================================
// PICKUP ORDER MODEL
// =============================================================================

/// Data model for PickupOrder with JSON serialization.
class PickupOrderModel extends PickupOrder {
  const PickupOrderModel({
    required super.id,
    required super.userId,
    required super.shopId,
    required super.items,
    required super.status,
    required super.createdAt,
    super.updatedAt,
    super.orderNotes,
    super.estimatedPickupTime,
  });

  /// Creates a [PickupOrderModel] from a JSON map.
  factory PickupOrderModel.fromJson(Map<String, dynamic> json) {
    return PickupOrderModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      shopId: json['shop_id'] as String? ?? '',
      items: OrderItemModel.fromJsonList(json['items'] as List<dynamic>? ?? [])
          .map((m) => m.toEntity())
          .toList(),
      status: _parseOrderStatus(json['status'] as String?),
      createdAt: _parseDateTime(json['created_at']) ?? DateTime.now(),
      updatedAt: _parseDateTime(json['updated_at']),
      orderNotes: json['order_notes'] as String?,
      estimatedPickupTime: _parseDateTime(json['estimated_pickup_time']),
    );
  }

  /// Creates a [PickupOrderModel] from a domain entity.
  factory PickupOrderModel.fromEntity(PickupOrder entity) {
    return PickupOrderModel(
      id: entity.id,
      userId: entity.userId,
      shopId: entity.shopId,
      items: entity.items,
      status: entity.status,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      orderNotes: entity.orderNotes,
      estimatedPickupTime: entity.estimatedPickupTime,
    );
  }

  /// Converts this model to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'shop_id': shopId,
      'type': 'pickup',
      'items': items.map((i) => OrderItemModel.fromEntity(i).toJson()).toList(),
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (orderNotes != null) 'order_notes': orderNotes,
      if (estimatedPickupTime != null)
        'estimated_pickup_time': estimatedPickupTime!.toIso8601String(),
    };
  }

  /// Converts this model to a domain entity.
  PickupOrder toEntity() {
    return PickupOrder(
      id: id,
      userId: userId,
      shopId: shopId,
      items: items,
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt,
      orderNotes: orderNotes,
      estimatedPickupTime: estimatedPickupTime,
    );
  }
}

// =============================================================================
// DELIVERY ORDER MODEL
// =============================================================================

/// Data model for DeliveryOrder with JSON serialization.
class DeliveryOrderModel extends DeliveryOrder {
  const DeliveryOrderModel({
    required super.id,
    required super.userId,
    required super.shopId,
    required super.items,
    required super.status,
    required super.createdAt,
    required super.deliveryAddress,
    super.deliveryFee,
    super.updatedAt,
    super.orderNotes,
    super.estimatedDeliveryTime,
    super.driverName,
    super.driverPhone,
  });

  /// Creates a [DeliveryOrderModel] from a JSON map.
  factory DeliveryOrderModel.fromJson(Map<String, dynamic> json) {
    return DeliveryOrderModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      shopId: json['shop_id'] as String? ?? '',
      items: OrderItemModel.fromJsonList(json['items'] as List<dynamic>? ?? [])
          .map((m) => m.toEntity())
          .toList(),
      status: _parseOrderStatus(json['status'] as String?),
      createdAt: _parseDateTime(json['created_at']) ?? DateTime.now(),
      deliveryAddress: json['delivery_address'] as String? ?? '',
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ?? 0.0,
      updatedAt: _parseDateTime(json['updated_at']),
      orderNotes: json['order_notes'] as String?,
      estimatedDeliveryTime: _parseDateTime(json['estimated_delivery_time']),
      driverName: json['driver_name'] as String?,
      driverPhone: json['driver_phone'] as String?,
    );
  }

  /// Creates a [DeliveryOrderModel] from a domain entity.
  factory DeliveryOrderModel.fromEntity(DeliveryOrder entity) {
    return DeliveryOrderModel(
      id: entity.id,
      userId: entity.userId,
      shopId: entity.shopId,
      items: entity.items,
      status: entity.status,
      createdAt: entity.createdAt,
      deliveryAddress: entity.deliveryAddress,
      deliveryFee: entity.deliveryFee,
      updatedAt: entity.updatedAt,
      orderNotes: entity.orderNotes,
      estimatedDeliveryTime: entity.estimatedDeliveryTime,
      driverName: entity.driverName,
      driverPhone: entity.driverPhone,
    );
  }

  /// Converts this model to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'shop_id': shopId,
      'type': 'delivery',
      'items': items.map((i) => OrderItemModel.fromEntity(i).toJson()).toList(),
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
      'delivery_address': deliveryAddress,
      'delivery_fee': deliveryFee,
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (orderNotes != null) 'order_notes': orderNotes,
      if (estimatedDeliveryTime != null)
        'estimated_delivery_time': estimatedDeliveryTime!.toIso8601String(),
      if (driverName != null) 'driver_name': driverName,
      if (driverPhone != null) 'driver_phone': driverPhone,
    };
  }

  /// Converts this model to a domain entity.
  DeliveryOrder toEntity() {
    return DeliveryOrder(
      id: id,
      userId: userId,
      shopId: shopId,
      items: items,
      status: status,
      createdAt: createdAt,
      deliveryAddress: deliveryAddress,
      deliveryFee: deliveryFee,
      updatedAt: updatedAt,
      orderNotes: orderNotes,
      estimatedDeliveryTime: estimatedDeliveryTime,
      driverName: driverName,
      driverPhone: driverPhone,
    );
  }
}

// =============================================================================
// DINE-IN ORDER MODEL
// =============================================================================

/// Data model for DineInOrder with JSON serialization.
class DineInOrderModel extends DineInOrder {
  const DineInOrderModel({
    required super.id,
    required super.userId,
    required super.shopId,
    required super.items,
    required super.status,
    required super.createdAt,
    required super.tableNumber,
    super.guestCount,
    super.updatedAt,
    super.orderNotes,
  });

  /// Creates a [DineInOrderModel] from a JSON map.
  factory DineInOrderModel.fromJson(Map<String, dynamic> json) {
    return DineInOrderModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      shopId: json['shop_id'] as String? ?? '',
      items: OrderItemModel.fromJsonList(json['items'] as List<dynamic>? ?? [])
          .map((m) => m.toEntity())
          .toList(),
      status: _parseOrderStatus(json['status'] as String?),
      createdAt: _parseDateTime(json['created_at']) ?? DateTime.now(),
      tableNumber: json['table_number'] as String? ?? '',
      guestCount: json['guest_count'] as int? ?? 1,
      updatedAt: _parseDateTime(json['updated_at']),
      orderNotes: json['order_notes'] as String?,
    );
  }

  /// Creates a [DineInOrderModel] from a domain entity.
  factory DineInOrderModel.fromEntity(DineInOrder entity) {
    return DineInOrderModel(
      id: entity.id,
      userId: entity.userId,
      shopId: entity.shopId,
      items: entity.items,
      status: entity.status,
      createdAt: entity.createdAt,
      tableNumber: entity.tableNumber,
      guestCount: entity.guestCount,
      updatedAt: entity.updatedAt,
      orderNotes: entity.orderNotes,
    );
  }

  /// Converts this model to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'shop_id': shopId,
      'type': 'dinein',
      'items': items.map((i) => OrderItemModel.fromEntity(i).toJson()).toList(),
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
      'table_number': tableNumber,
      'guest_count': guestCount,
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (orderNotes != null) 'order_notes': orderNotes,
    };
  }

  /// Converts this model to a domain entity.
  DineInOrder toEntity() {
    return DineInOrder(
      id: id,
      userId: userId,
      shopId: shopId,
      items: items,
      status: status,
      createdAt: createdAt,
      tableNumber: tableNumber,
      guestCount: guestCount,
      updatedAt: updatedAt,
      orderNotes: orderNotes,
    );
  }
}

// =============================================================================
// ORDER MODEL FACTORY
// =============================================================================

/// Factory class for parsing orders based on their type.
class OrderModelFactory {
  /// Parses an order from JSON, determining the correct type.
  ///
  /// Uses the 'type' field to resolve to the appropriate Order subclass.
  static Order fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? 'pickup';

    switch (type.toLowerCase()) {
      case 'pickup':
        return PickupOrderModel.fromJson(json).toEntity();
      case 'delivery':
        return DeliveryOrderModel.fromJson(json).toEntity();
      case 'dinein':
      case 'dine_in':
        return DineInOrderModel.fromJson(json).toEntity();
      default:
        throw ArgumentError('Unknown order type: $type');
    }
  }

  /// Parses a list of orders from a JSON array.
  static List<Order> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((json) => fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Converts a domain entity to JSON.
  static Map<String, dynamic> toJson(Order entity) {
    if (entity is PickupOrder) {
      return PickupOrderModel.fromEntity(entity).toJson();
    } else if (entity is DeliveryOrder) {
      return DeliveryOrderModel.fromEntity(entity).toJson();
    } else if (entity is DineInOrder) {
      return DineInOrderModel.fromEntity(entity).toJson();
    } else {
      throw ArgumentError('Unknown order type: ${entity.runtimeType}');
    }
  }
}

// =============================================================================
// HELPER FUNCTIONS
// =============================================================================

/// Parses an OrderStatus from a string.
OrderStatus _parseOrderStatus(String? status) {
  switch (status?.toLowerCase()) {
    case 'pending':
      return OrderStatus.pending;
    case 'confirmed':
      return OrderStatus.confirmed;
    case 'preparing':
      return OrderStatus.preparing;
    case 'ready':
      return OrderStatus.ready;
    case 'delivering':
      return OrderStatus.delivering;
    case 'completed':
      return OrderStatus.completed;
    case 'cancelled':
      return OrderStatus.cancelled;
    default:
      return OrderStatus.pending;
  }
}

/// Parses a DateTime from various formats.
DateTime? _parseDateTime(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is String) {
    return DateTime.tryParse(value);
  }
  if (value is int) {
    // Unix timestamp in milliseconds
    return DateTime.fromMillisecondsSinceEpoch(value);
  }
  return null;
}
