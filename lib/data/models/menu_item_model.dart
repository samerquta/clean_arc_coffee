/// MenuItem Data Models
///
/// This module provides data models for all menu item types with JSON serialization.
///
/// **Why Separate Models for Each Type?**
///
/// While the domain layer uses polymorphism (abstract MenuItem with subclasses),
/// the data layer needs concrete models for each type because:
///
/// 1. Each type has different JSON structure for customizations
/// 2. API responses typically include a "type" field to distinguish items
/// 3. Database schemas may differ per type
///
/// **Type Resolution Pattern:**
/// ```dart
/// MenuItem parseMenuItem(Map<String, dynamic> json) {
///   final type = json['type'] as String;
///   switch (type) {
///     case 'coffee': return CoffeeModel.fromJson(json).toEntity();
///     case 'pastry': return PastryModel.fromJson(json).toEntity();
///     case 'sandwich': return SandwichModel.fromJson(json).toEntity();
///     default: throw UnknownMenuItemTypeException(type);
///   }
/// }
/// ```
library;

import '../../domain/entities/menu_item.dart';

// =============================================================================
// COFFEE MODEL
// =============================================================================

/// Data model for Coffee menu items.
///
/// Handles JSON serialization for coffee-specific properties and customizations.
class CoffeeModel extends Coffee {
  const CoffeeModel({
    required super.id,
    required super.name,
    required super.basePrice,
    required super.description,
    required super.imageUrl,
    super.isIced,
    super.defaultShots,
  });

  /// Creates a [CoffeeModel] from a JSON map.
  ///
  /// **Example JSON:**
  /// ```json
  /// {
  ///   "id": "cof_001",
  ///   "name": "Café Latte",
  ///   "base_price": 4.50,
  ///   "description": "Espresso with steamed milk",
  ///   "image_url": "https://example.com/latte.jpg",
  ///   "type": "coffee",
  ///   "is_iced": false,
  ///   "default_shots": 2,
  ///   "available_customizations": {
  ///     "sizes": ["small", "medium", "large"],
  ///     "milk_types": ["whole", "oat", "almond"]
  ///   }
  /// }
  /// ```
  factory CoffeeModel.fromJson(Map<String, dynamic> json) {
    return CoffeeModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unknown Coffee',
      basePrice: (json['base_price'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      isIced: json['is_iced'] as bool? ?? false,
      defaultShots: json['default_shots'] as int? ?? 1,
    );
  }

  /// Creates a [CoffeeModel] from a domain entity.
  factory CoffeeModel.fromEntity(Coffee entity) {
    return CoffeeModel(
      id: entity.id,
      name: entity.name,
      basePrice: entity.basePrice,
      description: entity.description,
      imageUrl: entity.imageUrl,
      isIced: entity.isIced,
      defaultShots: entity.defaultShots,
    );
  }

  /// Converts this model to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'base_price': basePrice,
      'description': description,
      'image_url': imageUrl,
      'type': 'coffee',
      'is_iced': isIced,
      'default_shots': defaultShots,
      'available_customizations': availableCustomizations,
    };
  }

  /// Converts this model to a domain entity.
  Coffee toEntity() {
    return Coffee(
      id: id,
      name: name,
      basePrice: basePrice,
      description: description,
      imageUrl: imageUrl,
      isIced: isIced,
      defaultShots: defaultShots,
    );
  }
}

// =============================================================================
// PASTRY MODEL
// =============================================================================

/// Data model for Pastry menu items.
///
/// Handles JSON serialization for pastry-specific properties.
class PastryModel extends Pastry {
  const PastryModel({
    required super.id,
    required super.name,
    required super.basePrice,
    required super.description,
    required super.imageUrl,
    super.containsGluten,
    super.isVegan,
  });

  /// Creates a [PastryModel] from a JSON map.
  ///
  /// **Example JSON:**
  /// ```json
  /// {
  ///   "id": "pas_001",
  ///   "name": "Chocolate Croissant",
  ///   "base_price": 3.50,
  ///   "description": "Flaky pastry with chocolate filling",
  ///   "image_url": "https://example.com/croissant.jpg",
  ///   "type": "pastry",
  ///   "contains_gluten": true,
  ///   "is_vegan": false
  /// }
  /// ```
  factory PastryModel.fromJson(Map<String, dynamic> json) {
    return PastryModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unknown Pastry',
      basePrice: (json['base_price'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      containsGluten: json['contains_gluten'] as bool? ?? true,
      isVegan: json['is_vegan'] as bool? ?? false,
    );
  }

  /// Creates a [PastryModel] from a domain entity.
  factory PastryModel.fromEntity(Pastry entity) {
    return PastryModel(
      id: entity.id,
      name: entity.name,
      basePrice: entity.basePrice,
      description: entity.description,
      imageUrl: entity.imageUrl,
      containsGluten: entity.containsGluten,
      isVegan: entity.isVegan,
    );
  }

  /// Converts this model to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'base_price': basePrice,
      'description': description,
      'image_url': imageUrl,
      'type': 'pastry',
      'contains_gluten': containsGluten,
      'is_vegan': isVegan,
      'available_customizations': availableCustomizations,
    };
  }

  /// Converts this model to a domain entity.
  Pastry toEntity() {
    return Pastry(
      id: id,
      name: name,
      basePrice: basePrice,
      description: description,
      imageUrl: imageUrl,
      containsGluten: containsGluten,
      isVegan: isVegan,
    );
  }
}

// =============================================================================
// SANDWICH MODEL
// =============================================================================

/// Data model for Sandwich menu items.
///
/// Handles JSON serialization for sandwich-specific properties.
class SandwichModel extends Sandwich {
  const SandwichModel({
    required super.id,
    required super.name,
    required super.basePrice,
    required super.description,
    required super.imageUrl,
    super.isHot,
    super.defaultProtein,
  });

  /// Creates a [SandwichModel] from a JSON map.
  ///
  /// **Example JSON:**
  /// ```json
  /// {
  ///   "id": "san_001",
  ///   "name": "Chicken Panini",
  ///   "base_price": 8.50,
  ///   "description": "Grilled chicken with vegetables",
  ///   "image_url": "https://example.com/panini.jpg",
  ///   "type": "sandwich",
  ///   "is_hot": true,
  ///   "default_protein": "chicken"
  /// }
  /// ```
  factory SandwichModel.fromJson(Map<String, dynamic> json) {
    return SandwichModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unknown Sandwich',
      basePrice: (json['base_price'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      isHot: json['is_hot'] as bool? ?? false,
      defaultProtein: json['default_protein'] as String? ?? 'chicken',
    );
  }

  /// Creates a [SandwichModel] from a domain entity.
  factory SandwichModel.fromEntity(Sandwich entity) {
    return SandwichModel(
      id: entity.id,
      name: entity.name,
      basePrice: entity.basePrice,
      description: entity.description,
      imageUrl: entity.imageUrl,
      isHot: entity.isHot,
      defaultProtein: entity.defaultProtein,
    );
  }

  /// Converts this model to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'base_price': basePrice,
      'description': description,
      'image_url': imageUrl,
      'type': 'sandwich',
      'is_hot': isHot,
      'default_protein': defaultProtein,
      'available_customizations': availableCustomizations,
    };
  }

  /// Converts this model to a domain entity.
  Sandwich toEntity() {
    return Sandwich(
      id: id,
      name: name,
      basePrice: basePrice,
      description: description,
      imageUrl: imageUrl,
      isHot: isHot,
      defaultProtein: defaultProtein,
    );
  }
}

// =============================================================================
// MENU ITEM FACTORY
// =============================================================================

/// Factory class for parsing menu items based on their type.
///
/// This class resolves the correct model type from JSON based on the 'type' field.
class MenuItemModelFactory {
  /// Parses a menu item from JSON, determining the correct type.
  ///
  /// Throws [ArgumentError] if the type is unknown.
  static MenuItem fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? 'coffee';

    switch (type.toLowerCase()) {
      case 'coffee':
        return CoffeeModel.fromJson(json).toEntity();
      case 'pastry':
        return PastryModel.fromJson(json).toEntity();
      case 'sandwich':
        return SandwichModel.fromJson(json).toEntity();
      default:
        throw ArgumentError('Unknown menu item type: $type');
    }
  }

  /// Parses a list of menu items from a JSON array.
  static List<MenuItem> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((json) => fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Converts a domain entity to the appropriate model.
  static Map<String, dynamic> toJson(MenuItem entity) {
    if (entity is Coffee) {
      return CoffeeModel.fromEntity(entity).toJson();
    } else if (entity is Pastry) {
      return PastryModel.fromEntity(entity).toJson();
    } else if (entity is Sandwich) {
      return SandwichModel.fromEntity(entity).toJson();
    } else {
      throw ArgumentError('Unknown menu item type: ${entity.runtimeType}');
    }
  }
}
