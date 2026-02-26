// TODO: Implement BLoC for state management
// This file should include:
// - Events and States
// - Business logic handling
// - Use case integration

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

// Events
abstract class SampleEvent extends Equatable {
  const SampleEvent();

  @override
  List<Object> get props => [];
}

class FetchDataEvent extends SampleEvent {}

// States
abstract class SampleState extends Equatable {
  const SampleState();

  @override
  List<Object> get props => [];
}

class SampleInitial extends SampleState {}

class SampleLoading extends SampleState {}

class SampleLoaded extends SampleState {
  final dynamic data;

  const SampleLoaded({required this.data});

  @override
  List<Object> get props => [data];
}

class SampleError extends SampleState {
  final String message;

  const SampleError({required this.message});

  @override
  List<Object> get props => [message];
}

// BLoC
class SampleBloc extends Bloc<SampleEvent, SampleState> {
  // TODO: Inject use case
  // final SampleUseCase sampleUseCase;

  SampleBloc() : super(SampleInitial()) {
    on<FetchDataEvent>(_onFetchData);
  }

  Future<void> _onFetchData(
    FetchDataEvent event,
    Emitter<SampleState> emit,
  ) async {
    emit(SampleLoading());

    // TODO: Call use case
    // final result = await sampleUseCase(const NoParams());
    // result.fold(
    //   (failure) => emit(SampleError(message: failure.message)),
    //   (data) => emit(SampleLoaded(data: data)),
    // );
  }
}
