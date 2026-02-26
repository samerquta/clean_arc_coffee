/// CoffeeShop Data Model
///
/// This model handles JSON serialization/deserialization for the CoffeeShop entity.
///
/// **Data Model Pattern in Clean Architecture:**
///
/// Data models serve as a mapping layer between external data formats (JSON, database)
/// and domain entities. This separation provides several benefits:
///
/// 1. **Isolation**: Domain entities remain pure and framework-agnostic
/// 2. **Flexibility**: API response format can change without affecting business logic
/// 3. **Validation**: Models can validate and sanitize external data before conversion
/// 4. **Serialization**: JSON logic is contained in one place, not scattered
///
/// **Data Flow:**
/// ```
/// API Response (JSON)
///       ↓
/// CoffeeShopModel.fromJson()
///       ↓
/// CoffeeShopModel instance
///       ↓
/// model.toEntity()
///       ↓
/// CoffeeShop (domain entity) → Used by Use Cases and BLoCs
/// ```
///
/// **Reverse Flow (for API requests):**
/// ```
/// CoffeeShop (domain entity)
///       ↓
/// CoffeeShopModel.fromEntity()
///       ↓
/// model.toJson()
///       ↓
/// JSON for API request
/// ```
library;

import '../../domain/entities/coffee_shop.dart';

/// Data model for CoffeeShop that handles JSON serialization.
///
/// This class extends the domain entity to inherit all properties,
/// while adding serialization capabilities.
class CoffeeShopModel extends CoffeeShop {
  const CoffeeShopModel({
    required super.id,
    required super.name,
    required super.imageUrl,
    required super.rating,
    required super.deliveryTime,
    required super.latitude,
    required super.longitude,
  });

  /// Creates a [CoffeeShopModel] from a JSON map.
  ///
  /// Handles null safety and provides defaults where appropriate.
  /// API response keys are mapped to entity properties.
  ///
  /// **Example JSON:**
  /// ```json
  /// {
  ///   "id": "shop_123",
  ///   "name": "Coffee House",
  ///   "image_url": "https://example.com/image.jpg",
  ///   "rating": 4.5,
  ///   "delivery_time_minutes": 30,
  ///   "location": {
  ///     "latitude": 24.7136,
  ///     "longitude": 46.6753
  ///   }
  /// }
  /// ```
  factory CoffeeShopModel.fromJson(Map<String, dynamic> json) {
    // Handle nested location object
    final location = json['location'] as Map<String, dynamic>?;

    return CoffeeShopModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unknown Shop',
      imageUrl: json['image_url'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      deliveryTime: Duration(
        minutes: json['delivery_time_minutes'] as int? ?? 0,
      ),
      latitude: (location?['latitude'] as num?)?.toDouble() ??
          (json['latitude'] as num?)?.toDouble() ??
          0.0,
      longitude: (location?['longitude'] as num?)?.toDouble() ??
          (json['longitude'] as num?)?.toDouble() ??
          0.0,
    );
  }

  /// Creates a [CoffeeShopModel] from a domain entity.
  ///
  /// Used when converting domain entities back to models for serialization.
  factory CoffeeShopModel.fromEntity(CoffeeShop entity) {
    return CoffeeShopModel(
      id: entity.id,
      name: entity.name,
      imageUrl: entity.imageUrl,
      rating: entity.rating,
      deliveryTime: entity.deliveryTime,
      latitude: entity.latitude,
      longitude: entity.longitude,
    );
  }

  /// Converts this model to a JSON map.
  ///
  /// Uses snake_case keys to match typical API conventions.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image_url': imageUrl,
      'rating': rating,
      'delivery_time_minutes': deliveryTime.inMinutes,
      'location': {
        'latitude': latitude,
        'longitude': longitude,
      },
    };
  }

  /// Converts this model to a domain entity.
  ///
  /// Since CoffeeShopModel extends CoffeeShop, this creates a pure
  /// domain entity without any data layer dependencies.
  CoffeeShop toEntity() {
    return CoffeeShop(
      id: id,
      name: name,
      imageUrl: imageUrl,
      rating: rating,
      deliveryTime: deliveryTime,
      latitude: latitude,
      longitude: longitude,
    );
  }

  /// Creates a list of models from a JSON array.
  static List<CoffeeShopModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((json) => CoffeeShopModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Converts a list of models to domain entities.
  static List<CoffeeShop> toEntityList(List<CoffeeShopModel> models) {
    return models.map((model) => model.toEntity()).toList();
  }
}
