/// Order Remote Data Source
///
/// This module provides the remote data source interface and implementation
/// for order operations via the API.
///
/// **Order API Operations:**
///
/// - **Create Order**: POST /orders
/// - **Get Order**: GET /orders/:id
/// - **User Orders**: GET /users/:userId/orders
/// - **Cancel Order**: DELETE /orders/:id
/// - **Track Order**: WebSocket or SSE for real-time updates
///
/// **Authentication:**
/// All order endpoints require authentication. The ApiClient handles
/// adding the Bearer token to requests.
library;

import '../../models/order_model.dart';
import '../../../core/network/api_client.dart';
import '../../../domain/entities/order.dart';

// =============================================================================
// ABSTRACT INTERFACE
// =============================================================================

/// Abstract interface for remote order data operations.
abstract class OrderRemoteDataSource {
  /// Places a new order.
  ///
  /// [order] - The order to place (JSON representation).
  ///
  /// Returns the created order with server-assigned ID and status.
  /// Throws [ServerException] on API errors.
  Future<Order> placeOrder(Map<String, dynamic> orderJson);

  /// Retrieves an order by its ID.
  ///
  /// [orderId] - The unique identifier of the order.
  ///
  /// Returns the order if found.
  /// Throws [ServerException] with 404 if not found.
  Future<Order> getOrderById(String orderId);

  /// Retrieves all orders for a user.
  ///
  /// [userId] - The unique identifier of the user.
  /// [status] - Optional filter by order status.
  /// [limit] - Maximum number of orders to return.
  /// [offset] - Pagination offset.
  ///
  /// Returns list of orders sorted by creation date (newest first).
  Future<List<Order>> getUserOrders(
    String userId, {
    OrderStatus? status,
    int limit = 20,
    int offset = 0,
  });

  /// Cancels an order.
  ///
  /// [orderId] - The unique identifier of the order to cancel.
  ///
  /// Throws [ServerException] if order cannot be cancelled.
  Future<void> cancelOrder(String orderId);

  /// Updates an existing order.
  ///
  /// [orderId] - The unique identifier of the order.
  /// [updates] - The fields to update.
  ///
  /// Returns the updated order.
  Future<Order> updateOrder(String orderId, Map<String, dynamic> updates);

  /// Gets active (non-completed, non-cancelled) orders for a user.
  ///
  /// [userId] - The unique identifier of the user.
  Future<List<Order>> getActiveOrders(String userId);
}

// =============================================================================
// IMPLEMENTATION
// =============================================================================

/// Implementation of [OrderRemoteDataSource] using Dio HTTP client.
///
/// **Endpoints:**
/// - POST /orders - Create new order
/// - GET /orders/:id - Get order by ID
/// - GET /users/:userId/orders - Get user's orders
/// - PUT /orders/:id - Update order
/// - DELETE /orders/:id - Cancel order
/// - GET /users/:userId/orders/active - Get active orders
class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  final ApiClient _apiClient;

  /// Creates a new [OrderRemoteDataSourceImpl].
  OrderRemoteDataSourceImpl({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instance;

  @override
  Future<Order> placeOrder(Map<String, dynamic> orderJson) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/orders',
        data: orderJson,
      );

      final data = response.data;
      if (data == null) {
        throw const ServerException(message: 'Empty response from server');
      }

      // Handle wrapped response
      final orderData = data.containsKey('order')
          ? data['order'] as Map<String, dynamic>
          : data;

      return OrderModelFactory.fromJson(orderData);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw ServerException(message: 'Failed to place order: $e');
    }
  }

  @override
  Future<Order> getOrderById(String orderId) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/orders/$orderId',
      );

      final data = response.data;
      if (data == null) {
        throw const ServerException(
          message: 'Order not found',
          statusCode: 404,
        );
      }

      // Handle wrapped response
      final orderData = data.containsKey('order')
          ? data['order'] as Map<String, dynamic>
          : data;

      return OrderModelFactory.fromJson(orderData);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw ServerException(message: 'Failed to get order: $e');
    }
  }

  @override
  Future<List<Order>> getUserOrders(
    String userId, {
    OrderStatus? status,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'limit': limit,
        'offset': offset,
      };

      if (status != null) {
        queryParams['status'] = status.name;
      }

      final response = await _apiClient.get<Map<String, dynamic>>(
        '/users/$userId/orders',
        queryParameters: queryParams,
      );

      final data = response.data;
      if (data == null) {
        return [];
      }

      final ordersList = data['orders'] as List<dynamic>? ??
          data['data'] as List<dynamic>? ??
          [];

      return OrderModelFactory.fromJsonList(ordersList);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw ServerException(message: 'Failed to get orders: $e');
    }
  }

  @override
  Future<void> cancelOrder(String orderId) async {
    try {
      await _apiClient.delete<Map<String, dynamic>>('/orders/$orderId');
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw ServerException(message: 'Failed to cancel order: $e');
    }
  }

  @override
  Future<Order> updateOrder(
    String orderId,
    Map<String, dynamic> updates,
  ) async {
    try {
      final response = await _apiClient.put<Map<String, dynamic>>(
        '/orders/$orderId',
        data: updates,
      );

      final data = response.data;
      if (data == null) {
        throw const ServerException(message: 'Empty response from server');
      }

      final orderData = data.containsKey('order')
          ? data['order'] as Map<String, dynamic>
          : data;

      return OrderModelFactory.fromJson(orderData);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw ServerException(message: 'Failed to update order: $e');
    }
  }

  @override
  Future<List<Order>> getActiveOrders(String userId) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/users/$userId/orders/active',
      );

      final data = response.data;
      if (data == null) {
        return [];
      }

      final ordersList = data['orders'] as List<dynamic>? ?? [];
      return OrderModelFactory.fromJsonList(ordersList);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw ServerException(message: 'Failed to get active orders: $e');
    }
  }
}

// =============================================================================
// ORDER TRACKING (Real-time updates)
// =============================================================================

/// Provides real-time order tracking via polling.
///
/// **Note**: In a production app, you would use WebSocket or SSE for
/// real-time updates. This implementation uses polling as a simpler
/// alternative that works with any REST API.
class OrderTracker {
  final ApiClient _apiClient;
  final Duration pollInterval;

  OrderTracker({
    ApiClient? apiClient,
    this.pollInterval = const Duration(seconds: 5),
  }) : _apiClient = apiClient ?? ApiClient.instance;

  /// Creates a stream of order updates.
  ///
  /// Polls the API at [pollInterval] and emits updates when order changes.
  /// Stream completes when order reaches terminal state (completed/cancelled).
  Stream<Order> trackOrder(String orderId) async* {
    Order? lastOrder;

    while (true) {
      try {
        final response = await _apiClient.get<Map<String, dynamic>>(
          '/orders/$orderId',
        );

        if (response.data != null) {
          final orderData = response.data!.containsKey('order')
              ? response.data!['order'] as Map<String, dynamic>
              : response.data!;

          final order = OrderModelFactory.fromJson(orderData);

          // Only emit if order has changed
          if (lastOrder == null || lastOrder.status != order.status) {
            yield order;
            lastOrder = order;
          }

          // Stop tracking if order is in terminal state
          if (order.status == OrderStatus.completed ||
              order.status == OrderStatus.cancelled) {
            return;
          }
        }
      } catch (e) {
        // Continue polling on error (could add retry logic)
        print('[OrderTracker] Error tracking order: $e');
      }

      await Future.delayed(pollInterval);
    }
  }
}
