// TODO: Define domain entity (business object)
// This file should include:
// - Clean business entity without framework dependencies
// - Value equality with Equatable

import 'package:equatable/equatable.dart';

class SampleEntity extends Equatable {
  final int id;
  final String name;

  const SampleEntity({
    required this.id,
    required this.name,
  });

  @override
  List<Object?> get props => [id, name];
}
