/// CoffeeShop Remote Data Source
///
/// This module provides the remote data source interface and implementation
/// for fetching coffee shop data from the API.
///
/// **Data Source Pattern - Single Responsibility Principle:**
///
/// Each data source has ONE responsibility:
/// - Remote Data Source: Fetch data from the API
/// - Local Data Source: Manage cached data in local storage
///
/// The data source does NOT:
/// - Decide whether to use cache or network (that's the repository's job)
/// - Transform data to domain entities (that's done by the model's toEntity())
/// - Handle business logic (that's the use case's job)
///
/// **Why an Abstract Interface?**
///
/// ```dart
/// abstract class CoffeeShopRemoteDataSource {
///   Future<List<CoffeeShopModel>> getCoffeeShops();
/// }
/// ```
///
/// 1. **Testability**: We can create mock implementations for unit tests
/// 2. **Flexibility**: We can swap implementations (REST, GraphQL, etc.)
/// 3. **Dependency Inversion**: Repository depends on abstraction, not concrete class
library;

import '../../models/coffee_shop_model.dart';
import '../../models/menu_item_model.dart';
import '../../../core/network/api_client.dart';

// =============================================================================
// ABSTRACT INTERFACE
// =============================================================================

/// Abstract interface for remote coffee shop data operations.
///
/// Defines the contract that any remote data source implementation must follow.
/// This enables swapping implementations without changing dependent code.
abstract class CoffeeShopRemoteDataSource {
  /// Fetches all coffee shops from the API.
  ///
  /// Returns a list of [CoffeeShopModel] on success.
  /// Throws [ServerException] on API errors.
  /// Throws [NetworkException] on connection errors.
  Future<List<CoffeeShopModel>> getCoffeeShops();

  /// Fetches a specific coffee shop by ID.
  ///
  /// [id] - The unique identifier of the shop.
  ///
  /// Returns a [CoffeeShopModel] on success.
  /// Throws [ServerException] with 404 if shop not found.
  Future<CoffeeShopModel> getShopById(String id);

  /// Fetches the menu for a specific coffee shop.
  ///
  /// [shopId] - The unique identifier of the shop.
  ///
  /// Returns a list of menu item models (Coffee, Pastry, Sandwich).
  /// Throws [ServerException] with 404 if shop not found.
  Future<List<dynamic>> getShopMenu(String shopId);

  /// Searches coffee shops by query string.
  ///
  /// [query] - Search term to match against shop names.
  Future<List<CoffeeShopModel>> searchShops(String query);

  /// Fetches nearby coffee shops based on location.
  ///
  /// [latitude] - User's current latitude.
  /// [longitude] - User's current longitude.
  /// [radiusKm] - Search radius in kilometers.
  Future<List<CoffeeShopModel>> getNearbyShops({
    required double latitude,
    required double longitude,
    double radiusKm = 5.0,
  });
}

// =============================================================================
// IMPLEMENTATION
// =============================================================================

/// Implementation of [CoffeeShopRemoteDataSource] using Dio HTTP client.
///
/// **Endpoints:**
/// - GET /shops - List all coffee shops
/// - GET /shops/:id - Get shop by ID
/// - GET /shops/:id/menu - Get shop's menu
/// - GET /shops/search?q=query - Search shops
/// - GET /shops/nearby?lat=...&lng=...&radius=... - Get nearby shops
class CoffeeShopRemoteDataSourceImpl implements CoffeeShopRemoteDataSource {
  final ApiClient _apiClient;

  /// Creates a new [CoffeeShopRemoteDataSourceImpl].
  ///
  /// [apiClient] - The API client to use for HTTP requests.
  /// Defaults to the singleton instance if not provided.
  CoffeeShopRemoteDataSourceImpl({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instance;

  @override
  Future<List<CoffeeShopModel>> getCoffeeShops() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>('/shops');

      // Handle different response structures
      final data = response.data;
      if (data == null) {
        return [];
      }

      // API might return { "shops": [...] } or just [...]
      List<dynamic> shopsList;
      if (data.containsKey('shops')) {
        shopsList = data['shops'] as List<dynamic>;
      } else if (data.containsKey('data')) {
        shopsList = data['data'] as List<dynamic>;
      } else {
        shopsList = [data];
      }

      return CoffeeShopModel.fromJsonList(shopsList);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw ServerException(message: 'Failed to fetch coffee shops: $e');
    }
  }

  @override
  Future<CoffeeShopModel> getShopById(String id) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>('/shops/$id');

      final data = response.data;
      if (data == null) {
        throw const ServerException(
          message: 'Shop not found',
          statusCode: 404,
        );
      }

      // Handle wrapped response
      final shopData = data.containsKey('shop')
          ? data['shop'] as Map<String, dynamic>
          : data;

      return CoffeeShopModel.fromJson(shopData);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw ServerException(message: 'Failed to fetch shop: $e');
    }
  }

  @override
  Future<List<dynamic>> getShopMenu(String shopId) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/shops/$shopId/menu',
      );

      final data = response.data;
      if (data == null) {
        return [];
      }

      // Extract menu items array
      List<dynamic> menuList;
      if (data.containsKey('menu')) {
        menuList = data['menu'] as List<dynamic>;
      } else if (data.containsKey('items')) {
        menuList = data['items'] as List<dynamic>;
      } else {
        menuList = [];
      }

      // Use factory to parse each menu item to its correct type
      return menuList
          .map((json) => MenuItemModelFactory.fromJson(json as Map<String, dynamic>))
          .toList();
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw ServerException(message: 'Failed to fetch menu: $e');
    }
  }

  @override
  Future<List<CoffeeShopModel>> searchShops(String query) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/shops/search',
        queryParameters: {'q': query},
      );

      final data = response.data;
      if (data == null) {
        return [];
      }

      final shopsList = data['shops'] as List<dynamic>? ??
          data['results'] as List<dynamic>? ??
          [];

      return CoffeeShopModel.fromJsonList(shopsList);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw ServerException(message: 'Failed to search shops: $e');
    }
  }

  @override
  Future<List<CoffeeShopModel>> getNearbyShops({
    required double latitude,
    required double longitude,
    double radiusKm = 5.0,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/shops/nearby',
        queryParameters: {
          'lat': latitude,
          'lng': longitude,
          'radius': radiusKm,
        },
      );

      final data = response.data;
      if (data == null) {
        return [];
      }

      final shopsList = data['shops'] as List<dynamic>? ?? [];
      return CoffeeShopModel.fromJsonList(shopsList);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw ServerException(message: 'Failed to fetch nearby shops: $e');
    }
  }
}
