/// User Repository Interface
///
/// This abstract class defines the contract for user-related data operations.
/// It follows the **Dependency Inversion Principle (DIP)** from SOLID.
///
/// **The Dependency Inversion Principle States:**
/// 1. High-level modules should not depend on low-level modules.
///    Both should depend on abstractions.
/// 2. Abstractions should not depend on details.
///    Details should depend on abstractions.
///
/// **In Our Architecture:**
/// - **High-level module**: Use cases (e.g., UpdateUserProfileUseCase)
/// - **Abstraction**: This UserRepository interface
/// - **Low-level module**: UserRepositoryImpl (in data layer)
/// - **Details**: HTTP client, database queries, JSON parsing
///
/// ```
///  ┌─────────────────────────────────────────────────────────────┐
///  │                     DOMAIN LAYER                            │
///  │  ┌──────────────────┐    ┌─────────────────────────────┐   │
///  │  │    Use Cases     │───▶│  UserRepository (abstract)  │   │
///  │  └──────────────────┘    └─────────────────────────────┘   │
///  └─────────────────────────────────────────────────────────────┘
///                                       ▲
///                                       │ implements
///  ┌─────────────────────────────────────────────────────────────┐
///  │                      DATA LAYER                             │
///  │  ┌─────────────────────────────────────────────────────┐   │
///  │  │              UserRepositoryImpl                      │   │
///  │  │  ┌───────────────┐    ┌────────────────────┐        │   │
///  │  │  │ RemoteSource  │    │   LocalSource      │        │   │
///  │  │  └───────────────┘    └────────────────────┘        │   │
///  │  └─────────────────────────────────────────────────────┘   │
///  └─────────────────────────────────────────────────────────────┘
/// ```
///
/// **Benefits of This Approach:**
/// - Domain layer has zero dependencies on external frameworks
/// - Easy to test use cases by mocking the repository
/// - Can swap implementations (e.g., Firebase to custom backend)
/// - Clear separation of concerns
library;

import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/user.dart';

/// Abstract repository interface for user operations.
///
/// This interface defines all operations related to user management,
/// profile updates, and address management.
abstract class UserRepository {
  /// Retrieves a user's profile by their ID.
  ///
  /// [userId] - The unique identifier of the user.
  ///
  /// Returns [Right] with the [User] on success.
  /// Returns [Left] with [NotFoundFailure] if user doesn't exist.
  /// Returns [Left] with [AuthFailure] if not authorized to view profile.
  ///
  /// **Implementation Notes:**
  /// - Should cache user profile for offline access
  /// - May need to merge cached data with fresh data
  Future<Either<Failure, User>> getUserProfile(String userId);

  /// Updates a user's profile information.
  ///
  /// [user] - The updated user object with new values.
  ///
  /// Returns [Right] with [void] on successful update.
  /// Returns [Left] with [ValidationFailure] if data is invalid.
  /// Returns [Left] with [ServerFailure] on server errors.
  ///
  /// **Validation Rules:**
  /// - Email must be unique and properly formatted
  /// - Phone number must be valid
  /// - Name cannot be empty
  Future<Either<Failure, void>> updateProfile(User user);

  /// Adds a new address to the user's address list.
  ///
  /// [userId] - The unique identifier of the user.
  /// [address] - The address to add.
  ///
  /// Returns [Right] with [void] on success.
  /// Returns [Left] with [ValidationFailure] if address is invalid.
  /// Returns [Left] with [AuthFailure] if not authorized.
  ///
  /// **Business Rules:**
  /// - If [Address.isDefault] is true, existing default should be unset
  /// - Address limit may apply (e.g., max 5 addresses)
  Future<Either<Failure, void>> addAddress(String userId, Address address);

  /// Updates an existing address.
  ///
  /// [userId] - The unique identifier of the user.
  /// [address] - The updated address object.
  ///
  /// Returns [Right] with [void] on success.
  /// Returns [Left] with [NotFoundFailure] if address doesn't exist.
  /// Returns [Left] with [ValidationFailure] if address is invalid.
  Future<Either<Failure, void>> updateAddress(String userId, Address address);

  /// Removes an address from the user's address list.
  ///
  /// [userId] - The unique identifier of the user.
  /// [addressId] - The unique identifier of the address to remove.
  ///
  /// Returns [Right] with [void] on success.
  /// Returns [Left] with [NotFoundFailure] if address doesn't exist.
  /// Returns [Left] with [ValidationFailure] if trying to remove last address
  ///   or default address without setting new default.
  Future<Either<Failure, void>> removeAddress(String userId, String addressId);

  /// Sets an address as the default delivery address.
  ///
  /// [userId] - The unique identifier of the user.
  /// [addressId] - The unique identifier of the address to set as default.
  ///
  /// Returns [Right] with [void] on success.
  /// Returns [Left] with [NotFoundFailure] if address doesn't exist.
  Future<Either<Failure, void>> setDefaultAddress(
    String userId,
    String addressId,
  );

  /// Retrieves all addresses for a user.
  ///
  /// [userId] - The unique identifier of the user.
  ///
  /// Returns [Right] with list of [Address] objects.
  /// Returns [Left] with a [Failure] on error.
  Future<Either<Failure, List<Address>>> getAddresses(String userId);

  /// Checks if an email is already registered.
  ///
  /// [email] - The email address to check.
  ///
  /// Returns [Right] with [true] if email exists, [false] otherwise.
  /// Returns [Left] with a [Failure] on error.
  Future<Either<Failure, bool>> isEmailRegistered(String email);

  /// Deletes the user's account permanently.
  ///
  /// [userId] - The unique identifier of the user.
  ///
  /// Returns [Right] with [void] on success.
  /// Returns [Left] with [AuthFailure] if not authorized.
  ///
  /// **Warning**: This action is irreversible.
  Future<Either<Failure, void>> deleteAccount(String userId);
}
