/// CoffeeShop Entity
///
/// This entity represents a coffee shop in the domain layer.
///
/// **OOP Principles Used:**
/// - **Encapsulation**: All fields are final and private to the class, exposed only through
///   the constructor and immutable references. This ensures data integrity.
/// - **Immutability**: Using final fields makes instances immutable, preventing unintended
///   side effects and making the class thread-safe.
/// - **Value Equality**: Extends Equatable to compare objects by their values rather than
///   identity (reference), which is essential for state management and testing.
/// - **Factory Pattern**: The copyWith method provides a way to create modified copies
///   without mutating the original instance.
///
/// **Usage Example:**
/// ```dart
/// final shop = CoffeeShop(
///   id: '1',
///   name: 'Starbucks',
///   imageUrl: 'https://example.com/image.jpg',
///   rating: 4.5,
///   deliveryTime: Duration(minutes: 30),
///   latitude: 24.7136,
///   longitude: 46.6753,
/// );
///
/// // Create a modified copy
/// final updatedShop = shop.copyWith(rating: 4.8);
/// ```
library;

import 'package:equatable/equatable.dart';

class CoffeeShop extends Equatable {
  /// Unique identifier for the coffee shop
  final String id;

  /// Display name of the coffee shop
  final String name;

  /// URL to the shop's image
  final String imageUrl;

  /// Average rating (0.0 to 5.0)
  final double rating;

  /// Estimated delivery time
  final Duration deliveryTime;

  /// Geographic latitude coordinate
  final double latitude;

  /// Geographic longitude coordinate
  final double longitude;

  /// Creates a new [CoffeeShop] instance.
  ///
  /// All parameters are required to ensure complete data integrity.
  const CoffeeShop({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.rating,
    required this.deliveryTime,
    required this.latitude,
    required this.longitude,
  });

  /// Creates a copy of this [CoffeeShop] with the given fields replaced.
  ///
  /// This method supports the **immutability pattern** by allowing modifications
  /// without changing the original instance.
  CoffeeShop copyWith({
    String? id,
    String? name,
    String? imageUrl,
    double? rating,
    Duration? deliveryTime,
    double? latitude,
    double? longitude,
  }) {
    return CoffeeShop(
      id: id ?? this.id,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      deliveryTime: deliveryTime ?? this.deliveryTime,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  /// Returns a formatted location string
  String get formattedLocation => '($latitude, $longitude)';

  /// Returns the delivery time in minutes
  int get deliveryTimeMinutes => deliveryTime.inMinutes;

  @override
  List<Object?> get props => [
        id,
        name,
        imageUrl,
        rating,
        deliveryTime,
        latitude,
        longitude,
      ];

  @override
  String toString() {
    return 'CoffeeShop(id: $id, name: $name, rating: $rating)';
  }
}
