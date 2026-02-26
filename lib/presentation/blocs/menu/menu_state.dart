/// Menu BLoC States
///
/// States represent the UI state at any given moment.
/// Each state is an immutable value object extending Equatable.
///
/// **State Design:**
/// - States should contain all data needed to render the UI
/// - Use copyWith for immutable updates
/// - Avoid nullable fields where possible (use specific states instead)
library;

import 'package:equatable/equatable.dart';

import '../../../domain/entities/menu_item.dart';

/// Base class for all menu-related states.
sealed class MenuState extends Equatable {
  const MenuState();
}

/// Initial state before any menu is loaded.
///
/// Shown when:
/// - BLoC is first created
/// - After reset/logout
final class MenuInitial extends MenuState {
  const MenuInitial();

  @override
  List<Object?> get props => [];
}

/// Loading state while fetching menu from repository.
///
/// Shown when:
/// - First load of menu
/// - Refreshing menu
final class MenuLoading extends MenuState {
  const MenuLoading();

  @override
  List<Object?> get props => [];
}

/// Success state with loaded menu items.
///
/// This state contains:
/// - [allItems]: The complete unfiltered list from API
/// - [displayedItems]: The filtered/sorted list for display
/// - [selectedCategory]: Current category filter (null = show all)
/// - [sortAscending]: Current sort direction (null = no sorting)
/// - [searchQuery]: Current search query (empty = no search)
final class MenuLoaded extends MenuState {
  /// All menu items from API (unfiltered).
  final List<MenuItem> allItems;

  /// Items currently displayed (after filtering/sorting).
  final List<MenuItem> displayedItems;

  /// Currently selected category filter.
  final String? selectedCategory;

  /// Current sort direction (null = no sorting applied).
  final bool? sortAscending;

  /// Current search query.
  final String searchQuery;

  /// The shop ID this menu belongs to.
  final String shopId;

  const MenuLoaded({
    required this.allItems,
    required this.displayedItems,
    required this.shopId,
    this.selectedCategory,
    this.sortAscending,
    this.searchQuery = '',
  });

  /// Creates a copy with updated fields.
  ///
  /// This is essential for BLoC state updates:
  /// ```dart
  /// emit(state.copyWith(
  ///   displayedItems: filteredItems,
  ///   selectedCategory: 'coffee',
  /// ));
  /// ```
  MenuLoaded copyWith({
    List<MenuItem>? allItems,
    List<MenuItem>? displayedItems,
    String? shopId,
    String? selectedCategory,
    bool? sortAscending,
    String? searchQuery,
    // Use special markers for nullable fields
    bool clearSelectedCategory = false,
    bool clearSortAscending = false,
  }) {
    return MenuLoaded(
      allItems: allItems ?? this.allItems,
      displayedItems: displayedItems ?? this.displayedItems,
      shopId: shopId ?? this.shopId,
      selectedCategory: clearSelectedCategory ? null : (selectedCategory ?? this.selectedCategory),
      sortAscending: clearSortAscending ? null : (sortAscending ?? this.sortAscending),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  /// Gets available categories from all items.
  Set<String> get availableCategories {
    return allItems.map((item) => item.category.name).toSet();
  }

  /// Checks if any filter is active.
  bool get hasActiveFilters {
    return selectedCategory != null || searchQuery.isNotEmpty;
  }

  @override
  List<Object?> get props => [
        allItems,
        displayedItems,
        selectedCategory,
        sortAscending,
        searchQuery,
        shopId,
      ];
}

/// Error state when menu loading fails.
///
/// Shown when:
/// - Network error
/// - Server error
/// - Shop not found
final class MenuError extends MenuState {
  /// Human-readable error message.
  final String message;

  /// Optional error code for programmatic handling.
  final String? code;

  const MenuError({
    required this.message,
    this.code,
  });

  @override
  List<Object?> get props => [message, code];
}
