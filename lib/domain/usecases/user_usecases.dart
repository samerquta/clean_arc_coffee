/// User Use Cases
///
/// These use cases encapsulate business logic for user management.
library;

import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/user.dart';
import '../repositories/user_repository.dart';

// =============================================================================
// GET USER PROFILE USE CASE
// =============================================================================

/// Retrieves a user's profile.
class GetUserProfileUseCase {
  final UserRepository repository;

  GetUserProfileUseCase({required this.repository});

  /// Executes the use case.
  ///
  /// [userId] - The user's unique identifier.
  Future<Either<Failure, User>> call(String userId) async {
    if (userId.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'User ID is required',
        field: 'userId',
      ));
    }

    return repository.getUserProfile(userId);
  }
}

// =============================================================================
// UPDATE USER PROFILE USE CASE
// =============================================================================

/// Updates a user's profile information.
class UpdateUserProfileUseCase {
  final UserRepository repository;

  UpdateUserProfileUseCase({required this.repository});

  /// Executes the use case.
  ///
  /// [user] - The updated user object.
  Future<Either<Failure, void>> call(User user) async {
    // Validate user data
    if (user.name.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'Name cannot be empty',
        field: 'name',
      ));
    }

    if (user.email.trim().isEmpty || !_isValidEmail(user.email)) {
      return Left(ValidationFailure(
        message: 'Valid email is required',
        field: 'email',
      ));
    }

    return repository.updateProfile(user);
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
}

// =============================================================================
// ADD ADDRESS USE CASE
// =============================================================================

/// Adds a new address to a user's profile.
class AddAddressUseCase {
  final UserRepository repository;

  AddAddressUseCase({required this.repository});

  /// Executes the use case.
  ///
  /// [userId] - The user's unique identifier.
  /// [address] - The address to add.
  Future<Either<Failure, void>> call(String userId, Address address) async {
    if (userId.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'User ID is required',
        field: 'userId',
      ));
    }

    // Validate address
    if (address.street.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'Street address is required',
        field: 'street',
      ));
    }

    if (address.city.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'City is required',
        field: 'city',
      ));
    }

    if (address.zipCode.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'ZIP code is required',
        field: 'zipCode',
      ));
    }

    return repository.addAddress(userId, address);
  }
}

// =============================================================================
// GET ADDRESSES USE CASE
// =============================================================================

/// Retrieves all addresses for a user.
class GetAddressesUseCase {
  final UserRepository repository;

  GetAddressesUseCase({required this.repository});

  Future<Either<Failure, List<Address>>> call(String userId) async {
    if (userId.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'User ID is required',
        field: 'userId',
      ));
    }

    return repository.getAddresses(userId);
  }
}

// =============================================================================
// REMOVE ADDRESS USE CASE
// =============================================================================

/// Removes an address from a user's profile.
class RemoveAddressUseCase {
  final UserRepository repository;

  RemoveAddressUseCase({required this.repository});

  Future<Either<Failure, void>> call(String userId, String addressId) async {
    if (userId.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'User ID is required',
        field: 'userId',
      ));
    }

    if (addressId.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'Address ID is required',
        field: 'addressId',
      ));
    }

    return repository.removeAddress(userId, addressId);
  }
}

// =============================================================================
// SET DEFAULT ADDRESS USE CASE
// =============================================================================

/// Sets an address as the default delivery address.
class SetDefaultAddressUseCase {
  final UserRepository repository;

  SetDefaultAddressUseCase({required this.repository});

  Future<Either<Failure, void>> call(String userId, String addressId) async {
    if (userId.trim().isEmpty || addressId.trim().isEmpty) {
      return Left(ValidationFailure(
        message: 'User ID and Address ID are required',
      ));
    }

    return repository.setDefaultAddress(userId, addressId);
  }
}
