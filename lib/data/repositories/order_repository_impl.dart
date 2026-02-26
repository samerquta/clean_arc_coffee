/// Order Repository Implementation
///
/// This module implements the OrderRepository interface, coordinating
/// between remote and local data sources for order management.
///
/// **Order-Specific Considerations:**
///
/// 1. **Write Operations**: Orders are primarily created on the server.
///    Local storage is used for caching read data, not as primary storage.
///
/// 2. **Real-Time Tracking**: Order status changes require real-time updates.
///    This is implemented via polling (could be WebSocket in production).
///
/// 3. **Consistency**: Order data should be eventually consistent.
///    We always try to fetch the latest from server for active orders.
///
/// 4. **Offline Handling**: Users can view their order history offline,
///    but cannot place new orders without network connectivity.
library;

import 'package:dartz/dartz.dart' hide Order;

import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/remote/order_remote_datasource.dart';
import '../models/order_model.dart';

/// Implementation of [OrderRepository] using remote data source.
///
/// **Caching Strategy for Orders:**
/// - Active orders: Always fetch from network (need real-time status)
/// - Order history: Cache locally, refresh periodically
/// - New orders: Must have network connectivity
class OrderRepositoryImpl implements OrderRepository {
  final OrderRemoteDataSource remoteDataSource;
  final OrderTracker orderTracker;

  /// Cache for order history (in-memory for simplicity).
  /// In production, this would use local database.
  final Map<String, List<Order>> _orderCache = {};
  final Map<String, DateTime> _cacheTimestamps = {};
  final Duration _cacheValidity = const Duration(minutes: 5);

  /// Creates a new [OrderRepositoryImpl].
  OrderRepositoryImpl({
    required this.remoteDataSource,
    OrderTracker? orderTracker,
  }) : orderTracker = orderTracker ?? OrderTracker();

  @override
  Future<Either<Failure, Order>> placeOrder(Order order) async {
    _log('placeOrder: Placing new order...');

    try {
      // Convert entity to JSON for API
      final orderJson = OrderModelFactory.toJson(order);

      // Send to server
      final createdOrder = await remoteDataSource.placeOrder(orderJson);

      _log('placeOrder: Order created with ID ${createdOrder.id}');

      // Invalidate user's order cache
      _orderCache.remove(order.userId);

      return Right(createdOrder);
    } on ServerException catch (e) {
      _log('placeOrder: Server error - ${e.message}');

      // Map specific server errors to validation failures
      if (e.statusCode == 400) {
        return Left(ValidationFailure(message: e.message));
      } else if (e.statusCode == 401 || e.statusCode == 403) {
        return Left(AuthFailure(message: e.message));
      }
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      _log('placeOrder: Network error - ${e.message}');
      // Cannot place orders offline
      return Left(NetworkFailure(
        message: 'Cannot place order: ${e.message}',
      ));
    } catch (e) {
      _log('placeOrder: Unexpected error - $e');
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Order>>> getUserOrders(String userId) async {
    _log('getUserOrders: Fetching orders for user $userId...');

    try {
      // Check if we have valid cached data
      if (_isCacheValid(userId)) {
        _log('getUserOrders: Returning cached orders');
        return Right(_orderCache[userId]!);
      }

      // Fetch from remote
      final orders = await remoteDataSource.getUserOrders(userId);

      // Cache the results
      _orderCache[userId] = orders;
      _cacheTimestamps[userId] = DateTime.now();

      _log('getUserOrders: Fetched and cached ${orders.length} orders');
      return Right(orders);
    } on ServerException catch (e) {
      _log('getUserOrders: Server error - trying cache...');
      return _getCachedOrdersOrFail(userId, e);
    } on NetworkException catch (e) {
      _log('getUserOrders: Network error - trying cache...');
      return _getCachedOrdersOrFail(userId, e);
    } catch (e) {
      _log('getUserOrders: Unexpected error - $e');
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  /// Returns cached orders or maps exception to failure.
  Either<Failure, List<Order>> _getCachedOrdersOrFail(
    String userId,
    Exception originalError,
  ) {
    final cached = _orderCache[userId];
    if (cached != null && cached.isNotEmpty) {
      _log('getUserOrders: Returning ${cached.length} cached orders');
      return Right(cached);
    }
    return Left(_mapExceptionToFailure(originalError));
  }

  /// Checks if cache is still valid for a user.
  bool _isCacheValid(String userId) {
    final timestamp = _cacheTimestamps[userId];
    if (timestamp == null) return false;

    final age = DateTime.now().difference(timestamp);
    return age < _cacheValidity && _orderCache.containsKey(userId);
  }

  @override
  Future<Either<Failure, Order>> getOrderById(String orderId) async {
    _log('getOrderById: Fetching order $orderId...');

    try {
      final order = await remoteDataSource.getOrderById(orderId);
      _log('getOrderById: Success');
      return Right(order);
    } on ServerException catch (e) {
      if (e.statusCode == 404) {
        return Left(NotFoundFailure.forResource('Order', orderId));
      }
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      // Try to find in cache
      for (final orders in _orderCache.values) {
        final cached = orders.where((o) => o.id == orderId).firstOrNull;
        if (cached != null) {
          _log('getOrderById: Returning cached order');
          return Right(cached);
        }
      }
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Stream<Order> trackOrder(String orderId) {
    _log('trackOrder: Starting to track order $orderId...');

    // Use the OrderTracker to poll for updates
    return orderTracker.trackOrder(orderId);
  }

  @override
  Future<Either<Failure, void>> cancelOrder(String orderId) async {
    _log('cancelOrder: Cancelling order $orderId...');

    try {
      await remoteDataSource.cancelOrder(orderId);

      // Invalidate all caches (we don't know which user owns this order)
      _orderCache.clear();
      _cacheTimestamps.clear();

      _log('cancelOrder: Success');
      return const Right(null);
    } on ServerException catch (e) {
      if (e.statusCode == 404) {
        return Left(NotFoundFailure.forResource('Order', orderId));
      } else if (e.statusCode == 400) {
        // Order cannot be cancelled (already preparing, etc.)
        return Left(ValidationFailure(
          message: e.message,
          code: 'ORDER_CANNOT_BE_CANCELLED',
        ));
      } else if (e.statusCode == 401 || e.statusCode == 403) {
        return Left(AuthFailure(message: e.message));
      }
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Order>> updateOrder(Order order) async {
    _log('updateOrder: Updating order ${order.id}...');

    try {
      final orderJson = OrderModelFactory.toJson(order);
      final updatedOrder = await remoteDataSource.updateOrder(
        order.id,
        orderJson,
      );

      // Invalidate cache
      _orderCache.remove(order.userId);

      _log('updateOrder: Success');
      return Right(updatedOrder);
    } on ServerException catch (e) {
      if (e.statusCode == 404) {
        return Left(NotFoundFailure.forResource('Order', order.id));
      } else if (e.statusCode == 400) {
        return Left(ValidationFailure(message: e.message));
      }
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Order>>> getActiveOrders(String userId) async {
    _log('getActiveOrders: Fetching active orders for user $userId...');

    try {
      // Always fetch fresh for active orders
      final orders = await remoteDataSource.getActiveOrders(userId);
      _log('getActiveOrders: Found ${orders.length} active orders');
      return Right(orders);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      // For active orders, try to filter from cache
      final cached = _orderCache[userId];
      if (cached != null) {
        final active = cached.where((o) => o.isActive).toList();
        if (active.isNotEmpty) {
          _log('getActiveOrders: Returning ${active.length} cached active orders');
          return Right(active);
        }
      }
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Order>> reorder(String previousOrderId) async {
    _log('reorder: Creating reorder from $previousOrderId...');

    try {
      // First, get the original order
      final originalResult = await getOrderById(previousOrderId);

      return originalResult.fold(
        (failure) => Left(failure),
        (originalOrder) async {
          // Create a new order based on the original
          // The server would handle checking item availability
          final reorderJson = {
            'reorder_from': previousOrderId,
            'user_id': originalOrder.userId,
            'shop_id': originalOrder.shopId,
            'type': originalOrder.type.name,
            'items': originalOrder.items
                .map((i) => OrderItemModel.fromEntity(i).toJson())
                .toList(),
          };

          try {
            final newOrder = await remoteDataSource.placeOrder(reorderJson);
            _log('reorder: Success - new order ${newOrder.id}');
            return Right(newOrder);
          } on ServerException catch (e) {
            if (e.statusCode == 400) {
              return Left(ValidationFailure(
                message: 'Some items are no longer available',
              ));
            }
            return Left(ServerFailure(message: e.message));
          }
        },
      );
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  // ===========================================================================
  // HELPER METHODS
  // ===========================================================================

  Failure _mapExceptionToFailure(Exception exception) {
    if (exception is ServerException) {
      return ServerFailure(
        message: exception.message,
        statusCode: exception.statusCode,
      );
    } else if (exception is NetworkException) {
      return NetworkFailure(message: exception.message);
    } else {
      return UnexpectedFailure(message: exception.toString());
    }
  }

  void _log(String message) {
    print('[OrderRepository] $message');
  }
}
