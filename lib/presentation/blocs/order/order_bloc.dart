/// Order BLoC
///
/// Manages order operations including placement, tracking, and cancellation.
///
/// **Stream Handling in BLoC:**
///
/// This BLoC demonstrates proper lifecycle management for streams:
///
/// 1. **Stream Subscription**: The `_orderSubscription` field holds the active
///    subscription to the order tracking stream.
///
/// 2. **Cancellation**: Before starting a new tracking subscription, always
///    cancel the existing one to prevent memory leaks and duplicate events.
///
/// 3. **Cleanup in close()**: Override `close()` to cancel subscriptions when
///    the BLoC is disposed. This is critical for preventing memory leaks.
///
/// **Event-Driven Architecture:**
///
/// The tracking stream uses an internal event pattern:
/// - External: `TrackOrder` starts the stream
/// - Internal: `OrderStatusUpdated` is added when stream emits
/// - This keeps the event flow consistent and testable
library;

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/usecases/order_usecases.dart';
import 'order_event.dart';
import 'order_state.dart';

/// BLoC for managing order operations.
///
/// **Usage:**
/// ```dart
/// // Place order
/// context.read<OrderBloc>().add(PlaceOrder(order: order));
///
/// // Track order
/// context.read<OrderBloc>().add(TrackOrder(orderId: 'order_123'));
///
/// // Load order history
/// context.read<OrderBloc>().add(LoadUserOrders(userId: 'user_123'));
/// ```
class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final PlaceOrderUseCase placeOrderUseCase;
  final TrackOrderUseCase trackOrderUseCase;
  final GetUserOrdersUseCase getUserOrdersUseCase;
  final CancelOrderUseCase cancelOrderUseCase;
  final GetOrderByIdUseCase getOrderByIdUseCase;

  /// Subscription to the order tracking stream.
  ///
  /// Must be cancelled when:
  /// - A new tracking is started
  /// - The BLoC is closed
  /// - User navigates away from tracking screen
  StreamSubscription? _orderSubscription;

  OrderBloc({
    required this.placeOrderUseCase,
    required this.trackOrderUseCase,
    required this.getUserOrdersUseCase,
    required this.cancelOrderUseCase,
    required this.getOrderByIdUseCase,
  }) : super(const OrderInitial()) {
    on<PlaceOrder>(_onPlaceOrder);
    on<LoadUserOrders>(_onLoadUserOrders);
    on<TrackOrder>(_onTrackOrder);
    on<OrderStatusUpdated>(_onOrderStatusUpdated);
    on<CancelOrder>(_onCancelOrder);
    on<StopTracking>(_onStopTracking);
    on<RefreshOrder>(_onRefreshOrder);
  }

  /// Handles [PlaceOrder] event.
  ///
  /// Places a new order and starts tracking on success.
  Future<void> _onPlaceOrder(
    PlaceOrder event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderPlacing());

    final result = await placeOrderUseCase(event.order);

    result.fold(
      (failure) => emit(OrderError(
        message: failure.message,
        code: failure.code,
      )),
      (placedOrder) {
        emit(OrderPlaced(order: placedOrder));

        // Automatically start tracking the placed order
        add(TrackOrder(orderId: placedOrder.id));
      },
    );
  }

  /// Handles [LoadUserOrders] event.
  ///
  /// Loads all orders for a user.
  Future<void> _onLoadUserOrders(
    LoadUserOrders event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrdersLoading());

    final result = await getUserOrdersUseCase(event.userId);

    result.fold(
      (failure) => emit(OrderError(
        message: failure.message,
        code: failure.code,
      )),
      (orders) => emit(OrdersLoaded(
        orders: orders,
        userId: event.userId,
      )),
    );
  }

  /// Handles [TrackOrder] event.
  ///
  /// Starts real-time order tracking via stream.
  ///
  /// **Stream Lifecycle:**
  /// 1. Cancel any existing subscription
  /// 2. Start new subscription
  /// 3. For each stream event, add OrderStatusUpdated
  /// 4. Handle stream errors
  /// 5. Clean up on stream completion
  Future<void> _onTrackOrder(
    TrackOrder event,
    Emitter<OrderState> emit,
  ) async {
    // Cancel existing subscription to prevent duplicates
    await _cancelTrackingSubscription();

    _log('Starting to track order ${event.orderId}');

    try {
      // Get the order stream from use case
      final orderStream = trackOrderUseCase(event.orderId);

      // Subscribe to the stream
      _orderSubscription = orderStream.listen(
        (order) {
          // Add internal event for each stream update
          add(OrderStatusUpdated(order: order));
        },
        onError: (error) {
          _log('Tracking stream error: $error');
          add(StopTracking());
          // Could emit error state here if needed
        },
        onDone: () {
          _log('Tracking stream completed');
          // Stream completed (order reached terminal state)
        },
        cancelOnError: false,
      );
    } catch (e) {
      emit(OrderError(
        message: 'Failed to start order tracking: $e',
      ));
    }
  }

  /// Handles [OrderStatusUpdated] event.
  ///
  /// Emits new tracking state when order status changes.
  void _onOrderStatusUpdated(
    OrderStatusUpdated event,
    Emitter<OrderState> emit,
  ) {
    _log('Order status updated: ${event.order.status}');

    emit(OrderTracking(order: event.order));

    // Stop tracking if order reached terminal state
    if (!event.order.isActive) {
      _log('Order reached terminal state, stopping tracking');
      add(const StopTracking());
    }
  }

  /// Handles [CancelOrder] event.
  ///
  /// Cancels an order and optionally reloads user's orders.
  Future<void> _onCancelOrder(
    CancelOrder event,
    Emitter<OrderState> emit,
  ) async {
    // Store previous state for potential rollback
    final previousState = state;

    emit(OrderCancelling(orderId: event.orderId));

    final result = await cancelOrderUseCase(event.orderId);

    result.fold(
      (failure) => emit(OrderError(
        message: failure.message,
        code: failure.code,
        previousState: previousState,
      )),
      (_) {
        emit(OrderCancelled(orderId: event.orderId));

        // Reload orders if userId provided
        if (event.userId != null) {
          add(LoadUserOrders(userId: event.userId!));
        }
      },
    );
  }

  /// Handles [StopTracking] event.
  ///
  /// Cancels the tracking stream subscription.
  Future<void> _onStopTracking(
    StopTracking event,
    Emitter<OrderState> emit,
  ) async {
    await _cancelTrackingSubscription();

    // Update state to show tracking stopped
    final currentState = state;
    if (currentState is OrderTracking) {
      emit(currentState.copyWith(isTracking: false));
    }
  }

  /// Handles [RefreshOrder] event.
  ///
  /// Fetches the latest order state.
  Future<void> _onRefreshOrder(
    RefreshOrder event,
    Emitter<OrderState> emit,
  ) async {
    final result = await getOrderByIdUseCase(event.orderId);

    result.fold(
      (failure) => emit(OrderError(message: failure.message)),
      (order) => emit(OrderTracking(order: order)),
    );
  }

  /// Cancels the tracking subscription if active.
  Future<void> _cancelTrackingSubscription() async {
    if (_orderSubscription != null) {
      _log('Cancelling existing tracking subscription');
      await _orderSubscription!.cancel();
      _orderSubscription = null;
    }
  }

  /// Logs debug messages.
  void _log(String message) {
    print('[OrderBloc] $message');
  }

  /// Closes the BLoC and cleans up resources.
  ///
  /// **Critical**: Always cancel stream subscriptions in close()
  /// to prevent memory leaks.
  @override
  Future<void> close() async {
    await _cancelTrackingSubscription();
    return super.close();
  }
}
