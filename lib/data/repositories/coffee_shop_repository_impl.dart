/// CoffeeShop Repository Implementation
///
/// This module demonstrates the **Repository Pattern** - a key component
/// of Clean Architecture that abstracts data sources from the domain layer.
///
/// **Repository Pattern Benefits:**
///
/// 1. **Single Source of Truth**: The repository decides where data comes from
///    (network, cache, or both), providing a unified interface to consumers.
///
/// 2. **Offline Support**: By coordinating remote and local data sources,
///    repositories can provide data even when offline.
///
/// 3. **Caching Strategy**: The repository encapsulates caching logic,
///    deciding when to use cached data vs. fetching fresh data.
///
/// 4. **Error Abstraction**: Raw exceptions from data sources are transformed
///    into domain-level Failure objects.
///
/// **Data Flow:**
/// ```
/// Use Case → Repository Interface (domain)
///                    ↑
///           Repository Implementation (data)
///                    ↓
///        ┌───────────┴───────────┐
///        ↓                       ↓
///   Remote Data Source     Local Data Source
///        ↓                       ↓
///      API                   SQLite
/// ```
///
/// **Caching Strategy Used: Network-First with Cache Fallback**
/// 1. Try to fetch from network
/// 2. On success: cache the data, return fresh data
/// 3. On failure: try to return cached data
/// 4. If both fail: return Failure
library;

import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../domain/entities/coffee_shop.dart';
import '../../domain/entities/menu_item.dart';
import '../../domain/repositories/coffee_shop_repository.dart';
import '../datasources/remote/coffee_shop_remote_datasource.dart';
import '../datasources/local/coffee_shop_local_datasource.dart';
import '../models/coffee_shop_model.dart';

/// Implementation of [CoffeeShopRepository] using remote and local data sources.
///
/// This repository coordinates between network and cache to provide
/// resilient data access with offline support.
class CoffeeShopRepositoryImpl implements CoffeeShopRepository {
  final CoffeeShopRemoteDataSource remoteDataSource;
  final CoffeeShopLocalDataSource localDataSource;

  /// Creates a new [CoffeeShopRepositoryImpl].
  ///
  /// [remoteDataSource] - Data source for API calls.
  /// [localDataSource] - Data source for local caching.
  CoffeeShopRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<CoffeeShop>>> getCoffeeShops() async {
    _log('getCoffeeShops: Fetching coffee shops...');

    try {
      // Step 1: Try to fetch from remote
      _log('getCoffeeShops: Attempting remote fetch...');
      final remoteShops = await remoteDataSource.getCoffeeShops();

      // Step 2: Cache the results
      _log('getCoffeeShops: Caching ${remoteShops.length} shops...');
      await localDataSource.cacheShops(remoteShops);

      // Step 3: Convert models to entities and return
      final entities = remoteShops.map((model) => model.toEntity()).toList();
      _log('getCoffeeShops: Success - returning ${entities.length} shops');
      return Right(entities);
    } on NetworkException catch (e) {
      // Network error - try cache fallback
      _log('getCoffeeShops: Network error - ${e.message}. Trying cache...');
      return _getCachedShopsOrFail(e);
    } on ServerException catch (e) {
      // Server error - try cache fallback for certain errors
      _log('getCoffeeShops: Server error - ${e.message}. Trying cache...');
      return _getCachedShopsOrFail(e);
    } on CacheException catch (e) {
      _log('getCoffeeShops: Cache error - ${e.message}');
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      _log('getCoffeeShops: Unexpected error - $e');
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  /// Attempts to get cached shops, or returns appropriate failure.
  Future<Either<Failure, List<CoffeeShop>>> _getCachedShopsOrFail(
    Exception originalError,
  ) async {
    try {
      final cachedShops = await localDataSource.getCachedShops();

      if (cachedShops.isNotEmpty) {
        _log('getCoffeeShops: Returning ${cachedShops.length} cached shops');
        final entities = cachedShops.map((m) => m.toEntity()).toList();
        return Right(entities);
      } else {
        _log('getCoffeeShops: Cache is empty, returning original error');
        return Left(_mapExceptionToFailure(originalError));
      }
    } on CacheException catch (e) {
      _log('getCoffeeShops: Cache fallback failed - ${e.message}');
      return Left(_mapExceptionToFailure(originalError));
    }
  }

  @override
  Future<Either<Failure, CoffeeShop>> getShopById(String id) async {
    _log('getShopById: Fetching shop $id...');

    try {
      // Try remote first
      _log('getShopById: Attempting remote fetch...');
      final remoteShop = await remoteDataSource.getShopById(id);

      // Cache the result
      await localDataSource.cacheShop(remoteShop);

      _log('getShopById: Success - returning shop');
      return Right(remoteShop.toEntity());
    } on NetworkException catch (e) {
      _log('getShopById: Network error - trying cache...');
      return _getCachedShopOrFail(id, e);
    } on ServerException catch (e) {
      // If 404, don't try cache - item genuinely doesn't exist
      if (e.statusCode == 404) {
        _log('getShopById: Shop not found');
        return Left(NotFoundFailure.forResource('CoffeeShop', id));
      }
      _log('getShopById: Server error - trying cache...');
      return _getCachedShopOrFail(id, e);
    } catch (e) {
      _log('getShopById: Unexpected error - $e');
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  /// Attempts to get cached shop by ID, or returns appropriate failure.
  Future<Either<Failure, CoffeeShop>> _getCachedShopOrFail(
    String id,
    Exception originalError,
  ) async {
    try {
      final cachedShop = await localDataSource.getCachedShopById(id);

      if (cachedShop != null) {
        _log('getShopById: Returning cached shop');
        return Right(cachedShop.toEntity());
      } else {
        _log('getShopById: Shop not in cache');
        return Left(_mapExceptionToFailure(originalError));
      }
    } on CacheException {
      return Left(_mapExceptionToFailure(originalError));
    }
  }

  @override
  Future<Either<Failure, List<MenuItem>>> getShopMenu(String shopId) async {
    _log('getShopMenu: Fetching menu for shop $shopId...');

    try {
      // Menus are typically dynamic, so we don't cache them
      final menuItems = await remoteDataSource.getShopMenu(shopId);

      _log('getShopMenu: Success - returning ${menuItems.length} items');
      // Menu items are already converted to entities by the factory
      return Right(menuItems.cast<MenuItem>());
    } on ServerException catch (e) {
      if (e.statusCode == 404) {
        return Left(NotFoundFailure.forResource('CoffeeShop', shopId));
      }
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CoffeeShop>>> searchShops(String query) async {
    _log('searchShops: Searching for "$query"...');

    try {
      final results = await remoteDataSource.searchShops(query);
      final entities = results.map((m) => m.toEntity()).toList();

      _log('searchShops: Found ${entities.length} results');
      return Right(entities);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      // For search, we could search cached shops as fallback
      _log('searchShops: Network error - searching cache...');
      return _searchCachedShops(query);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  /// Searches cached shops as fallback.
  Future<Either<Failure, List<CoffeeShop>>> _searchCachedShops(
    String query,
  ) async {
    try {
      final cachedShops = await localDataSource.getCachedShops();
      final queryLower = query.toLowerCase();

      final matches = cachedShops
          .where((shop) => shop.name.toLowerCase().contains(queryLower))
          .map((m) => m.toEntity())
          .toList();

      _log('searchShops: Found ${matches.length} cached matches');
      return Right(matches);
    } catch (e) {
      return Left(NetworkFailure(message: 'No internet and cache search failed'));
    }
  }

  @override
  Future<Either<Failure, List<CoffeeShop>>> getNearbyShops({
    required double latitude,
    required double longitude,
    double radiusKm = 5.0,
  }) async {
    _log('getNearbyShops: Finding shops near ($latitude, $longitude)...');

    try {
      final shops = await remoteDataSource.getNearbyShops(
        latitude: latitude,
        longitude: longitude,
        radiusKm: radiusKm,
      );

      // Cache these as well
      if (shops.isNotEmpty) {
        await localDataSource.cacheShops(shops);
      }

      final entities = shops.map((m) => m.toEntity()).toList();
      _log('getNearbyShops: Found ${entities.length} nearby shops');
      return Right(entities);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      // Could calculate distance from cached shops as fallback
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  // ===========================================================================
  // HELPER METHODS
  // ===========================================================================

  /// Maps data source exceptions to domain Failure types.
  Failure _mapExceptionToFailure(Exception exception) {
    if (exception is ServerException) {
      return ServerFailure(
        message: exception.message,
        statusCode: exception.statusCode,
      );
    } else if (exception is NetworkException) {
      return NetworkFailure(message: exception.message);
    } else if (exception is CacheException) {
      return CacheFailure(message: exception.message);
    } else {
      return UnexpectedFailure(message: exception.toString());
    }
  }

  /// Logs debug messages.
  void _log(String message) {
    // TODO: Replace with proper logging framework
    print('[CoffeeShopRepository] $message');
  }
}
