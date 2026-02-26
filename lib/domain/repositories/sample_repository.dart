// TODO: Define repository interface (contract)
// This file should include:
// - Abstract repository methods
// - Return types using Either for error handling

import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';

abstract class SampleRepository {
  // TODO: Define repository methods
  Future<Either<Failure, dynamic>> getData();
}
