// TODO: Define data models (DTOs) for API responses
// This file should include:
// - JSON serialization/deserialization
// - toEntity() method to convert to domain entity
// - fromJson() factory constructor

import 'package:equatable/equatable.dart';

class SampleModel extends Equatable {
  final int id;
  final String name;
  final String? description;

  const SampleModel({
    required this.id,
    required this.name,
    this.description,
  });

  factory SampleModel.fromJson(Map<String, dynamic> json) {
    return SampleModel(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
    };
  }

  // TODO: Add toEntity() method
  // SampleEntity toEntity() => SampleEntity(id: id, name: name);

  @override
  List<Object?> get props => [id, name, description];
}
