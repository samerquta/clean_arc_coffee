/// Coffee Shop Use Cases
///
/// These use cases encapsulate business logic for coffee shop operations.
///
/// **Use Case Pattern:**
///
/// A use case represents a single action or intent in the application.
/// It follows the **Single Responsibility Principle** - each use case does
/// exactly one thing.
///
/// **Benefits:**
/// 1. **Clear Intent**: The class name describes exactly what it does
/// 2. **Testability**: Business logic is isolated and easy to unit test
/// 3. **Reusability**: Can be used from multiple UI components
/// 4. **Maintainability**: Changes to business logic are localized
///
/// **Use Case vs Repository:**
/// - Repository: CRUD operations on data (what to fetch/save)
/// - Use Case: Business operations (what the user wants to accomplish)
///
/// **Example Flow:**
/// ```
/// UI → BLoC → Use Case → Repository → Data Source → API/DB
/// ```
library;

import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/coffee_shop.dart';
import '../entities/menu_item.dart';
import '../repositories/coffee_shop_repository.dart';

// =============================================================================
// GET COFFEE SHOPS USE CASE
// =============================================================================

/// Retrieves all available coffee shops.
///
/// This is a simple delegation use case - it passes the request to the
/// repository without additional business logic. Even simple delegations
/// are valuable because:
/// - They maintain consistent architecture
/// - They provide a place to add logic later
/// - They make testing easier
///
/// **Usage:**
/// ```dart
/// final useCase = GetCoffeeShopsUseCase(repository);
/// final result = await useCase();
/// result.fold(
///   (failure) => showError(failure.message),
///   (shops) => displayShops(shops),
/// );
/// ```
class GetCoffeeShopsUseCase {
  final CoffeeShopRepository repository;

  /// Creates a [GetCoffeeShopsUseCase] with the given repository.
  GetCoffeeShopsUseCase({required this.repository});

  /// Executes the use case.
  ///
  /// Returns [Right] with list of [CoffeeShop] on success.
  /// Returns [Left] with [Failure] on error.
  Future<Either<Failure, List<CoffeeShop>>> call() async {
    return repository.getCoffeeShops();
  }
}

// =============================================================================
// GET SHOP BY ID USE CASE
// =============================================================================

/// Retrieves a specific coffee shop by its ID.
///
/// Includes validation to ensure the ID is not empty before
/// making the repository call.
class GetShopByIdUseCase {
  final CoffeeShopRepository repository;

  GetShopByIdUseCase({required this.repository});

  /// Executes the use case.
  ///
  /// [shopId] - The unique identifier of the shop.
  ///
  /// Returns [Left] with [ValidationFailure] if shopId is empty.
  /// Returns [Right] with [CoffeeShop] on success.
  Future<Either<Failure, CoffeeShop>> call(String shopId) async {
    // Validation: shopId must not be empty
    if (shopId.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'Shop ID cannot be empty',
        field: 'shopId',
      ));
    }

    return repository.getShopById(shopId);
  }
}

// =============================================================================
// GET SHOP MENU USE CASE
// =============================================================================

/// Retrieves the menu for a specific coffee shop.
///
/// Validates the shop ID before fetching the menu.
class GetShopMenuUseCase {
  final CoffeeShopRepository repository;

  GetShopMenuUseCase({required this.repository});

  /// Executes the use case.
  ///
  /// [shopId] - The unique identifier of the shop.
  ///
  /// Returns [Left] with [ValidationFailure] if shopId is empty.
  /// Returns [Right] with list of [MenuItem] on success.
  Future<Either<Failure, List<MenuItem>>> call(String shopId) async {
    // Validation: shopId must not be empty
    if (shopId.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'Shop ID is required to fetch menu',
        field: 'shopId',
      ));
    }

    return repository.getShopMenu(shopId);
  }
}

// =============================================================================
// SEARCH SHOPS USE CASE
// =============================================================================

/// Searches for coffee shops matching a query.
///
/// Validates the search query before executing.
class SearchShopsUseCase {
  final CoffeeShopRepository repository;

  SearchShopsUseCase({required this.repository});

  /// Executes the use case.
  ///
  /// [query] - The search term.
  ///
  /// Returns [Left] with [ValidationFailure] if query is too short.
  /// Returns [Right] with matching shops on success.
  Future<Either<Failure, List<CoffeeShop>>> call(String query) async {
    // Validation: query must be at least 2 characters
    if (query.trim().length < 2) {
      return Left(ValidationFailure(
        message: 'Search query must be at least 2 characters',
        field: 'query',
      ));
    }

    return repository.searchShops(query.trim());
  }
}

// =============================================================================
// GET NEARBY SHOPS USE CASE
// =============================================================================

/// Parameters for the GetNearbyShopsUseCase.
class GetNearbyShopsParams {
  final double latitude;
  final double longitude;
  final double radiusKm;

  const GetNearbyShopsParams({
    required this.latitude,
    required this.longitude,
    this.radiusKm = 5.0,
  });
}

/// Retrieves coffee shops near a given location.
///
/// Validates coordinates before fetching.
class GetNearbyShopsUseCase {
  final CoffeeShopRepository repository;

  GetNearbyShopsUseCase({required this.repository});

  /// Executes the use case.
  ///
  /// [params] - Location parameters.
  ///
  /// Returns [Left] with [ValidationFailure] if coordinates are invalid.
  /// Returns [Right] with nearby shops on success.
  Future<Either<Failure, List<CoffeeShop>>> call(
    GetNearbyShopsParams params,
  ) async {
    // Validation: latitude must be between -90 and 90
    if (params.latitude < -90 || params.latitude > 90) {
      return Left(ValidationFailure(
        message: 'Latitude must be between -90 and 90',
        field: 'latitude',
      ));
    }

    // Validation: longitude must be between -180 and 180
    if (params.longitude < -180 || params.longitude > 180) {
      return Left(ValidationFailure(
        message: 'Longitude must be between -180 and 180',
        field: 'longitude',
      ));
    }

    // Validation: radius must be positive
    if (params.radiusKm <= 0) {
      return Left(ValidationFailure(
        message: 'Search radius must be positive',
        field: 'radiusKm',
      ));
    }

    return repository.getNearbyShops(
      latitude: params.latitude,
      longitude: params.longitude,
      radiusKm: params.radiusKm,
    );
  }
}
