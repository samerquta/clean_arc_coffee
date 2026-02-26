/// User Repository Implementation
///
/// This module implements the UserRepository interface for user profile
/// and address management operations.
///
/// **User Data Caching Strategy:**
///
/// User profile data is cached for offline access but should be refreshed
/// when possible to ensure accuracy. Addresses are part of the user profile
/// and cached together.
///
/// **Privacy Considerations:**
/// - User data should be cleared on logout
/// - Sensitive data (tokens) should not be cached in plain text
library;

import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;

import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../models/user_model.dart';

/// Implementation of [UserRepository] with local caching.
///
/// **Note**: This implementation includes a simplified local cache.
/// In production, you would inject a UserLocalDataSource similar
/// to CoffeeShopLocalDataSource.
class UserRepositoryImpl implements UserRepository {
  final ApiClient _apiClient;

  // In-memory cache for user data
  final Map<String, UserModel> _userCache = {};

  // SQLite database for persistent cache
  Database? _database;
  static const String _tableName = 'user_cache';

  UserRepositoryImpl({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instance;

  /// Gets or initializes the database.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final dbFile = path.join(dbPath, 'user_cache.db');

    return await openDatabase(
      dbFile,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id TEXT PRIMARY KEY,
            data TEXT NOT NULL,
            cached_at INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  @override
  Future<Either<Failure, User>> getUserProfile(String userId) async {
    _log('getUserProfile: Fetching profile for user $userId...');

    try {
      // Try remote first
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/users/$userId',
      );

      if (response.data == null) {
        return Left(NotFoundFailure.forResource('User', userId));
      }

      final userData = response.data!.containsKey('user')
          ? response.data!['user'] as Map<String, dynamic>
          : response.data!;

      final userModel = UserModel.fromJson(userData);

      // Cache the user
      _userCache[userId] = userModel;
      await _cacheUser(userModel);

      _log('getUserProfile: Success');
      return Right(userModel.toEntity());
    } on ServerException catch (e) {
      if (e.statusCode == 404) {
        return Left(NotFoundFailure.forResource('User', userId));
      }
      _log('getUserProfile: Server error - trying cache...');
      return _getCachedUserOrFail(userId, e);
    } on NetworkException catch (e) {
      _log('getUserProfile: Network error - trying cache...');
      return _getCachedUserOrFail(userId, e);
    } catch (e) {
      _log('getUserProfile: Unexpected error - $e');
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  /// Attempts to get cached user or returns failure.
  Future<Either<Failure, User>> _getCachedUserOrFail(
    String userId,
    Exception originalError,
  ) async {
    // Try in-memory cache first
    final memCached = _userCache[userId];
    if (memCached != null) {
      _log('getUserProfile: Returning in-memory cached user');
      return Right(memCached.toEntity());
    }

    // Try persistent cache
    try {
      final dbCached = await _getCachedUser(userId);
      if (dbCached != null) {
        _log('getUserProfile: Returning database cached user');
        return Right(dbCached.toEntity());
      }
    } catch (e) {
      _log('getUserProfile: Cache error - $e');
    }

    return Left(_mapExceptionToFailure(originalError));
  }

  @override
  Future<Either<Failure, void>> updateProfile(User user) async {
    _log('updateProfile: Updating profile for user ${user.id}...');

    try {
      final userModel = UserModel.fromEntity(user);

      await _apiClient.put<Map<String, dynamic>>(
        '/users/${user.id}',
        data: userModel.toJson(),
      );

      // Update cache
      _userCache[user.id] = userModel;
      await _cacheUser(userModel);

      _log('updateProfile: Success');
      return const Right(null);
    } on ServerException catch (e) {
      if (e.statusCode == 400) {
        return Left(ValidationFailure(message: e.message));
      } else if (e.statusCode == 401 || e.statusCode == 403) {
        return Left(AuthFailure(message: e.message));
      }
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addAddress(
    String userId,
    Address address,
  ) async {
    _log('addAddress: Adding address for user $userId...');

    try {
      final addressModel = AddressModel.fromEntity(address);

      await _apiClient.post<Map<String, dynamic>>(
        '/users/$userId/addresses',
        data: addressModel.toJson(),
      );

      // Invalidate cache to force refresh
      _userCache.remove(userId);
      await _removeCachedUser(userId);

      _log('addAddress: Success');
      return const Right(null);
    } on ServerException catch (e) {
      if (e.statusCode == 400) {
        return Left(ValidationFailure(message: e.message));
      }
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateAddress(
    String userId,
    Address address,
  ) async {
    _log('updateAddress: Updating address ${address.id} for user $userId...');

    try {
      final addressModel = AddressModel.fromEntity(address);

      await _apiClient.put<Map<String, dynamic>>(
        '/users/$userId/addresses/${address.id}',
        data: addressModel.toJson(),
      );

      // Invalidate cache
      _userCache.remove(userId);
      await _removeCachedUser(userId);

      _log('updateAddress: Success');
      return const Right(null);
    } on ServerException catch (e) {
      if (e.statusCode == 404) {
        return Left(NotFoundFailure.forResource('Address', address.id));
      } else if (e.statusCode == 400) {
        return Left(ValidationFailure(message: e.message));
      }
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> removeAddress(
    String userId,
    String addressId,
  ) async {
    _log('removeAddress: Removing address $addressId for user $userId...');

    try {
      await _apiClient.delete<Map<String, dynamic>>(
        '/users/$userId/addresses/$addressId',
      );

      // Invalidate cache
      _userCache.remove(userId);
      await _removeCachedUser(userId);

      _log('removeAddress: Success');
      return const Right(null);
    } on ServerException catch (e) {
      if (e.statusCode == 404) {
        return Left(NotFoundFailure.forResource('Address', addressId));
      } else if (e.statusCode == 400) {
        return Left(ValidationFailure(message: e.message));
      }
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> setDefaultAddress(
    String userId,
    String addressId,
  ) async {
    _log('setDefaultAddress: Setting $addressId as default for user $userId...');

    try {
      await _apiClient.put<Map<String, dynamic>>(
        '/users/$userId/addresses/$addressId/default',
      );

      // Invalidate cache
      _userCache.remove(userId);
      await _removeCachedUser(userId);

      _log('setDefaultAddress: Success');
      return const Right(null);
    } on ServerException catch (e) {
      if (e.statusCode == 404) {
        return Left(NotFoundFailure.forResource('Address', addressId));
      }
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Address>>> getAddresses(String userId) async {
    _log('getAddresses: Fetching addresses for user $userId...');

    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/users/$userId/addresses',
      );

      final data = response.data;
      if (data == null) {
        return const Right([]);
      }

      final addressesList = data['addresses'] as List<dynamic>? ?? [];
      final addresses = AddressModel.fromJsonList(addressesList)
          .map((m) => m.toEntity())
          .toList();

      _log('getAddresses: Found ${addresses.length} addresses');
      return Right(addresses);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      // Try to get from cached user
      final cached = _userCache[userId];
      if (cached != null) {
        final addresses = cached.addresses.map((m) => m.toEntity()).toList();
        _log('getAddresses: Returning ${addresses.length} cached addresses');
        return Right(addresses);
      }
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isEmailRegistered(String email) async {
    _log('isEmailRegistered: Checking email $email...');

    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/users/check-email',
        queryParameters: {'email': email},
      );

      final exists = response.data?['exists'] as bool? ?? false;
      return Right(exists);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount(String userId) async {
    _log('deleteAccount: Deleting account $userId...');

    try {
      await _apiClient.delete<Map<String, dynamic>>('/users/$userId');

      // Clear all cached data
      _userCache.clear();
      await _clearAllCache();

      _log('deleteAccount: Success');
      return const Right(null);
    } on ServerException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        return Left(AuthFailure(message: e.message));
      }
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  // ===========================================================================
  // CACHE HELPER METHODS
  // ===========================================================================

  Future<void> _cacheUser(UserModel user) async {
    try {
      final db = await database;
      await db.insert(
        _tableName,
        {
          'id': user.id,
          'data': jsonEncode(user.toJson()),
          'cached_at': DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      _log('Failed to cache user: $e');
    }
  }

  Future<UserModel?> _getCachedUser(String userId) async {
    try {
      final db = await database;
      final results = await db.query(
        _tableName,
        where: 'id = ?',
        whereArgs: [userId],
        limit: 1,
      );

      if (results.isEmpty) return null;

      final data = jsonDecode(results.first['data'] as String);
      return UserModel.fromJson(data as Map<String, dynamic>);
    } catch (e) {
      _log('Failed to get cached user: $e');
      return null;
    }
  }

  Future<void> _removeCachedUser(String userId) async {
    try {
      final db = await database;
      await db.delete(
        _tableName,
        where: 'id = ?',
        whereArgs: [userId],
      );
    } catch (e) {
      _log('Failed to remove cached user: $e');
    }
  }

  Future<void> _clearAllCache() async {
    try {
      final db = await database;
      await db.delete(_tableName);
    } catch (e) {
      _log('Failed to clear cache: $e');
    }
  }

  // ===========================================================================
  // HELPER METHODS
  // ===========================================================================

  Failure _mapExceptionToFailure(Exception exception) {
    if (exception is ServerException) {
      return ServerFailure(
        message: exception.message,
        statusCode: exception.statusCode,
      );
    } else if (exception is NetworkException) {
      return NetworkFailure(message: exception.message);
    } else {
      return UnexpectedFailure(message: exception.toString());
    }
  }

  void _log(String message) {
    print('[UserRepository] $message');
  }

  /// Clears all user data (call on logout).
  Future<void> clearUserData() async {
    _userCache.clear();
    await _clearAllCache();
  }
}
