/// Order Use Cases
///
/// These use cases encapsulate business logic for order management.
///
/// **Order Business Rules:**
/// - Orders must have at least one item
/// - Order total must be positive
/// - Only pending/confirmed orders can be cancelled
/// - All required fields must be present
///
/// **Use Case Design:**
/// Each use case has a single `call()` method (callable class pattern).
/// This makes them easy to use and test:
/// ```dart
/// final result = await placeOrderUseCase(order);
/// ```
library;

import 'package:dartz/dartz.dart' hide Order;

import '../../core/errors/failures.dart';
import '../entities/order.dart';
import '../repositories/order_repository.dart';

// =============================================================================
// PLACE ORDER USE CASE
// =============================================================================

/// Places a new order with comprehensive validation.
///
/// **Validation Rules:**
/// 1. Order must have at least one item
/// 2. Each item must have positive quantity
/// 3. Order total must be positive
/// 4. Required fields must be present
///
/// This is the most complex use case because order placement involves
/// significant business logic validation.
class PlaceOrderUseCase {
  final OrderRepository repository;

  PlaceOrderUseCase({required this.repository});

  /// Executes the use case.
  ///
  /// [order] - The order to place.
  ///
  /// Returns [Left] with [ValidationFailure] if order is invalid.
  /// Returns [Right] with created [Order] on success.
  Future<Either<Failure, Order>> call(Order order) async {
    // Validation 1: Order must have items
    if (order.items.isEmpty) {
      return Left(ValidationFailure(
        message: 'Order must contain at least one item',
        field: 'items',
      ));
    }

    // Validation 2: Each item must have valid quantity
    for (final item in order.items) {
      if (item.quantity <= 0) {
        return Left(ValidationFailure(
          message: 'Item "${item.menuItemName}" must have a positive quantity',
          field: 'items.quantity',
        ));
      }

      if (item.unitPrice < 0) {
        return Left(ValidationFailure(
          message: 'Item "${item.menuItemName}" has an invalid price',
          field: 'items.unitPrice',
        ));
      }
    }

    // Validation 3: Order total must be positive
    if (order.totalPrice <= 0) {
      return Left(ValidationFailure(
        message: 'Order total must be positive',
        field: 'totalPrice',
      ));
    }

    // Validation 4: User ID must be present
    if (order.userId.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'User ID is required',
        field: 'userId',
      ));
    }

    // Validation 5: Shop ID must be present
    if (order.shopId.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'Shop ID is required',
        field: 'shopId',
      ));
    }

    // Validation 6: Delivery orders must have address
    if (order is DeliveryOrder && order.deliveryAddress.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'Delivery address is required for delivery orders',
        field: 'deliveryAddress',
      ));
    }

    // Validation 7: Dine-in orders must have table number
    if (order is DineInOrder && order.tableNumber.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'Table number is required for dine-in orders',
        field: 'tableNumber',
      ));
    }

    // All validations passed - delegate to repository
    return repository.placeOrder(order);
  }
}

// =============================================================================
// GET USER ORDERS USE CASE
// =============================================================================

/// Retrieves all orders for a user.
///
/// Simple delegation with user ID validation.
class GetUserOrdersUseCase {
  final OrderRepository repository;

  GetUserOrdersUseCase({required this.repository});

  /// Executes the use case.
  ///
  /// [userId] - The user's unique identifier.
  ///
  /// Returns [Left] with [ValidationFailure] if userId is empty.
  /// Returns [Right] with list of [Order] on success.
  Future<Either<Failure, List<Order>>> call(String userId) async {
    // Validation: userId must not be empty
    if (userId.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'User ID is required',
        field: 'userId',
      ));
    }

    return repository.getUserOrders(userId);
  }
}

// =============================================================================
// GET ORDER BY ID USE CASE
// =============================================================================

/// Retrieves a specific order by its ID.
class GetOrderByIdUseCase {
  final OrderRepository repository;

  GetOrderByIdUseCase({required this.repository});

  /// Executes the use case.
  ///
  /// [orderId] - The order's unique identifier.
  Future<Either<Failure, Order>> call(String orderId) async {
    if (orderId.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'Order ID is required',
        field: 'orderId',
      ));
    }

    return repository.getOrderById(orderId);
  }
}

// =============================================================================
// TRACK ORDER USE CASE
// =============================================================================

/// Provides real-time tracking of an order's status.
///
/// Returns a Stream that emits updates whenever the order status changes.
class TrackOrderUseCase {
  final OrderRepository repository;

  TrackOrderUseCase({required this.repository});

  /// Executes the use case.
  ///
  /// [orderId] - The order's unique identifier.
  ///
  /// Returns a Stream of [Order] updates.
  /// Throws [ArgumentError] if orderId is empty.
  Stream<Order> call(String orderId) {
    if (orderId.trim().isEmpty) {
      throw ArgumentError('Order ID cannot be empty');
    }

    return repository.trackOrder(orderId);
  }
}

// =============================================================================
// CANCEL ORDER USE CASE
// =============================================================================

/// Cancels an existing order.
///
/// **Business Rules:**
/// - Only orders with status 'pending' or 'confirmed' can be cancelled
/// - Orders that are 'preparing', 'ready', 'delivering', or 'completed' cannot be cancelled
/// - Already cancelled orders cannot be cancelled again
class CancelOrderUseCase {
  final OrderRepository repository;

  CancelOrderUseCase({required this.repository});

  /// Executes the use case.
  ///
  /// [orderId] - The order's unique identifier.
  ///
  /// Returns [Left] with [ValidationFailure] if order cannot be cancelled.
  /// Returns [Right] with void on successful cancellation.
  Future<Either<Failure, void>> call(String orderId) async {
    // Validation: orderId must not be empty
    if (orderId.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'Order ID is required',
        field: 'orderId',
      ));
    }

    // First, fetch the order to check its status
    final orderResult = await repository.getOrderById(orderId);

    return orderResult.fold(
      (failure) => Left(failure),
      (order) async {
        // Business logic: check if order can be cancelled
        if (!_canBeCancelled(order.status)) {
          return Left(ValidationFailure(
            message: 'Order cannot be cancelled. Status: ${order.status.name}',
            code: 'ORDER_NOT_CANCELLABLE',
          ));
        }

        // Order can be cancelled - proceed
        return repository.cancelOrder(orderId);
      },
    );
  }

  /// Checks if an order with the given status can be cancelled.
  bool _canBeCancelled(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
      case OrderStatus.confirmed:
        return true;
      case OrderStatus.preparing:
      case OrderStatus.ready:
      case OrderStatus.delivering:
      case OrderStatus.completed:
      case OrderStatus.cancelled:
        return false;
    }
  }
}

// =============================================================================
// GET ACTIVE ORDERS USE CASE
// =============================================================================

/// Retrieves active (non-completed, non-cancelled) orders for a user.
class GetActiveOrdersUseCase {
  final OrderRepository repository;

  GetActiveOrdersUseCase({required this.repository});

  /// Executes the use case.
  ///
  /// [userId] - The user's unique identifier.
  Future<Either<Failure, List<Order>>> call(String userId) async {
    if (userId.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'User ID is required',
        field: 'userId',
      ));
    }

    return repository.getActiveOrders(userId);
  }
}

// =============================================================================
// REORDER USE CASE
// =============================================================================

/// Creates a new order based on a previous order.
///
/// Useful for quickly reordering favorite items.
class ReorderUseCase {
  final OrderRepository repository;

  ReorderUseCase({required this.repository});

  /// Executes the use case.
  ///
  /// [previousOrderId] - The ID of the order to replicate.
  Future<Either<Failure, Order>> call(String previousOrderId) async {
    if (previousOrderId.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'Previous order ID is required',
        field: 'previousOrderId',
      ));
    }

    return repository.reorder(previousOrderId);
  }
}
