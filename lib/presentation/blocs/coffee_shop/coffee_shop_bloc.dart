/// CoffeeShop BLoC
///
/// Manages the list of coffee shops on the home page.
///
/// **Why Separate from MenuBloc?**
/// - MenuBloc: Handles menu items for a specific shop
/// - CoffeeShopBloc: Handles the list of all shops
/// - Single Responsibility Principle: Each BLoC has one job
library;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/coffee_shop.dart';
import '../../../domain/usecases/coffee_shop_usecases.dart';
import 'coffee_shop_event.dart';
import 'coffee_shop_state.dart';

/// BLoC for managing coffee shop list on home page.
///
/// **Usage:**
/// ```dart
/// BlocProvider(
///   create: (_) => getIt<CoffeeShopBloc>()..add(const LoadCoffeeShops()),
///   child: HomePage(),
/// )
/// ```
class CoffeeShopBloc extends Bloc<CoffeeShopEvent, CoffeeShopState> {
  final GetCoffeeShopsUseCase getCoffeeShopsUseCase;
  final SearchShopsUseCase searchShopsUseCase;
  final GetNearbyShopsUseCase getNearbyShopsUseCase;

  CoffeeShopBloc({
    required this.getCoffeeShopsUseCase,
    required this.searchShopsUseCase,
    required this.getNearbyShopsUseCase,
  }) : super(const CoffeeShopInitial()) {
    on<LoadCoffeeShops>(_onLoadCoffeeShops);
    on<RefreshCoffeeShops>(_onRefreshCoffeeShops);
    on<SearchCoffeeShops>(_onSearchCoffeeShops);
    on<FilterShopsByRating>(_onFilterShopsByRating);
    on<LoadNearbyShops>(_onLoadNearbyShops);
    on<ClearFilters>(_onClearFilters);
  }

  /// Handles [LoadCoffeeShops] event.
  Future<void> _onLoadCoffeeShops(
    LoadCoffeeShops event,
    Emitter<CoffeeShopState> emit,
  ) async {
    emit(const CoffeeShopLoading());

    final result = await getCoffeeShopsUseCase();

    result.fold(
      (failure) => emit(CoffeeShopError(
        message: failure.message,
        code: failure.code,
      )),
      (shops) => emit(CoffeeShopLoaded(
        allShops: shops,
        displayedShops: shops,
      )),
    );
  }

  /// Handles [RefreshCoffeeShops] event (pull-to-refresh).
  Future<void> _onRefreshCoffeeShops(
    RefreshCoffeeShops event,
    Emitter<CoffeeShopState> emit,
  ) async {
    // Keep showing current data while refreshing
    final currentState = state;

    final result = await getCoffeeShopsUseCase();

    result.fold(
      (failure) {
        // On refresh failure, keep existing data if available
        if (currentState is CoffeeShopLoaded) {
          // Don't emit error, just keep current state
          _log('Refresh failed, keeping existing data');
        } else {
          emit(CoffeeShopError(
            message: failure.message,
            code: failure.code,
          ));
        }
      },
      (shops) {
        // Apply existing filters to new data
        if (currentState is CoffeeShopLoaded) {
          var filtered = shops;
          if (currentState.minRating != null) {
            filtered = _filterByRating(filtered, currentState.minRating!);
          }
          if (currentState.searchQuery.isNotEmpty) {
            filtered = _filterBySearch(filtered, currentState.searchQuery);
          }
          emit(CoffeeShopLoaded(
            allShops: shops,
            displayedShops: filtered,
            searchQuery: currentState.searchQuery,
            minRating: currentState.minRating,
            isRefreshed: true,
          ));
        } else {
          emit(CoffeeShopLoaded(
            allShops: shops,
            displayedShops: shops,
            isRefreshed: true,
          ));
        }
      },
    );
  }

  /// Handles [SearchCoffeeShops] event.
  Future<void> _onSearchCoffeeShops(
    SearchCoffeeShops event,
    Emitter<CoffeeShopState> emit,
  ) async {
    final currentState = state;
    if (currentState is! CoffeeShopLoaded) return;

    if (event.query.isEmpty) {
      // Clear search, apply only rating filter if any
      var filtered = currentState.allShops;
      if (currentState.minRating != null) {
        filtered = _filterByRating(filtered, currentState.minRating!);
      }
      emit(currentState.copyWith(
        displayedShops: filtered,
        searchQuery: '',
      ));
      return;
    }

    // Apply both search and rating filter
    var filtered = _filterBySearch(currentState.allShops, event.query);
    if (currentState.minRating != null) {
      filtered = _filterByRating(filtered, currentState.minRating!);
    }

    emit(currentState.copyWith(
      displayedShops: filtered,
      searchQuery: event.query,
    ));
  }

  /// Handles [FilterShopsByRating] event.
  void _onFilterShopsByRating(
    FilterShopsByRating event,
    Emitter<CoffeeShopState> emit,
  ) {
    final currentState = state;
    if (currentState is! CoffeeShopLoaded) return;

    // Start with search-filtered list or all shops
    var filtered = currentState.searchQuery.isEmpty
        ? currentState.allShops
        : _filterBySearch(currentState.allShops, currentState.searchQuery);

    // Apply rating filter if provided
    if (event.minRating != null) {
      filtered = _filterByRating(filtered, event.minRating!);
    }

    emit(currentState.copyWith(
      displayedShops: filtered,
      minRating: event.minRating,
      clearMinRating: event.minRating == null,
    ));
  }

  /// Handles [LoadNearbyShops] event.
  Future<void> _onLoadNearbyShops(
    LoadNearbyShops event,
    Emitter<CoffeeShopState> emit,
  ) async {
    emit(const CoffeeShopLoading());

    final result = await getNearbyShopsUseCase(GetNearbyShopsParams(
      latitude: event.latitude,
      longitude: event.longitude,
      radiusKm: event.radiusKm,
    ));

    result.fold(
      (failure) => emit(CoffeeShopError(
        message: failure.message,
        code: failure.code,
      )),
      (shops) => emit(CoffeeShopLoaded(
        allShops: shops,
        displayedShops: shops,
      )),
    );
  }

  /// Handles [ClearFilters] event.
  void _onClearFilters(
    ClearFilters event,
    Emitter<CoffeeShopState> emit,
  ) {
    final currentState = state;
    if (currentState is! CoffeeShopLoaded) return;

    emit(CoffeeShopLoaded(
      allShops: currentState.allShops,
      displayedShops: currentState.allShops,
    ));
  }

  // ===========================================================================
  // HELPER METHODS
  // ===========================================================================

  List<CoffeeShop> _filterBySearch(List<CoffeeShop> shops, String query) {
    final queryLower = query.toLowerCase();
    return shops
        .where((shop) => shop.name.toLowerCase().contains(queryLower))
        .toList();
  }

  List<CoffeeShop> _filterByRating(List<CoffeeShop> shops, double minRating) {
    return shops.where((shop) => shop.rating >= minRating).toList();
  }

  void _log(String message) {
    print('[CoffeeShopBloc] $message');
  }
}
