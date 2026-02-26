/// Order Repository Interface
///
/// This abstract class defines the contract for order-related data operations.
/// It follows the **Dependency Inversion Principle (DIP)** from SOLID.
///
/// **Why Abstract Repositories?**
///
/// The domain layer should be completely independent of external concerns:
/// - It shouldn't know if data comes from REST API, GraphQL, or local database
/// - It shouldn't know about HTTP clients, SQL queries, or file I/O
/// - It only defines WHAT it needs, not HOW it's obtained
///
/// This abstraction enables:
/// - **Unit Testing**: Mock the repository to test use cases in isolation
/// - **Flexibility**: Change data source implementation without affecting business logic
/// - **Offline Support**: Easy to implement offline-first with cache fallback
///
/// **Real-World Example:**
/// ```dart
/// // In production, this might use REST API + SQLite cache
/// class OrderRepositoryImpl implements OrderRepository {
///   final RemoteDataSource remote;
///   final LocalDataSource local;
///   // Implementation details...
/// }
///
/// // In tests, you can use a simple mock
/// class MockOrderRepository implements OrderRepository {
///   @override
///   Future<Either<Failure, Order>> placeOrder(Order order) async {
///     return Right(order.copyWith(id: 'mock-id'));
///   }
/// }
/// ```
library;

// Note: We hide 'Order' from dartz because it conflicts with our Order entity
import 'package:dartz/dartz.dart' hide Order;

import '../../core/errors/failures.dart';
import '../entities/order.dart';

/// Abstract repository interface for order operations.
///
/// This interface defines all operations related to order management.
/// The implementation handles communication with APIs and local storage.
abstract class OrderRepository {
  /// Places a new order.
  ///
  /// [order] - The order to be placed (without server-assigned fields like ID).
  ///
  /// Returns [Right] with the created [Order] including server-assigned fields.
  /// Returns [Left] with [ValidationFailure] if order is invalid.
  /// Returns [Left] with [ServerFailure] on server errors.
  /// Returns [Left] with [NetworkFailure] on connection issues.
  ///
  /// **Implementation Notes:**
  /// - Should validate order before sending to server
  /// - Should save order to local cache after successful creation
  /// - May trigger push notification subscription for order updates
  Future<Either<Failure, Order>> placeOrder(Order order);

  /// Retrieves all orders for a specific user.
  ///
  /// [userId] - The unique identifier of the user.
  ///
  /// Returns [Right] with list of [Order] sorted by creation date (newest first).
  /// Returns [Left] with a [Failure] on error.
  ///
  /// **Implementation Notes:**
  /// - Should implement pagination for users with many orders
  /// - Should cache results for offline access
  /// - Consider filtering by order status (active vs. completed)
  Future<Either<Failure, List<Order>>> getUserOrders(String userId);

  /// Retrieves a specific order by its ID.
  ///
  /// [orderId] - The unique identifier of the order.
  ///
  /// Returns [Right] with the [Order] on success.
  /// Returns [Left] with [NotFoundFailure] if order doesn't exist.
  /// Returns [Left] with [AuthFailure] if user doesn't own the order.
  Future<Either<Failure, Order>> getOrderById(String orderId);

  /// Provides real-time order status updates.
  ///
  /// [orderId] - The unique identifier of the order to track.
  ///
  /// Returns a [Stream] that emits [Order] updates whenever the order status
  /// changes. The stream should complete when the order reaches a terminal
  /// state (completed or cancelled).
  ///
  /// **Implementation Notes:**
  /// - Could use WebSocket, SSE, or polling
  /// - Should handle reconnection on connection loss
  /// - Should unsubscribe when order is completed/cancelled
  ///
  /// **Usage Example:**
  /// ```dart
  /// repository.trackOrder(orderId).listen((order) {
  ///   print('Order status: ${order.status}');
  ///   if (order.status == OrderStatus.ready) {
  ///     notifyUser('Your order is ready!');
  ///   }
  /// });
  /// ```
  Stream<Order> trackOrder(String orderId);

  /// Cancels an existing order.
  ///
  /// [orderId] - The unique identifier of the order to cancel.
  ///
  /// Returns [Right] with [void] on successful cancellation.
  /// Returns [Left] with [NotFoundFailure] if order doesn't exist.
  /// Returns [Left] with [ValidationFailure] if order cannot be cancelled
  ///   (e.g., already preparing, completed, or already cancelled).
  /// Returns [Left] with [AuthFailure] if user doesn't own the order.
  ///
  /// **Business Rules:**
  /// - Orders can only be cancelled in 'pending' or 'confirmed' status
  /// - May have a time limit for cancellation
  /// - May trigger refund process
  Future<Either<Failure, void>> cancelOrder(String orderId);

  /// Updates an existing order (e.g., add items, change customizations).
  ///
  /// [order] - The updated order object.
  ///
  /// Returns [Right] with the updated [Order] on success.
  /// Returns [Left] with [ValidationFailure] if changes are not allowed.
  ///
  /// **Business Rules:**
  /// - Can only update orders in 'pending' status
  /// - Some shops may not allow order modifications
  Future<Either<Failure, Order>> updateOrder(Order order);

  /// Retrieves active orders for a user (not completed or cancelled).
  ///
  /// [userId] - The unique identifier of the user.
  ///
  /// Returns [Right] with list of active [Order] objects.
  /// Returns [Left] with a [Failure] on error.
  Future<Either<Failure, List<Order>>> getActiveOrders(String userId);

  /// Submits a reorder request based on a previous order.
  ///
  /// [previousOrderId] - The ID of the order to replicate.
  ///
  /// Returns [Right] with the new [Order] on success.
  /// Returns [Left] with [NotFoundFailure] if original order doesn't exist.
  /// Returns [Left] with [ValidationFailure] if items are no longer available.
  Future<Either<Failure, Order>> reorder(String previousOrderId);
}
