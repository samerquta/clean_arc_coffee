/// Mock Coffee Shop Data
///
/// Provides dummy coffee shop data for testing and development.
/// This allows testing the UI without a real backend API.
///
/// ## How Data Flows from Repository to UI
///
/// ```
/// ┌─────────────────────────────────────────────────────────────────────────┐
/// │                        DATA FLOW IN CLEAN ARCHITECTURE                   │
/// └─────────────────────────────────────────────────────────────────────────┘
///
/// 1. UI Layer (home_page.dart)
///    └── BlocBuilder<CoffeeShopBloc, CoffeeShopState> listens for state changes
///
/// 2. BLoC Layer (coffee_shop_bloc.dart)
///    └── Receives LoadCoffeeShops event
///    └── Calls Use Case: getCoffeeShopsUseCase()
///
/// 3. Use Case Layer (coffee_shop_usecases.dart)
///    └── Calls Repository: repository.getCoffeeShops()
///
/// 4. Repository Layer (THIS FILE via MockCoffeeShopRepositoryImpl)
///    └── Returns Either<Failure, List<CoffeeShop>>
///    └── Uses MockCoffeeShopData.shops for dummy data
///
/// 5. Data flows BACK UP:
///    Repository → Use Case → BLoC (emits new state) → UI (rebuilds)
/// ```
library;

import '../../domain/entities/coffee_shop.dart';
import '../../domain/entities/menu_item.dart';

/// Mock coffee shop data for testing.
///
/// This class provides static dummy data that simulates
/// what would come from a real API.
class MockCoffeeShopData {
  /// Private constructor to prevent instantiation.
  MockCoffeeShopData._();

  /// List of mock coffee shops.
  ///
  /// These are displayed on the home page.
  static List<CoffeeShop> get shops => const [
        CoffeeShop(
          id: 'shop_1',
          name: 'Brew Haven',
          imageUrl: 'https://picsum.photos/seed/coffee1/400/225',
          rating: 4.8,
          deliveryTime: Duration(minutes: 15),
          latitude: 24.7136,
          longitude: 46.6753,
        ),
        CoffeeShop(
          id: 'shop_2',
          name: 'The Coffee Corner',
          imageUrl: 'https://picsum.photos/seed/coffee2/400/225',
          rating: 4.5,
          deliveryTime: Duration(minutes: 20),
          latitude: 24.7236,
          longitude: 46.6853,
        ),
        CoffeeShop(
          id: 'shop_3',
          name: 'Sunrise Roasters',
          imageUrl: 'https://picsum.photos/seed/coffee3/400/225',
          rating: 4.9,
          deliveryTime: Duration(minutes: 25),
          latitude: 24.7336,
          longitude: 46.6953,
        ),
        CoffeeShop(
          id: 'shop_4',
          name: 'Arabian Beans',
          imageUrl: 'https://picsum.photos/seed/coffee4/400/225',
          rating: 4.2,
          deliveryTime: Duration(minutes: 30),
          latitude: 24.7436,
          longitude: 46.7053,
        ),
        CoffeeShop(
          id: 'shop_5',
          name: 'Cloud Nine Coffee',
          imageUrl: 'https://picsum.photos/seed/coffee5/400/225',
          rating: 4.7,
          deliveryTime: Duration(minutes: 18),
          latitude: 24.7536,
          longitude: 46.7153,
        ),
        CoffeeShop(
          id: 'shop_6',
          name: 'Velvet Espresso',
          imageUrl: 'https://picsum.photos/seed/coffee6/400/225',
          rating: 4.6,
          deliveryTime: Duration(minutes: 22),
          latitude: 24.7636,
          longitude: 46.7253,
        ),
      ];

  /// Gets mock menu items for a specific shop.
  ///
  /// Returns a mix of Coffee, Pastry, and Sandwich items.
  static List<MenuItem> getMenuForShop(String shopId) {
    return [
      // Hot Coffees
      Coffee(
        id: '${shopId}_latte',
        name: 'Signature Latte',
        description: 'Our signature espresso with steamed milk and vanilla',
        basePrice: 18.0,
        imageUrl: 'https://picsum.photos/seed/latte/300/200',
        isIced: false,
        defaultShots: 2,
      ),
      Coffee(
        id: '${shopId}_cappuccino',
        name: 'Cappuccino',
        description: 'Equal parts espresso, steamed milk, and foam',
        basePrice: 16.0,
        imageUrl: 'https://picsum.photos/seed/cappuccino/300/200',
        isIced: false,
        defaultShots: 1,
      ),
      Coffee(
        id: '${shopId}_americano',
        name: 'Americano',
        description: 'Espresso shots with hot water for a bold taste',
        basePrice: 14.0,
        imageUrl: 'https://picsum.photos/seed/americano/300/200',
        isIced: false,
        defaultShots: 2,
      ),
      // Iced Coffees
      Coffee(
        id: '${shopId}_iced_mocha',
        name: 'Iced Mocha',
        description: 'Espresso with chocolate, cold milk, and ice',
        basePrice: 20.0,
        imageUrl: 'https://picsum.photos/seed/icedmocha/300/200',
        isIced: true,
        defaultShots: 2,
      ),
      Coffee(
        id: '${shopId}_cold_brew',
        name: 'Cold Brew',
        description: 'Slow-steeped for 20 hours for a smooth, bold flavor',
        basePrice: 18.0,
        imageUrl: 'https://picsum.photos/seed/coldbrew/300/200',
        isIced: true,
        defaultShots: 0,
      ),
      // Pastries
      const Pastry(
        id: 'pastry_croissant',
        name: 'Butter Croissant',
        description: 'Flaky, buttery French croissant',
        basePrice: 12.0,
        imageUrl: 'https://picsum.photos/seed/croissant/300/200',
        containsGluten: true,
        isVegan: false,
      ),
      const Pastry(
        id: 'pastry_muffin',
        name: 'Chocolate Muffin',
        description: 'Rich double chocolate muffin',
        basePrice: 14.0,
        imageUrl: 'https://picsum.photos/seed/muffin/300/200',
        containsGluten: true,
        isVegan: false,
      ),
      const Pastry(
        id: 'pastry_scone',
        name: 'Blueberry Scone',
        description: 'Fresh blueberry scone with sugar glaze',
        basePrice: 13.0,
        imageUrl: 'https://picsum.photos/seed/scone/300/200',
        containsGluten: true,
        isVegan: false,
      ),
      // Sandwiches
      const Sandwich(
        id: 'sandwich_turkey',
        name: 'Turkey Club',
        description: 'Turkey, bacon, lettuce, tomato on sourdough',
        basePrice: 28.0,
        imageUrl: 'https://picsum.photos/seed/turkeyclub/300/200',
        isHot: false,
        defaultProtein: 'turkey',
      ),
      const Sandwich(
        id: 'sandwich_veggie',
        name: 'Veggie Wrap',
        description: 'Fresh vegetables with hummus in a spinach wrap',
        basePrice: 24.0,
        imageUrl: 'https://picsum.photos/seed/veggiewrap/300/200',
        isHot: false,
        defaultProtein: 'none',
      ),
      const Sandwich(
        id: 'sandwich_grilled',
        name: 'Grilled Cheese',
        description: 'Classic grilled cheese with cheddar and mozzarella',
        basePrice: 22.0,
        imageUrl: 'https://picsum.photos/seed/grilledcheese/300/200',
        isHot: true,
        defaultProtein: 'cheese',
      ),
    ];
  }

  /// Gets a specific shop by ID.
  static CoffeeShop? getShopById(String id) {
    try {
      return shops.firstWhere((shop) => shop.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Searches shops by name.
  static List<CoffeeShop> searchShops(String query) {
    if (query.isEmpty) return shops;

    final queryLower = query.toLowerCase();
    return shops
        .where((shop) => shop.name.toLowerCase().contains(queryLower))
        .toList();
  }

  /// Gets nearby shops (mock - returns all shops).
  static List<CoffeeShop> getNearbyShops({
    required double latitude,
    required double longitude,
    double radiusKm = 5.0,
  }) {
    // In a real app, calculate actual distance
    return List.from(shops);
  }
}
