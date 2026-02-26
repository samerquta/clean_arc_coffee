/// CoffeeShop Repository Interface
///
/// This abstract class defines the contract for coffee shop data operations.
/// It follows the **Dependency Inversion Principle (DIP)** from SOLID.
///
/// **Why Use Repository Interfaces?**
///
/// 1. **Dependency Inversion Principle**: High-level modules (use cases, BLoCs)
///    should not depend on low-level modules (API, database). Both should depend
///    on abstractions (this interface).
///
/// 2. **Testability**: By depending on abstractions, we can easily mock repositories
///    in unit tests without needing actual API or database connections.
///
/// 3. **Flexibility**: We can swap implementations (e.g., from REST API to GraphQL)
///    without changing business logic.
///
/// 4. **Separation of Concerns**: The domain layer defines WHAT operations are needed,
///    while the data layer implements HOW they're performed.
///
/// **Architecture Flow:**
/// ```
/// [Presentation] → [Domain Use Cases] → [Domain Repository Interface]
///                                                    ↑
///                                        [Data Repository Implementation]
///                                                    ↓
///                                        [Data Sources (API, DB)]
/// ```
///
/// **Usage Example (in Use Case):**
/// ```dart
/// class GetCoffeeShopsUseCase {
///   final CoffeeShopRepository repository; // Depends on abstraction
///
///   GetCoffeeShopsUseCase(this.repository);
///
///   Future<Either<Failure, List<CoffeeShop>>> call() {
///     return repository.getCoffeeShops();
///   }
/// }
/// ```
library;

import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/coffee_shop.dart';
import '../entities/menu_item.dart';

/// Abstract repository interface for coffee shop operations.
///
/// Implementations of this interface handle the actual data retrieval
/// from remote APIs and/or local cache.
abstract class CoffeeShopRepository {
  /// Retrieves all available coffee shops.
  ///
  /// Returns [Right] with a list of [CoffeeShop] on success.
  /// Returns [Left] with a [Failure] on error (network, server, cache issues).
  ///
  /// **Implementation Notes:**
  /// - Should implement caching strategy (cache-first or network-first)
  /// - May include pagination in future versions
  /// - Should handle offline scenarios gracefully
  Future<Either<Failure, List<CoffeeShop>>> getCoffeeShops();

  /// Retrieves a specific coffee shop by its ID.
  ///
  /// [id] - The unique identifier of the coffee shop.
  ///
  /// Returns [Right] with the [CoffeeShop] on success.
  /// Returns [Left] with [NotFoundFailure] if shop doesn't exist.
  /// Returns [Left] with other [Failure] types for other errors.
  Future<Either<Failure, CoffeeShop>> getShopById(String id);

  /// Retrieves the menu items for a specific coffee shop.
  ///
  /// [shopId] - The unique identifier of the coffee shop.
  ///
  /// Returns [Right] with a list of [MenuItem] on success.
  /// Returns [Left] with [NotFoundFailure] if shop doesn't exist.
  /// Returns [Left] with other [Failure] types for other errors.
  ///
  /// **Note**: Menu items can be [Coffee], [Pastry], or [Sandwich]
  /// (polymorphic return type).
  Future<Either<Failure, List<MenuItem>>> getShopMenu(String shopId);

  /// Searches coffee shops by query string.
  ///
  /// [query] - Search term to match against shop names, locations, etc.
  ///
  /// Returns [Right] with matching [CoffeeShop] list on success.
  /// Returns [Left] with a [Failure] on error.
  Future<Either<Failure, List<CoffeeShop>>> searchShops(String query);

  /// Retrieves nearby coffee shops based on user location.
  ///
  /// [latitude] - User's current latitude.
  /// [longitude] - User's current longitude.
  /// [radiusKm] - Search radius in kilometers.
  ///
  /// Returns [Right] with nearby [CoffeeShop] list sorted by distance.
  /// Returns [Left] with a [Failure] on error.
  Future<Either<Failure, List<CoffeeShop>>> getNearbyShops({
    required double latitude,
    required double longitude,
    double radiusKm = 5.0,
  });
}
