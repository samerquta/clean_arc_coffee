/// Order BLoC States
///
/// States representing the various stages of order operations.
library;

import 'package:equatable/equatable.dart';

import '../../../domain/entities/order.dart';

/// Base class for all order-related states.
sealed class OrderState extends Equatable {
  const OrderState();
}

/// Initial state before any order operations.
final class OrderInitial extends OrderState {
  const OrderInitial();

  @override
  List<Object?> get props => [];
}

// =============================================================================
// ORDER PLACEMENT STATES
// =============================================================================

/// State while an order is being placed.
///
/// UI should show:
/// - Loading indicator
/// - Disable checkout button
/// - "Placing your order..." message
final class OrderPlacing extends OrderState {
  const OrderPlacing();

  @override
  List<Object?> get props => [];
}

/// State after an order has been successfully placed.
///
/// UI should show:
/// - Order confirmation
/// - Order details
/// - "Track Order" button
final class OrderPlaced extends OrderState {
  /// The placed order with server-assigned ID.
  final Order order;

  const OrderPlaced({required this.order});

  @override
  List<Object?> get props => [order];
}

// =============================================================================
// ORDER HISTORY STATES
// =============================================================================

/// State while loading user's orders.
final class OrdersLoading extends OrderState {
  const OrdersLoading();

  @override
  List<Object?> get props => [];
}

/// State when user's orders have been loaded.
///
/// UI should show:
/// - List of orders
/// - Each order with status indicator
/// - "No orders" message if empty
final class OrdersLoaded extends OrderState {
  /// List of user's orders.
  final List<Order> orders;

  /// The user ID these orders belong to.
  final String userId;

  const OrdersLoaded({
    required this.orders,
    required this.userId,
  });

  /// Active orders (not completed or cancelled).
  List<Order> get activeOrders =>
      orders.where((o) => o.isActive).toList();

  /// Completed orders.
  List<Order> get completedOrders =>
      orders.where((o) => o.status == OrderStatus.completed).toList();

  /// Cancelled orders.
  List<Order> get cancelledOrders =>
      orders.where((o) => o.status == OrderStatus.cancelled).toList();

  @override
  List<Object?> get props => [orders, userId];
}

// =============================================================================
// ORDER TRACKING STATES
// =============================================================================

/// State while tracking an order in real-time.
///
/// UI should show:
/// - Current order status
/// - Progress indicator (pending → confirmed → preparing → ready → completed)
/// - Estimated time if available
final class OrderTracking extends OrderState {
  /// The order being tracked with current status.
  final Order order;

  /// Whether tracking stream is active.
  final bool isTracking;

  const OrderTracking({
    required this.order,
    this.isTracking = true,
  });

  /// Copies with updated order.
  OrderTracking copyWith({
    Order? order,
    bool? isTracking,
  }) {
    return OrderTracking(
      order: order ?? this.order,
      isTracking: isTracking ?? this.isTracking,
    );
  }

  @override
  List<Object?> get props => [order, isTracking];
}

// =============================================================================
// ORDER CANCELLATION STATES
// =============================================================================

/// State while an order is being cancelled.
final class OrderCancelling extends OrderState {
  /// The order ID being cancelled.
  final String orderId;

  const OrderCancelling({required this.orderId});

  @override
  List<Object?> get props => [orderId];
}

/// State after an order has been cancelled successfully.
final class OrderCancelled extends OrderState {
  /// The cancelled order ID.
  final String orderId;

  const OrderCancelled({required this.orderId});

  @override
  List<Object?> get props => [orderId];
}

// =============================================================================
// ERROR STATE
// =============================================================================

/// State when an order operation fails.
///
/// UI should show:
/// - Error message
/// - Retry button
final class OrderError extends OrderState {
  /// Human-readable error message.
  final String message;

  /// Error code for programmatic handling.
  final String? code;

  /// Previous state to potentially restore.
  final OrderState? previousState;

  const OrderError({
    required this.message,
    this.code,
    this.previousState,
  });

  @override
  List<Object?> get props => [message, code, previousState];
}
