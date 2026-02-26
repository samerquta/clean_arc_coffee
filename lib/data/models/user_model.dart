/// User and Address Data Models
///
/// This module provides data models for User and Address with JSON serialization.
///
/// **Special Handling for User Model:**
///
/// The User domain entity uses private fields with encapsulation for demonstration.
/// However, the data model uses standard public fields for JSON serialization.
/// The toEntity() method creates a properly encapsulated User instance.
///
/// **Nested Object Handling:**
/// ```json
/// {
///   "id": "user_001",
///   "name": "John Doe",
///   "email": "john@example.com",
///   "addresses": [
///     { "id": "addr_001", "street": "123 Main St", ... }
///   ]
/// }
/// ```
library;

import '../../domain/entities/user.dart';

// =============================================================================
// ADDRESS MODEL
// =============================================================================

/// Data model for Address with JSON serialization.
class AddressModel extends Address {
  const AddressModel({
    required super.id,
    required super.street,
    required super.city,
    required super.zipCode,
    super.apartment,
    super.deliveryInstructions,
    super.isDefault,
    super.label,
  });

  /// Creates an [AddressModel] from a JSON map.
  ///
  /// **Example JSON:**
  /// ```json
  /// {
  ///   "id": "addr_001",
  ///   "street": "123 Main Street",
  ///   "city": "Coffee City",
  ///   "zip_code": "12345",
  ///   "apartment": "Apt 4B",
  ///   "delivery_instructions": "Ring doorbell twice",
  ///   "is_default": true,
  ///   "label": "Home"
  /// }
  /// ```
  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] as String? ?? '',
      street: json['street'] as String? ?? '',
      city: json['city'] as String? ?? '',
      zipCode: json['zip_code'] as String? ?? json['zipCode'] as String? ?? '',
      apartment: json['apartment'] as String?,
      deliveryInstructions: json['delivery_instructions'] as String? ??
          json['deliveryInstructions'] as String?,
      isDefault: json['is_default'] as bool? ?? json['isDefault'] as bool? ?? false,
      label: json['label'] as String?,
    );
  }

  /// Creates an [AddressModel] from a domain entity.
  factory AddressModel.fromEntity(Address entity) {
    return AddressModel(
      id: entity.id,
      street: entity.street,
      city: entity.city,
      zipCode: entity.zipCode,
      apartment: entity.apartment,
      deliveryInstructions: entity.deliveryInstructions,
      isDefault: entity.isDefault,
      label: entity.label,
    );
  }

  /// Converts this model to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'street': street,
      'city': city,
      'zip_code': zipCode,
      if (apartment != null) 'apartment': apartment,
      if (deliveryInstructions != null)
        'delivery_instructions': deliveryInstructions,
      'is_default': isDefault,
      if (label != null) 'label': label,
    };
  }

  /// Converts this model to a domain entity.
  Address toEntity() {
    return Address(
      id: id,
      street: street,
      city: city,
      zipCode: zipCode,
      apartment: apartment,
      deliveryInstructions: deliveryInstructions,
      isDefault: isDefault,
      label: label,
    );
  }

  /// Parses a list of addresses from JSON.
  static List<AddressModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((json) => AddressModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Converts a list of models to entities.
  static List<Address> toEntityList(List<AddressModel> models) {
    return models.map((m) => m.toEntity()).toList();
  }
}

// =============================================================================
// USER MODEL
// =============================================================================

/// Data model for User with JSON serialization.
///
/// **Note**: Unlike the domain User entity which uses private fields for
/// encapsulation demonstration, this model uses standard properties for
/// easier JSON handling. The toEntity() method properly constructs the
/// encapsulated User instance.
class UserModel {
  final String id;
  final String name;
  final String email;
  final String phoneNumber;
  final List<AddressModel> addresses;
  final String? profileImageUrl;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.addresses,
    this.profileImageUrl,
    required this.createdAt,
  });

  /// Creates a [UserModel] from a JSON map.
  ///
  /// **Example JSON:**
  /// ```json
  /// {
  ///   "id": "user_001",
  ///   "name": "John Doe",
  ///   "email": "john@example.com",
  ///   "phone_number": "+1234567890",
  ///   "addresses": [
  ///     { "id": "addr_001", "street": "123 Main St", ... }
  ///   ],
  ///   "profile_image_url": "https://example.com/avatar.jpg",
  ///   "created_at": "2024-01-15T10:30:00Z"
  /// }
  /// ```
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phoneNumber: json['phone_number'] as String? ??
          json['phoneNumber'] as String? ??
          '',
      addresses: AddressModel.fromJsonList(
        json['addresses'] as List<dynamic>? ?? [],
      ),
      profileImageUrl: json['profile_image_url'] as String? ??
          json['profileImageUrl'] as String?,
      createdAt: _parseDateTime(json['created_at'] ?? json['createdAt']) ??
          DateTime.now(),
    );
  }

  /// Creates a [UserModel] from a domain entity.
  ///
  /// Accesses the User's encapsulated fields through public getters.
  factory UserModel.fromEntity(User entity) {
    return UserModel(
      id: entity.id,
      name: entity.name,
      email: entity.email,
      phoneNumber: entity.phoneNumber,
      addresses: entity.addresses
          .map((addr) => AddressModel.fromEntity(addr))
          .toList(),
      profileImageUrl: entity.profileImageUrl,
      createdAt: entity.createdAt,
    );
  }

  /// Converts this model to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone_number': phoneNumber,
      'addresses': addresses.map((a) => a.toJson()).toList(),
      if (profileImageUrl != null) 'profile_image_url': profileImageUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Converts this model to a domain entity.
  ///
  /// Creates a properly encapsulated User instance with validation.
  User toEntity() {
    return User(
      id: id,
      name: name,
      email: email,
      phoneNumber: phoneNumber,
      addresses: AddressModel.toEntityList(addresses),
      profileImageUrl: profileImageUrl,
      createdAt: createdAt,
    );
  }

  /// Creates a copy with modified fields.
  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phoneNumber,
    List<AddressModel>? addresses,
    String? profileImageUrl,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      addresses: addresses ?? this.addresses,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'UserModel(id: $id, name: $name, email: $email)';
}

// =============================================================================
// HELPER FUNCTIONS
// =============================================================================

/// Parses a DateTime from various formats.
DateTime? _parseDateTime(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is String) {
    return DateTime.tryParse(value);
  }
  if (value is int) {
    return DateTime.fromMillisecondsSinceEpoch(value);
  }
  return null;
}
