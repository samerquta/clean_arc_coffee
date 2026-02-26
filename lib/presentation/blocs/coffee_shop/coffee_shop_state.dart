/// CoffeeShop BLoC States
///
/// States for the coffee shop listing on home page.
library;

import 'package:equatable/equatable.dart';

import '../../../domain/entities/coffee_shop.dart';

/// Base class for all coffee shop listing states.
sealed class CoffeeShopState extends Equatable {
  const CoffeeShopState();
}

/// Initial state before any shops are loaded.
final class CoffeeShopInitial extends CoffeeShopState {
  const CoffeeShopInitial();

  @override
  List<Object?> get props => [];
}

/// Loading state while fetching shops.
final class CoffeeShopLoading extends CoffeeShopState {
  const CoffeeShopLoading();

  @override
  List<Object?> get props => [];
}

/// Success state with loaded coffee shops.
final class CoffeeShopLoaded extends CoffeeShopState {
  /// All shops (unfiltered).
  final List<CoffeeShop> allShops;

  /// Shops currently displayed (after filtering).
  final List<CoffeeShop> displayedShops;

  /// Current search query.
  final String searchQuery;

  /// Current minimum rating filter.
  final double? minRating;

  /// Whether this was from a refresh.
  final bool isRefreshed;

  const CoffeeShopLoaded({
    required this.allShops,
    required this.displayedShops,
    this.searchQuery = '',
    this.minRating,
    this.isRefreshed = false,
  });

  /// Whether any filter is active.
  bool get hasActiveFilters => searchQuery.isNotEmpty || minRating != null;

  /// Creates a copy with updated properties.
  CoffeeShopLoaded copyWith({
    List<CoffeeShop>? allShops,
    List<CoffeeShop>? displayedShops,
    String? searchQuery,
    double? minRating,
    bool? isRefreshed,
    bool clearMinRating = false,
  }) {
    return CoffeeShopLoaded(
      allShops: allShops ?? this.allShops,
      displayedShops: displayedShops ?? this.displayedShops,
      searchQuery: searchQuery ?? this.searchQuery,
      minRating: clearMinRating ? null : (minRating ?? this.minRating),
      isRefreshed: isRefreshed ?? this.isRefreshed,
    );
  }

  @override
  List<Object?> get props => [
        allShops,
        displayedShops,
        searchQuery,
        minRating,
        isRefreshed,
      ];
}

/// Error state when loading fails.
final class CoffeeShopError extends CoffeeShopState {
  final String message;
  final String? code;

  const CoffeeShopError({
    required this.message,
    this.code,
  });

  @override
  List<Object?> get props => [message, code];
}
