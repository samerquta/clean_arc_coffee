/// CoffeeShop BLoC Events
///
/// Events for loading and filtering coffee shops on the home page.
library;

import 'package:equatable/equatable.dart';

/// Base class for all coffee shop listing events.
sealed class CoffeeShopEvent extends Equatable {
  const CoffeeShopEvent();
}

/// Event to load all coffee shops.
///
/// Triggered when:
/// - App starts
/// - User opens home page
final class LoadCoffeeShops extends CoffeeShopEvent {
  const LoadCoffeeShops();

  @override
  List<Object?> get props => [];
}

/// Event to refresh coffee shops (pull-to-refresh).
final class RefreshCoffeeShops extends CoffeeShopEvent {
  const RefreshCoffeeShops();

  @override
  List<Object?> get props => [];
}

/// Event to search coffee shops by name.
final class SearchCoffeeShops extends CoffeeShopEvent {
  final String query;

  const SearchCoffeeShops({required this.query});

  @override
  List<Object?> get props => [query];
}

/// Event to filter shops by minimum rating.
final class FilterShopsByRating extends CoffeeShopEvent {
  /// Minimum rating to filter by (1-5). Null clears the filter.
  final double? minRating;

  const FilterShopsByRating({this.minRating});

  @override
  List<Object?> get props => [minRating];
}

/// Event to load nearby shops based on location.
final class LoadNearbyShops extends CoffeeShopEvent {
  final double latitude;
  final double longitude;
  final double radiusKm;

  const LoadNearbyShops({
    required this.latitude,
    required this.longitude,
    this.radiusKm = 5.0,
  });

  @override
  List<Object?> get props => [latitude, longitude, radiusKm];
}

/// Event to clear all filters.
final class ClearFilters extends CoffeeShopEvent {
  const ClearFilters();

  @override
  List<Object?> get props => [];
}
