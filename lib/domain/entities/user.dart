/// User Entity with Encapsulation
///
/// This module demonstrates proper encapsulation using private fields and
/// controlled access through getters and validated setters.
///
/// **OOP Principles Used:**
///
/// - **Encapsulation**: Private fields (prefixed with _) hide internal data.
///   Public getters and setters control access and enforce validation rules.
///   This prevents invalid data from entering the system.
///
/// - **Data Validation**: Setters validate input before accepting changes,
///   throwing exceptions for invalid data.
///
/// - **Single Responsibility**: The Address class is separate from User,
///   each handling its own concerns.
///
/// - **Composition**: User "has" addresses through composition rather than
///   inheritance, allowing flexible address management.
///
/// **Note on Mutability:**
/// The User class intentionally uses mutable private fields to demonstrate
/// encapsulation with validated setters. This is a design choice to show
/// how setters can enforce business rules (email validation, phone validation).
/// In production, you might prefer immutable patterns with copyWith methods.
///
/// **Example:**
/// ```dart
/// final user = User(
///   id: '1',
///   name: 'John Doe',
///   email: 'john@example.com',
///   phoneNumber: '+1234567890',
/// );
///
/// // Validation in action
/// try {
///   user.email = 'invalid-email'; // Throws FormatException
/// } catch (e) {
///   print('Invalid email format');
/// }
///
/// // Address management
/// user.addAddress(Address(
///   id: '1',
///   street: '123 Main St',
///   city: 'Coffee City',
///   zipCode: '12345',
///   isDefault: true,
/// ));
/// ```
library;

import 'package:equatable/equatable.dart';

// =============================================================================
// ADDRESS CLASS
// =============================================================================

/// Represents a delivery address.
///
/// **OOP Principles:**
/// - **Immutability**: All fields are final, changes require copyWith.
/// - **Value Equality**: Uses Equatable for proper comparison.
class Address extends Equatable {
  /// Unique identifier for the address
  final String id;

  /// Street address
  final String street;

  /// City name
  final String city;

  /// Postal/ZIP code
  final String zipCode;

  /// Optional apartment/unit number
  final String? apartment;

  /// Optional delivery instructions
  final String? deliveryInstructions;

  /// Whether this is the default address
  final bool isDefault;

  /// Optional label (e.g., "Home", "Work")
  final String? label;

  const Address({
    required this.id,
    required this.street,
    required this.city,
    required this.zipCode,
    this.apartment,
    this.deliveryInstructions,
    this.isDefault = false,
    this.label,
  });

  /// Returns the full formatted address
  String get fullAddress {
    final parts = <String>[street];
    if (apartment != null && apartment!.isNotEmpty) {
      parts.add('Apt $apartment');
    }
    parts.add('$city, $zipCode');
    return parts.join(', ');
  }

  /// Creates a copy with modified fields
  Address copyWith({
    String? id,
    String? street,
    String? city,
    String? zipCode,
    String? apartment,
    String? deliveryInstructions,
    bool? isDefault,
    String? label,
  }) {
    return Address(
      id: id ?? this.id,
      street: street ?? this.street,
      city: city ?? this.city,
      zipCode: zipCode ?? this.zipCode,
      apartment: apartment ?? this.apartment,
      deliveryInstructions: deliveryInstructions ?? this.deliveryInstructions,
      isDefault: isDefault ?? this.isDefault,
      label: label ?? this.label,
    );
  }

  @override
  List<Object?> get props => [
        id,
        street,
        city,
        zipCode,
        apartment,
        deliveryInstructions,
        isDefault,
        label,
      ];

  @override
  String toString() => 'Address($fullAddress)';
}

// =============================================================================
// USER CLASS
// =============================================================================

/// User entity with private fields for proper encapsulation.
///
/// This class demonstrates encapsulation by:
/// 1. Using private fields (prefixed with _) to hide internal state
/// 2. Providing public getters for read access
/// 3. Providing validated setters that enforce business rules
/// 4. Offering methods for complex operations (addAddress, removeAddress)
///
/// **Why Encapsulation Matters:**
/// - Prevents invalid data from entering the system
/// - Allows implementation changes without affecting consumers
/// - Centralizes validation logic
/// - Makes the class easier to test and maintain
class User extends Equatable {
  /// Unique identifier for the user
  final String id;

  /// Display name
  final String name;

  // Private fields with encapsulation
  String _email;
  String _phoneNumber;
  List<Address> _addresses;

  /// Profile image URL (nullable)
  final String? profileImageUrl;

  /// When the user account was created
  final DateTime createdAt;

  /// Creates a new User instance.
  ///
  /// Throws [FormatException] if email format is invalid.
  /// Throws [ArgumentError] if phone number format is invalid.
  User({
    required this.id,
    required this.name,
    required String email,
    required String phoneNumber,
    List<Address>? addresses,
    this.profileImageUrl,
    DateTime? createdAt,
  })  : _email = _validateEmail(email),
        _phoneNumber = _validatePhoneNumber(phoneNumber),
        _addresses = List<Address>.from(addresses ?? []),
        createdAt = createdAt ?? DateTime.now();

  // ===========================================================================
  // EMAIL - Encapsulated with validation
  // ===========================================================================

  /// Gets the user's email address.
  String get email => _email;

  /// Sets the user's email address.
  ///
  /// Throws [FormatException] if the email format is invalid.
  set email(String value) {
    _email = _validateEmail(value);
  }

  /// Validates email format.
  static String _validateEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(email)) {
      throw FormatException('Invalid email format: $email');
    }
    return email.toLowerCase().trim();
  }

  // ===========================================================================
  // PHONE NUMBER - Encapsulated with validation
  // ===========================================================================

  /// Gets the user's phone number.
  String get phoneNumber => _phoneNumber;

  /// Sets the user's phone number.
  ///
  /// Throws [ArgumentError] if the phone number format is invalid.
  set phoneNumber(String value) {
    _phoneNumber = _validatePhoneNumber(value);
  }

  /// Validates phone number format.
  static String _validatePhoneNumber(String phoneNumber) {
    // Remove all non-digit characters except leading +
    final cleaned = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    
    // Basic validation: must have at least 10 digits
    final digitCount = cleaned.replaceAll('+', '').length;
    if (digitCount < 10 || digitCount > 15) {
      throw ArgumentError('Phone number must be between 10 and 15 digits: $phoneNumber');
    }
    return cleaned;
  }

  // ===========================================================================
  // ADDRESSES - Encapsulated with controlled access
  // ===========================================================================

  /// Gets an unmodifiable list of user's addresses.
  ///
  /// Returns a copy to prevent external modification.
  List<Address> get addresses => List<Address>.unmodifiable(_addresses);

  /// Gets the default address, if any.
  Address? get defaultAddress {
    try {
      return _addresses.firstWhere((addr) => addr.isDefault);
    } catch (_) {
      return _addresses.isNotEmpty ? _addresses.first : null;
    }
  }

  /// Adds a new address to the user's address list.
  ///
  /// If [Address.isDefault] is true, all other addresses will have
  /// their default flag set to false.
  ///
  /// Throws [ArgumentError] if an address with the same ID already exists.
  void addAddress(Address address) {
    // Check for duplicate ID
    if (_addresses.any((addr) => addr.id == address.id)) {
      throw ArgumentError('Address with ID ${address.id} already exists');
    }

    // If new address is default, unset default on others
    if (address.isDefault) {
      _addresses = _addresses
          .map((addr) => addr.isDefault ? addr.copyWith(isDefault: false) : addr)
          .toList();
    }

    // If this is the first address, make it default
    if (_addresses.isEmpty && !address.isDefault) {
      address = address.copyWith(isDefault: true);
    }

    _addresses.add(address);
  }

  /// Removes an address by its ID.
  ///
  /// If the removed address was the default, the first remaining address
  /// becomes the new default.
  ///
  /// Returns true if the address was found and removed, false otherwise.
  bool removeAddress(String addressId) {
    final index = _addresses.indexWhere((addr) => addr.id == addressId);
    if (index == -1) return false;

    final wasDefault = _addresses[index].isDefault;
    _addresses.removeAt(index);

    // If we removed the default and there are remaining addresses,
    // set the first one as default
    if (wasDefault && _addresses.isNotEmpty) {
      _addresses[0] = _addresses[0].copyWith(isDefault: true);
    }

    return true;
  }

  /// Updates an existing address.
  ///
  /// If the updated address has [isDefault] set to true, all other
  /// addresses will have their default flag set to false.
  ///
  /// Throws [ArgumentError] if no address with the given ID exists.
  void updateAddress(Address updatedAddress) {
    final index = _addresses.indexWhere((addr) => addr.id == updatedAddress.id);
    if (index == -1) {
      throw ArgumentError('Address with ID ${updatedAddress.id} not found');
    }

    // If updated address is default, unset default on others
    if (updatedAddress.isDefault) {
      _addresses = _addresses
          .map((addr) => addr.isDefault && addr.id != updatedAddress.id
              ? addr.copyWith(isDefault: false)
              : addr)
          .toList();
    }

    _addresses[index] = updatedAddress;
  }

  /// Sets an address as the default.
  ///
  /// Throws [ArgumentError] if no address with the given ID exists.
  void setDefaultAddress(String addressId) {
    final index = _addresses.indexWhere((addr) => addr.id == addressId);
    if (index == -1) {
      throw ArgumentError('Address with ID $addressId not found');
    }

    _addresses = _addresses
        .map((addr) => addr.copyWith(isDefault: addr.id == addressId))
        .toList();
  }

  // ===========================================================================
  // UTILITY METHODS
  // ===========================================================================

  /// Creates a copy of this user with the given fields replaced.
  ///
  /// Note: This creates a new User instance. Private fields (email, phone,
  /// addresses) are copied from the original unless new values are provided.
  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phoneNumber,
    List<Address>? addresses,
    String? profileImageUrl,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? _email,
      phoneNumber: phoneNumber ?? _phoneNumber,
      addresses: addresses ?? List<Address>.from(_addresses),
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Checks if the user has any saved addresses.
  bool get hasAddresses => _addresses.isNotEmpty;

  /// Gets the number of saved addresses.
  int get addressCount => _addresses.length;

  @override
  List<Object?> get props => [
        id,
        name,
        _email,
        _phoneNumber,
        _addresses,
        profileImageUrl,
        createdAt,
      ];

  @override
  String toString() => 'User(id: $id, name: $name, email: $_email)';
}
