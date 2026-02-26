/// Mock CoffeeShop Repository Implementation
///
/// This implementation provides dummy data for testing the UI without
/// requiring network connectivity or backend API.
///
/// **Usage:**
/// Replace the real repository with this in the DI container during development:
/// ```dart
/// getIt.registerLazySingleton<CoffeeShopRepository>(
///   () => MockCoffeeShopRepositoryImpl(),
/// );
/// ```
library;

import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../../domain/entities/coffee_shop.dart';
import '../../domain/entities/menu_item.dart';
import '../../domain/repositories/coffee_shop_repository.dart';
import '../mock/mock_data.dart';

/// Mock implementation that returns dummy data.
///
/// Simulates network delays for realistic testing.
class MockCoffeeShopRepositoryImpl implements CoffeeShopRepository {
  /// Simulated network delay in milliseconds.
  final int delayMs;

  /// Whether to simulate random errors (for testing error states).
  final bool simulateErrors;

  MockCoffeeShopRepositoryImpl({
    this.delayMs = 800,
    this.simulateErrors = false,
  });

  /// Simulates a network delay.
  Future<void> _simulateDelay() async {
    await Future.delayed(Duration(milliseconds: delayMs));
  }

  @override
  Future<Either<Failure, List<CoffeeShop>>> getCoffeeShops() async {
    await _simulateDelay();

    if (simulateErrors && DateTime.now().second % 5 == 0) {
      return Left(NetworkFailure(message: 'Simulated network error'));
    }

    return Right(MockCoffeeShopData.shops);
  }

  @override
  Future<Either<Failure, CoffeeShop>> getShopById(String id) async {
    await _simulateDelay();

    final shop = MockCoffeeShopData.getShopById(id);
    if (shop == null) {
      return Left(NotFoundFailure.forResource('CoffeeShop', id));
    }

    return Right(shop);
  }

  @override
  Future<Either<Failure, List<MenuItem>>> getShopMenu(String shopId) async {
    await _simulateDelay();

    // Check if shop exists
    final shop = MockCoffeeShopData.getShopById(shopId);
    if (shop == null) {
      return Left(NotFoundFailure.forResource('CoffeeShop', shopId));
    }

    return Right(MockCoffeeShopData.getMenuForShop(shopId));
  }

  @override
  Future<Either<Failure, List<CoffeeShop>>> searchShops(String query) async {
    await _simulateDelay();

    if (query.isEmpty) {
      return Right(MockCoffeeShopData.shops);
    }

    return Right(MockCoffeeShopData.searchShops(query));
  }

  @override
  Future<Either<Failure, List<CoffeeShop>>> getNearbyShops({
    required double latitude,
    required double longitude,
    double radiusKm = 5.0,
  }) async {
    await _simulateDelay();

    return Right(MockCoffeeShopData.getNearbyShops(
      latitude: latitude,
      longitude: longitude,
      radiusKm: radiusKm,
    ));
  }
}
