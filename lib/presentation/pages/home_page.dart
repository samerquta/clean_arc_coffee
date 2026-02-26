/// Home Page
///
/// Main screen displaying list of coffee shops.
///
/// **BLoC Architecture Notes:**
///
/// 1. **BlocProvider at Page Level**: The BlocProvider is created at the page
///    level to scope the BLoC's lifecycle to this screen. When the user navigates
///    away, the BLoC is automatically disposed, preventing memory leaks.
///
/// 2. **BlocBuilder Rebuilds**: BlocBuilder only rebuilds when the state changes.
///    Equatable ensures deep equality comparison, so unchanged states don't
///    trigger rebuilds.
///
/// 3. **Const Widgets**: Using `const` for static widgets prevents unnecessary
///    object creation during rebuilds, improving performance.
///
/// 4. **Automatic Disposal**: BlocProvider handles BLoC disposal automatically.
///    No need for manual cleanup in dispose().
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/injection_container.dart';
import '../../domain/entities/coffee_shop.dart';
import '../blocs/coffee_shop/coffee_shop.dart';
import '../cubits/cart/cart.dart';
import '../widgets/coffee_shop_card.dart';

/// Home page displaying list of coffee shops.
///
/// **Features:**
/// - Pull-to-refresh
/// - Search functionality
/// - Rating filter
/// - Cart floating action button
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // BlocProvider scopes the BLoC to this widget tree
    // The event is added immediately via cascade operator
    return BlocProvider(
      create: (_) => getIt<CoffeeShopBloc>()..add(const LoadCoffeeShops()),
      child: const _HomePageContent(),
    );
  }
}

/// Separated content widget for better organization.
class _HomePageContent extends StatelessWidget {
  const _HomePageContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: _buildBody(),
      floatingActionButton: _buildCartFab(context),
    );
  }

  /// Builds the app bar with search and filter actions.
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      title: const Text('Coffee Pick'),
      actions: [
        // Search button
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () => _showSearchDialog(context),
          tooltip: 'Search shops',
        ),

        // Filter button
        IconButton(
          icon: const Icon(Icons.filter_list),
          onPressed: () => _showFilterBottomSheet(context),
          tooltip: 'Filter by rating',
        ),
      ],
    );
  }

  /// Builds the main body with BlocBuilder.
  Widget _buildBody() {
    // BlocBuilder rebuilds only when state changes
    return BlocBuilder<CoffeeShopBloc, CoffeeShopState>(
      builder: (context, state) {
        // Handle different states
        return switch (state) {
          CoffeeShopInitial() => const SizedBox.shrink(),
          CoffeeShopLoading() => _buildLoadingState(),
          CoffeeShopLoaded() => _buildLoadedState(context, state),
          CoffeeShopError() => _buildErrorState(context, state),
        };
      },
    );
  }

  /// Loading state with centered spinner.
  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator.adaptive(),
          SizedBox(height: 16),
          Text('Loading coffee shops...'),
        ],
      ),
    );
  }

  /// Loaded state with shop list.
  Widget _buildLoadedState(BuildContext context, CoffeeShopLoaded state) {
    if (state.displayedShops.isEmpty) {
      return _buildEmptyState(context, state.hasActiveFilters);
    }

    // RefreshIndicator for pull-to-refresh
    return RefreshIndicator(
      onRefresh: () async {
        context.read<CoffeeShopBloc>().add(const RefreshCoffeeShops());
        // Wait a bit for UX
        await Future.delayed(const Duration(milliseconds: 500));
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: state.displayedShops.length,
        itemBuilder: (context, index) {
          final shop = state.displayedShops[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: CoffeeShopCard(
              shop: shop,
              onTap: () => _navigateToShopDetails(context, shop),
            ),
          );
        },
      ),
    );
  }

  /// Empty state when no shops found.
  Widget _buildEmptyState(BuildContext context, bool hasFilters) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.coffee_outlined,
            size: 64,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          Text(
            hasFilters ? 'No shops match your filters' : 'No coffee shops found',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (hasFilters) ...[
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: () {
                context.read<CoffeeShopBloc>().add(const ClearFilters());
              },
              child: const Text('Clear filters'),
            ),
          ],
        ],
      ),
    );
  }

  /// Error state with retry button.
  Widget _buildErrorState(BuildContext context, CoffeeShopError state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Failed to load shops',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              state.message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                context.read<CoffeeShopBloc>().add(const LoadCoffeeShops());
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  /// Floating action button showing cart.
  Widget _buildCartFab(BuildContext context) {
    // BlocBuilder for cart state
    return BlocBuilder<CartCubit, CartState>(
      // Use getIt since CartCubit is a singleton
      bloc: getIt<CartCubit>(),
      builder: (context, state) {
        // Hide FAB if cart is empty
        if (state.isEmpty) {
          return const SizedBox.shrink();
        }

        return FloatingActionButton.extended(
          onPressed: () => _navigateToCart(context),
          icon: const Icon(Icons.shopping_cart),
          label: Text('${state.itemCount} items'),
        );
      },
    );
  }

  /// Shows search dialog.
  void _showSearchDialog(BuildContext context) {
    final bloc = context.read<CoffeeShopBloc>();
    final currentQuery = bloc.state is CoffeeShopLoaded
        ? (bloc.state as CoffeeShopLoaded).searchQuery
        : '';

    final controller = TextEditingController(text: currentQuery);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Search Shops'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter shop name...',
            prefixIcon: Icon(Icons.search),
          ),
          onSubmitted: (query) {
            bloc.add(SearchCoffeeShops(query: query));
            Navigator.pop(dialogContext);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              bloc.add(SearchCoffeeShops(query: controller.text));
              Navigator.pop(dialogContext);
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  /// Shows filter bottom sheet.
  void _showFilterBottomSheet(BuildContext context) {
    final bloc = context.read<CoffeeShopBloc>();
    final currentRating = bloc.state is CoffeeShopLoaded
        ? (bloc.state as CoffeeShopLoaded).minRating
        : null;

    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => _RatingFilterSheet(
        currentRating: currentRating,
        onRatingSelected: (rating) {
          bloc.add(FilterShopsByRating(minRating: rating));
          Navigator.pop(sheetContext);
        },
      ),
    );
  }

  /// Navigates to shop details page.
  void _navigateToShopDetails(BuildContext context, CoffeeShop shop) {
    // TODO: Implement navigation to shop details
    // Navigator.pushNamed(context, '/shop/${shop.id}');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening ${shop.name}...')),
    );
  }

  /// Navigates to cart page.
  void _navigateToCart(BuildContext context) {
    // TODO: Implement navigation to cart
    // Navigator.pushNamed(context, '/cart');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening cart...')),
    );
  }
}

/// Rating filter bottom sheet.
class _RatingFilterSheet extends StatelessWidget {
  final double? currentRating;
  final ValueChanged<double?> onRatingSelected;

  const _RatingFilterSheet({
    required this.currentRating,
    required this.onRatingSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Filter by Rating',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Divider(height: 1),
          _buildRatingOption(context, null, 'All ratings'),
          _buildRatingOption(context, 4.5, '4.5+ stars'),
          _buildRatingOption(context, 4.0, '4.0+ stars'),
          _buildRatingOption(context, 3.5, '3.5+ stars'),
          _buildRatingOption(context, 3.0, '3.0+ stars'),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildRatingOption(BuildContext context, double? rating, String label) {
    final isSelected = currentRating == rating;

    return ListTile(
      leading: rating != null
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 20),
                Text(rating.toString()),
              ],
            )
          : const Icon(Icons.filter_list_off),
      title: Text(label),
      trailing: isSelected ? const Icon(Icons.check, color: Colors.green) : null,
      selected: isSelected,
      onTap: () => onRatingSelected(rating),
    );
  }
}
