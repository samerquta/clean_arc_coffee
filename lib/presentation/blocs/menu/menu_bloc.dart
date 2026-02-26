/// Menu BLoC
///
/// This BLoC manages the state of menu items for a specific coffee shop.
///
/// **When to Use BLoC vs Simpler State Management:**
///
/// Use **BLoC** when:
/// - You have complex event-driven logic
/// - Multiple events can affect the same state
/// - You need event transformation (debounce, throttle)
/// - State changes involve multiple async operations
/// - You want clear event/state separation for testing
///
/// Use **Cubit** (simpler) when:
/// - You have straightforward method → state changes
/// - No complex event transformation needed
/// - Fewer states and transitions
///
/// Use **setState/ValueNotifier** when:
/// - Very simple local UI state
/// - No business logic involved
/// - State is localized to one widget
///
/// **This BLoC demonstrates:**
/// - Filtering: Show items by category
/// - Sorting: Order by price
/// - Searching: Filter by name
/// - State preservation: Keep original list for reset
library;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/menu_item.dart';
import '../../../domain/usecases/coffee_shop_usecases.dart';
import 'menu_event.dart';
import 'menu_state.dart';

/// BLoC for managing coffee shop menu.
///
/// **Usage:**
/// ```dart
/// context.read<MenuBloc>().add(LoadMenu(shopId: 'shop_123'));
///
/// BlocBuilder<MenuBloc, MenuState>(
///   builder: (context, state) {
///     if (state is MenuLoaded) {
///       return MenuList(items: state.displayedItems);
///     }
///     return LoadingIndicator();
///   },
/// );
/// ```
class MenuBloc extends Bloc<MenuEvent, MenuState> {
  final GetShopMenuUseCase getShopMenuUseCase;

  MenuBloc({
    required this.getShopMenuUseCase,
  }) : super(const MenuInitial()) {
    // Register event handlers
    on<LoadMenu>(_onLoadMenu);
    on<FilterMenuByCategory>(_onFilterMenuByCategory);
    on<SortMenuByPrice>(_onSortMenuByPrice);
    on<SearchMenu>(_onSearchMenu);
    on<ClearMenuFilters>(_onClearMenuFilters);
  }

  /// Handles [LoadMenu] event.
  ///
  /// Fetches menu from repository and emits appropriate states.
  Future<void> _onLoadMenu(
    LoadMenu event,
    Emitter<MenuState> emit,
  ) async {
    emit(const MenuLoading());

    final result = await getShopMenuUseCase(event.shopId);

    result.fold(
      (failure) => emit(MenuError(
        message: failure.message,
        code: failure.code,
      )),
      (items) => emit(MenuLoaded(
        allItems: items,
        displayedItems: items,
        shopId: event.shopId,
      )),
    );
  }

  /// Handles [FilterMenuByCategory] event.
  ///
  /// Filters the displayed items by category while preserving the original list.
  void _onFilterMenuByCategory(
    FilterMenuByCategory event,
    Emitter<MenuState> emit,
  ) {
    final currentState = state;
    if (currentState is! MenuLoaded) return;

    List<MenuItem> filtered;

    if (event.category == null) {
      // Clear filter - show all items
      filtered = currentState.allItems;
    } else {
      // Apply category filter
      filtered = currentState.allItems
          .where((item) => item.category.name.toLowerCase() == event.category!.toLowerCase())
          .toList();
    }

    // Apply existing sorting if any
    if (currentState.sortAscending != null) {
      filtered = _sortByPrice(filtered, currentState.sortAscending!);
    }

    // Apply existing search if any
    if (currentState.searchQuery.isNotEmpty) {
      filtered = _filterBySearch(filtered, currentState.searchQuery);
    }

    emit(currentState.copyWith(
      displayedItems: filtered,
      selectedCategory: event.category,
      clearSelectedCategory: event.category == null,
    ));
  }

  /// Handles [SortMenuByPrice] event.
  ///
  /// Sorts the displayed items by price.
  void _onSortMenuByPrice(
    SortMenuByPrice event,
    Emitter<MenuState> emit,
  ) {
    final currentState = state;
    if (currentState is! MenuLoaded) return;

    final sorted = _sortByPrice(
      List.from(currentState.displayedItems),
      event.ascending,
    );

    emit(currentState.copyWith(
      displayedItems: sorted,
      sortAscending: event.ascending,
    ));
  }

  /// Handles [SearchMenu] event.
  ///
  /// Filters items by name matching the search query.
  void _onSearchMenu(
    SearchMenu event,
    Emitter<MenuState> emit,
  ) {
    final currentState = state;
    if (currentState is! MenuLoaded) return;

    // Start with all items or category-filtered items
    List<MenuItem> filtered = currentState.selectedCategory == null
        ? currentState.allItems
        : currentState.allItems
            .where((item) =>
                item.category.name.toLowerCase() ==
                currentState.selectedCategory!.toLowerCase())
            .toList();

    // Apply search filter
    if (event.query.isNotEmpty) {
      filtered = _filterBySearch(filtered, event.query);
    }

    // Apply existing sorting if any
    if (currentState.sortAscending != null) {
      filtered = _sortByPrice(filtered, currentState.sortAscending!);
    }

    emit(currentState.copyWith(
      displayedItems: filtered,
      searchQuery: event.query,
    ));
  }

  /// Handles [ClearMenuFilters] event.
  ///
  /// Resets all filters and shows all items.
  void _onClearMenuFilters(
    ClearMenuFilters event,
    Emitter<MenuState> emit,
  ) {
    final currentState = state;
    if (currentState is! MenuLoaded) return;

    emit(MenuLoaded(
      allItems: currentState.allItems,
      displayedItems: currentState.allItems,
      shopId: currentState.shopId,
      // All filters cleared
    ));
  }

  // ===========================================================================
  // HELPER METHODS
  // ===========================================================================

  /// Sorts items by base price.
  List<MenuItem> _sortByPrice(List<MenuItem> items, bool ascending) {
    final sorted = List<MenuItem>.from(items);
    sorted.sort((a, b) => ascending
        ? a.basePrice.compareTo(b.basePrice)
        : b.basePrice.compareTo(a.basePrice));
    return sorted;
  }

  /// Filters items by search query (matches name or description).
  List<MenuItem> _filterBySearch(List<MenuItem> items, String query) {
    final queryLower = query.toLowerCase();
    return items.where((item) {
      return item.name.toLowerCase().contains(queryLower) ||
          item.description.toLowerCase().contains(queryLower);
    }).toList();
  }
}
