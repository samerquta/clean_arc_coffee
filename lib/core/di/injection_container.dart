/// Dependency Injection Container
///
/// This module sets up dependency injection using the GetIt package,
/// following the **Dependency Inversion Principle** (DIP) from SOLID.
///
/// **Why Dependency Injection?**
///
/// 1. **Testability**: By injecting dependencies rather than creating them directly,
///    we can easily swap real implementations with mocks in tests.
///
/// 2. **Loose Coupling**: Classes don't need to know how to create their dependencies.
///    They just declare what they need, and the DI container provides it.
///
/// 3. **Single Source of Truth**: All dependency creation logic is centralized here,
///    making it easy to see the full dependency graph and modify it.
///
/// 4. **Lifecycle Management**: The container manages singleton vs factory instances,
///    ensuring consistent behavior across the app.
///
/// **Registration Types:**
/// - `registerSingleton`: Creates instance immediately, returns same instance always
/// - `registerLazySingleton`: Creates instance on first access, returns same instance always
/// - `registerFactory`: Creates new instance on every access
///
/// **Dependency Graph:**
/// ```
/// External (Dio, Database)
///          ↓
///    Data Sources
///          ↓
///    Repositories
///          ↓
///     Use Cases
///          ↓
///   BLoCs/Cubits
/// ```
library;

import 'package:get_it/get_it.dart';

import '../network/api_client.dart';
import '../database/database_helper.dart';
import '../../data/datasources/remote/coffee_shop_remote_datasource.dart';
import '../../data/datasources/remote/order_remote_datasource.dart';
import '../../data/datasources/local/coffee_shop_local_datasource.dart';
import '../../data/repositories/coffee_shop_repository_impl.dart';
import '../../data/repositories/mock_coffee_shop_repository_impl.dart';
import '../../data/repositories/order_repository_impl.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../domain/repositories/coffee_shop_repository.dart';
import '../../domain/repositories/order_repository.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/usecases/coffee_shop_usecases.dart';
import '../../domain/usecases/order_usecases.dart';
import '../../domain/usecases/user_usecases.dart';
import '../../presentation/blocs/coffee_shop/coffee_shop_bloc.dart';
import '../../presentation/blocs/menu/menu_bloc.dart';
import '../../presentation/blocs/order/order_bloc.dart';
import '../../presentation/cubits/cart/cart_cubit.dart';

/// Global GetIt instance for dependency injection.
///
/// Use this to access registered dependencies anywhere in the app:
/// ```dart
/// final coffeeShopRepository = getIt<CoffeeShopRepository>();
/// ```
final GetIt getIt = GetIt.instance;

/// Sets up all dependencies for the application.
///
/// Call this function in `main()` before `runApp()`:
/// ```dart
/// void main() async {
///   WidgetsFlutterBinding.ensureInitialized();
///   await setupDependencies();
///   runApp(const MyApp());
/// }
/// ```
///
/// The setup order is important:
/// 1. External dependencies (Dio, Database)
/// 2. Data sources (depend on external deps)
/// 3. Repositories (depend on data sources)
/// 4. Use cases (depend on repositories)
/// 5. BLoCs/Cubits (depend on use cases)
Future<void> setupDependencies() async {
  // ===========================================================================
  // EXTERNAL DEPENDENCIES
  // ===========================================================================
  // These are third-party or system-level dependencies that other parts
  // of the app rely on. Registered as singletons since they should be reused.

  // API Client (Singleton - already implements singleton pattern)
  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient.instance,
  );

  // Database Helper (Singleton)
  getIt.registerLazySingleton<DatabaseHelper>(
    () => DatabaseHelper.instance,
  );

  // ===========================================================================
  // DATA SOURCES
  // ===========================================================================
  // Data sources handle communication with external systems (API, database).
  // Registered as lazy singletons - one instance, created on first access.

  // Remote Data Sources
  getIt.registerLazySingleton<CoffeeShopRemoteDataSource>(
    () => CoffeeShopRemoteDataSourceImpl(
      apiClient: getIt<ApiClient>(),
    ),
  );

  getIt.registerLazySingleton<OrderRemoteDataSource>(
    () => OrderRemoteDataSourceImpl(
      apiClient: getIt<ApiClient>(),
    ),
  );

  // Order Tracker (for real-time order updates)
  getIt.registerLazySingleton<OrderTracker>(
    () => OrderTracker(
      apiClient: getIt<ApiClient>(),
    ),
  );

  // Local Data Sources
  getIt.registerLazySingleton<CoffeeShopLocalDataSource>(
    () => CoffeeShopLocalDataSourceImpl(
      cacheValidityDuration: const Duration(hours: 1),
    ),
  );

  // ===========================================================================
  // REPOSITORIES
  // ===========================================================================
  // Repositories coordinate between remote and local data sources.
  // Register abstract interfaces, provide concrete implementations.
  // This is the core of Dependency Inversion - depend on abstractions.

  // CoffeeShop Repository
  // Using MOCK repository for development/testing - returns dummy data
  // To use real API, switch to CoffeeShopRepositoryImpl
  getIt.registerLazySingleton<CoffeeShopRepository>(
    () => MockCoffeeShopRepositoryImpl(
      delayMs: 500, // Simulate network delay
      simulateErrors: false, // Set to true to test error handling
    ),
    // Real implementation (uncomment when API is ready):
    // () => CoffeeShopRepositoryImpl(
    //   remoteDataSource: getIt<CoffeeShopRemoteDataSource>(),
    //   localDataSource: getIt<CoffeeShopLocalDataSource>(),
    // ),
  );

  getIt.registerLazySingleton<OrderRepository>(
    () => OrderRepositoryImpl(
      remoteDataSource: getIt<OrderRemoteDataSource>(),
      orderTracker: getIt<OrderTracker>(),
    ),
  );

  getIt.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(
      apiClient: getIt<ApiClient>(),
    ),
  );

  // ===========================================================================
  // USE CASES
  // ===========================================================================
  // Use cases encapsulate business logic. They are stateless, so registered
  // as lazy singletons - one instance, created on first access.

  // Coffee Shop Use Cases
  getIt.registerLazySingleton<GetCoffeeShopsUseCase>(
    () => GetCoffeeShopsUseCase(
      repository: getIt<CoffeeShopRepository>(),
    ),
  );

  getIt.registerLazySingleton<GetShopByIdUseCase>(
    () => GetShopByIdUseCase(
      repository: getIt<CoffeeShopRepository>(),
    ),
  );

  getIt.registerLazySingleton<GetShopMenuUseCase>(
    () => GetShopMenuUseCase(
      repository: getIt<CoffeeShopRepository>(),
    ),
  );

  getIt.registerLazySingleton<SearchShopsUseCase>(
    () => SearchShopsUseCase(
      repository: getIt<CoffeeShopRepository>(),
    ),
  );

  getIt.registerLazySingleton<GetNearbyShopsUseCase>(
    () => GetNearbyShopsUseCase(
      repository: getIt<CoffeeShopRepository>(),
    ),
  );

  // Order Use Cases
  getIt.registerLazySingleton<PlaceOrderUseCase>(
    () => PlaceOrderUseCase(
      repository: getIt<OrderRepository>(),
    ),
  );

  getIt.registerLazySingleton<GetUserOrdersUseCase>(
    () => GetUserOrdersUseCase(
      repository: getIt<OrderRepository>(),
    ),
  );

  getIt.registerLazySingleton<GetOrderByIdUseCase>(
    () => GetOrderByIdUseCase(
      repository: getIt<OrderRepository>(),
    ),
  );

  getIt.registerLazySingleton<TrackOrderUseCase>(
    () => TrackOrderUseCase(
      repository: getIt<OrderRepository>(),
    ),
  );

  getIt.registerLazySingleton<CancelOrderUseCase>(
    () => CancelOrderUseCase(
      repository: getIt<OrderRepository>(),
    ),
  );

  getIt.registerLazySingleton<GetActiveOrdersUseCase>(
    () => GetActiveOrdersUseCase(
      repository: getIt<OrderRepository>(),
    ),
  );

  getIt.registerLazySingleton<ReorderUseCase>(
    () => ReorderUseCase(
      repository: getIt<OrderRepository>(),
    ),
  );

  // User Use Cases
  getIt.registerLazySingleton<GetUserProfileUseCase>(
    () => GetUserProfileUseCase(
      repository: getIt<UserRepository>(),
    ),
  );

  getIt.registerLazySingleton<UpdateUserProfileUseCase>(
    () => UpdateUserProfileUseCase(
      repository: getIt<UserRepository>(),
    ),
  );

  getIt.registerLazySingleton<AddAddressUseCase>(
    () => AddAddressUseCase(
      repository: getIt<UserRepository>(),
    ),
  );

  getIt.registerLazySingleton<GetAddressesUseCase>(
    () => GetAddressesUseCase(
      repository: getIt<UserRepository>(),
    ),
  );

  getIt.registerLazySingleton<RemoveAddressUseCase>(
    () => RemoveAddressUseCase(
      repository: getIt<UserRepository>(),
    ),
  );

  getIt.registerLazySingleton<SetDefaultAddressUseCase>(
    () => SetDefaultAddressUseCase(
      repository: getIt<UserRepository>(),
    ),
  );

  // ===========================================================================
  // BLOCS / CUBITS
  // ===========================================================================
  // State management classes. Registered as factories because each screen
  // should get its own instance to avoid state leakage between screens.

  // Menu BLoC - Factory: new instance per screen
  getIt.registerFactory<MenuBloc>(
    () => MenuBloc(
      getShopMenuUseCase: getIt<GetShopMenuUseCase>(),
    ),
  );

  // Cart Cubit - Singleton: persists across navigation
  // Cart should maintain state as user navigates through the app
  getIt.registerLazySingleton<CartCubit>(
    () => CartCubit(),
  );

  // Order BLoC - Factory: new instance per screen
  // Handles order placement and real-time tracking
  getIt.registerFactory<OrderBloc>(
    () => OrderBloc(
      placeOrderUseCase: getIt<PlaceOrderUseCase>(),
      trackOrderUseCase: getIt<TrackOrderUseCase>(),
      getUserOrdersUseCase: getIt<GetUserOrdersUseCase>(),
      cancelOrderUseCase: getIt<CancelOrderUseCase>(),
      getOrderByIdUseCase: getIt<GetOrderByIdUseCase>(),
    ),
  );

  // CoffeeShop BLoC - Factory: new instance per screen
  // Handles coffee shop listing on home page
  getIt.registerFactory<CoffeeShopBloc>(
    () => CoffeeShopBloc(
      getCoffeeShopsUseCase: getIt<GetCoffeeShopsUseCase>(),
      searchShopsUseCase: getIt<SearchShopsUseCase>(),
      getNearbyShopsUseCase: getIt<GetNearbyShopsUseCase>(),
    ),
  );

  // TODO: Register additional BLoCs/Cubits as they are created
}

/// Resets all registered dependencies.
///
/// Useful for testing - call this in `setUp()` or `tearDown()`.
Future<void> resetDependencies() async {
  await getIt.reset();
}

/// Checks if dependencies have been set up.
bool get areDependenciesSetUp => getIt.isRegistered<ApiClient>();
