/// Menu BLoC Events
///
/// Events represent user actions or system triggers that the BLoC responds to.
/// Each event is an immutable value object extending Equatable.
///
/// **Event Naming Convention:**
/// - Use action verbs: Load, Filter, Sort, Select, etc.
/// - Be specific: LoadMenu (not Load), FilterMenuByCategory (not Filter)
library;

import 'package:equatable/equatable.dart';

/// Base class for all menu-related events.
///
/// Sealed class ensures all events are defined in this file,
/// enabling exhaustive pattern matching.
sealed class MenuEvent extends Equatable {
  const MenuEvent();
}

/// Event to load menu items for a specific shop.
///
/// Triggered when:
/// - User navigates to shop detail screen
/// - User pulls to refresh menu
final class LoadMenu extends MenuEvent {
  /// The shop ID to load menu for.
  final String shopId;

  const LoadMenu({required this.shopId});

  @override
  List<Object?> get props => [shopId];
}

/// Event to filter menu items by category.
///
/// Triggered when:
/// - User taps a category filter chip
/// - User selects category from dropdown
///
/// Pass `null` to clear the filter and show all items.
final class FilterMenuByCategory extends MenuEvent {
  /// The category to filter by (e.g., 'coffee', 'pastry', 'sandwich').
  /// Pass `null` to show all items.
  final String? category;

  const FilterMenuByCategory({this.category});

  @override
  List<Object?> get props => [category];
}

/// Event to sort menu items by price.
///
/// Triggered when:
/// - User taps sort button
/// - User changes sort order in dropdown
final class SortMenuByPrice extends MenuEvent {
  /// If true, sort from lowest to highest price.
  /// If false, sort from highest to lowest price.
  final bool ascending;

  const SortMenuByPrice({this.ascending = true});

  @override
  List<Object?> get props => [ascending];
}

/// Event to search menu items by name.
final class SearchMenu extends MenuEvent {
  /// The search query.
  final String query;

  const SearchMenu({required this.query});

  @override
  List<Object?> get props => [query];
}

/// Event to clear all filters and sorting.
final class ClearMenuFilters extends MenuEvent {
  const ClearMenuFilters();

  @override
  List<Object?> get props => [];
}
