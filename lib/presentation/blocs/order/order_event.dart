/// Order BLoC Events
///
/// Events for order management including placement, tracking, and cancellation.
library;

import 'package:equatable/equatable.dart';

import '../../../domain/entities/order.dart';

/// Base class for all order-related events.
sealed class OrderEvent extends Equatable {
  const OrderEvent();
}

/// Event to place a new order.
///
/// Triggered when:
/// - User confirms checkout
/// - User taps "Place Order" button
final class PlaceOrder extends OrderEvent {
  /// The order to place.
  final Order order;

  const PlaceOrder({required this.order});

  @override
  List<Object?> get props => [order];
}

/// Event to load a user's order history.
///
/// Triggered when:
/// - User navigates to "My Orders" screen
/// - User pulls to refresh order list
final class LoadUserOrders extends OrderEvent {
  /// The user ID to load orders for.
  final String userId;

  const LoadUserOrders({required this.userId});

  @override
  List<Object?> get props => [userId];
}

/// Event to start tracking an order in real-time.
///
/// Triggered when:
/// - Order is placed successfully
/// - User opens order tracking screen
final class TrackOrder extends OrderEvent {
  /// The order ID to track.
  final String orderId;

  const TrackOrder({required this.orderId});

  @override
  List<Object?> get props => [orderId];
}

/// Event when order status is updated (from tracking stream).
///
/// This is an internal event added by the BLoC when the tracking
/// stream emits a new order state. It's not typically dispatched
/// by the UI directly.
final class OrderStatusUpdated extends OrderEvent {
  /// The updated order.
  final Order order;

  const OrderStatusUpdated({required this.order});

  @override
  List<Object?> get props => [order];
}

/// Event to cancel an order.
///
/// Triggered when:
/// - User taps "Cancel Order" button
final class CancelOrder extends OrderEvent {
  /// The order ID to cancel.
  final String orderId;

  /// Optional: user ID to reload orders after cancellation.
  final String? userId;

  const CancelOrder({
    required this.orderId,
    this.userId,
  });

  @override
  List<Object?> get props => [orderId, userId];
}

/// Event to stop tracking (clean up stream).
///
/// Triggered when:
/// - User leaves tracking screen
/// - Order reaches terminal state (completed/cancelled)
final class StopTracking extends OrderEvent {
  const StopTracking();

  @override
  List<Object?> get props => [];
}

/// Event to reload a specific order.
final class RefreshOrder extends OrderEvent {
  final String orderId;

  const RefreshOrder({required this.orderId});

  @override
  List<Object?> get props => [orderId];
}
