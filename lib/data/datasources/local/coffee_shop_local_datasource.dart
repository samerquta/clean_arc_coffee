/// CoffeeShop Local Data Source
///
/// This module provides the local data source interface and implementation
/// for caching coffee shop data using SQLite.
///
/// **Local Data Source Responsibilities:**
///
/// 1. **Cache Storage**: Save data locally for offline access
/// 2. **Cache Retrieval**: Read cached data when network is unavailable
/// 3. **Cache Invalidation**: Track cache age and determine expiration
///
/// **Cache Strategy:**
/// - Each cached item has a `cached_at` timestamp
/// - Cache expires after [cacheValidityDuration] (default: 1 hour)
/// - Repository decides when to use cache vs. network
///
/// **Database Schema:**
/// ```sql
/// CREATE TABLE coffee_shops (
///   id TEXT PRIMARY KEY,
///   name TEXT NOT NULL,
///   data TEXT NOT NULL,  -- JSON string
///   cached_at INTEGER NOT NULL
/// );
/// ```
library;

import 'dart:convert';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../../models/coffee_shop_model.dart';
import '../../../core/network/api_client.dart';

// =============================================================================
// ABSTRACT INTERFACE
// =============================================================================

/// Abstract interface for local coffee shop data operations.
///
/// Defines the contract for caching operations. Implementations can use
/// SQLite, SharedPreferences, Hive, or any other local storage solution.
abstract class CoffeeShopLocalDataSource {
  /// Retrieves all cached coffee shops.
  ///
  /// Returns an empty list if no cached data exists.
  /// Throws [CacheException] on database errors.
  Future<List<CoffeeShopModel>> getCachedShops();

  /// Saves coffee shops to local cache.
  ///
  /// [shops] - The list of shops to cache.
  /// Overwrites any existing cached data.
  Future<void> cacheShops(List<CoffeeShopModel> shops);

  /// Retrieves a cached coffee shop by ID.
  ///
  /// [id] - The unique identifier of the shop.
  ///
  /// Returns null if shop is not in cache.
  /// Throws [CacheException] on database errors.
  Future<CoffeeShopModel?> getCachedShopById(String id);

  /// Saves a single coffee shop to cache.
  ///
  /// [shop] - The shop to cache.
  Future<void> cacheShop(CoffeeShopModel shop);

  /// Clears all cached coffee shops.
  Future<void> clearCache();

  /// Checks if cached data is still valid (not expired).
  Future<bool> isCacheValid();
}

// =============================================================================
// IMPLEMENTATION
// =============================================================================

/// Implementation of [CoffeeShopLocalDataSource] using SQLite.
///
/// **Cache Expiration Logic:**
/// - Each entry has a `cached_at` timestamp
/// - [isCacheValid] checks if any entry is younger than [cacheValidityDuration]
/// - Expired cache is NOT automatically deleted (repository decides)
class CoffeeShopLocalDataSourceImpl implements CoffeeShopLocalDataSource {
  static const String _tableName = 'coffee_shops';
  static const String _databaseName = 'coffee_app.db';
  static const int _databaseVersion = 1;

  /// How long cached data remains valid.
  final Duration cacheValidityDuration;

  Database? _database;

  /// Creates a new [CoffeeShopLocalDataSourceImpl].
  ///
  /// [cacheValidityDuration] - How long cache remains valid. Defaults to 1 hour.
  CoffeeShopLocalDataSourceImpl({
    this.cacheValidityDuration = const Duration(hours: 1),
  });

  /// Gets or initializes the database.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initializes the SQLite database.
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Creates database tables.
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        data TEXT NOT NULL,
        cached_at INTEGER NOT NULL
      )
    ''');

    // Create index for faster lookups
    await db.execute('''
      CREATE INDEX idx_coffee_shops_cached_at ON $_tableName (cached_at)
    ''');
  }

  /// Handles database schema upgrades.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Add migration logic here when schema changes
    if (oldVersion < 2) {
      // Example: Add new column in version 2
      // await db.execute('ALTER TABLE $_tableName ADD COLUMN new_field TEXT');
    }
  }

  @override
  Future<List<CoffeeShopModel>> getCachedShops() async {
    try {
      final db = await database;
      final results = await db.query(
        _tableName,
        orderBy: 'name ASC',
      );

      if (results.isEmpty) {
        return [];
      }

      return results.map((row) {
        final jsonData = jsonDecode(row['data'] as String) as Map<String, dynamic>;
        return CoffeeShopModel.fromJson(jsonData);
      }).toList();
    } catch (e) {
      throw CacheException(message: 'Failed to get cached shops: $e');
    }
  }

  @override
  Future<void> cacheShops(List<CoffeeShopModel> shops) async {
    try {
      final db = await database;
      final now = DateTime.now().millisecondsSinceEpoch;

      // Use a batch for better performance
      final batch = db.batch();

      // Clear existing cache
      batch.delete(_tableName);

      // Insert new data
      for (final shop in shops) {
        batch.insert(
          _tableName,
          {
            'id': shop.id,
            'name': shop.name,
            'data': jsonEncode(shop.toJson()),
            'cached_at': now,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      await batch.commit(noResult: true);
    } catch (e) {
      throw CacheException(message: 'Failed to cache shops: $e');
    }
  }

  @override
  Future<CoffeeShopModel?> getCachedShopById(String id) async {
    try {
      final db = await database;
      final results = await db.query(
        _tableName,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (results.isEmpty) {
        return null;
      }

      final jsonData = jsonDecode(results.first['data'] as String) as Map<String, dynamic>;
      return CoffeeShopModel.fromJson(jsonData);
    } catch (e) {
      throw CacheException(message: 'Failed to get cached shop: $e');
    }
  }

  @override
  Future<void> cacheShop(CoffeeShopModel shop) async {
    try {
      final db = await database;
      final now = DateTime.now().millisecondsSinceEpoch;

      await db.insert(
        _tableName,
        {
          'id': shop.id,
          'name': shop.name,
          'data': jsonEncode(shop.toJson()),
          'cached_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw CacheException(message: 'Failed to cache shop: $e');
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      final db = await database;
      await db.delete(_tableName);
    } catch (e) {
      throw CacheException(message: 'Failed to clear cache: $e');
    }
  }

  @override
  Future<bool> isCacheValid() async {
    try {
      final db = await database;
      final now = DateTime.now().millisecondsSinceEpoch;
      final expirationTime = now - cacheValidityDuration.inMilliseconds;

      // Check if any entry was cached after the expiration threshold
      final results = await db.rawQuery('''
        SELECT COUNT(*) as count FROM $_tableName 
        WHERE cached_at > ?
      ''', [expirationTime]);

      final count = Sqflite.firstIntValue(results) ?? 0;
      return count > 0;
    } catch (e) {
      // If we can't check, assume cache is invalid
      return false;
    }
  }

  /// Returns the age of the oldest cache entry.
  Future<Duration?> getCacheAge() async {
    try {
      final db = await database;
      final results = await db.rawQuery('''
        SELECT MIN(cached_at) as oldest FROM $_tableName
      ''');

      if (results.isEmpty || results.first['oldest'] == null) {
        return null;
      }

      final oldestTimestamp = results.first['oldest'] as int;
      final now = DateTime.now().millisecondsSinceEpoch;
      return Duration(milliseconds: now - oldestTimestamp);
    } catch (e) {
      return null;
    }
  }

  /// Closes the database connection.
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
