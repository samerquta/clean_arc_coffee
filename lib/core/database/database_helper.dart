/// Database Helper
///
/// This module provides centralized database initialization and management.
///
/// **Singleton Pattern for Database:**
///
/// Only one database connection should exist throughout the app to:
/// - Prevent resource waste from multiple connections
/// - Ensure consistent read/write operations
/// - Simplify connection lifecycle management
library;

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Singleton database helper for managing SQLite connections.
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  static const String _databaseName = 'coffee_app.db';
  static const int _databaseVersion = 1;

  DatabaseHelper._init();

  /// Gets the database instance, initializing if necessary.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  /// Initializes the database.
  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  /// Creates all database tables.
  Future<void> _createDB(Database db, int version) async {
    // Coffee shops table
    await db.execute('''
      CREATE TABLE coffee_shops (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        data TEXT NOT NULL,
        cached_at INTEGER NOT NULL
      )
    ''');

    // Orders table
    await db.execute('''
      CREATE TABLE orders (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        shop_id TEXT NOT NULL,
        type TEXT NOT NULL,
        status TEXT NOT NULL,
        data TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        cached_at INTEGER NOT NULL
      )
    ''');

    // User profile cache table
    await db.execute('''
      CREATE TABLE user_cache (
        id TEXT PRIMARY KEY,
        data TEXT NOT NULL,
        cached_at INTEGER NOT NULL
      )
    ''');

    // Create indices for faster queries
    await db.execute(
      'CREATE INDEX idx_orders_user_id ON orders (user_id)',
    );
    await db.execute(
      'CREATE INDEX idx_orders_status ON orders (status)',
    );
    await db.execute(
      'CREATE INDEX idx_coffee_shops_cached_at ON coffee_shops (cached_at)',
    );
  }

  /// Handles database schema upgrades.
  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    // Add migration logic here as the schema evolves
    // Example:
    // if (oldVersion < 2) {
    //   await db.execute('ALTER TABLE orders ADD COLUMN new_field TEXT');
    // }
  }

  /// Clears all cached data (useful for logout).
  Future<void> clearAllCaches() async {
    final db = await database;
    await db.delete('coffee_shops');
    await db.delete('orders');
    await db.delete('user_cache');
  }

  /// Closes the database connection.
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
