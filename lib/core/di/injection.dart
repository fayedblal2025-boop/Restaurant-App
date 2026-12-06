import 'package:get_it/get_it.dart';
import '../network/dio_client.dart';
import '../network/network_info.dart';
import '../services/secure_storage_service.dart';
import '../../shared/cubits/locale_cubit.dart';
import '../../shared/cubits/theme_cubit.dart';

// Auth Feature
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../../features/auth/domain/usecases/send_otp_usecase.dart';
import '../../features/auth/domain/usecases/verify_otp_usecase.dart';
import '../../features/auth/presentation/cubits/auth_cubit.dart';

// Menu Management Feature
import '../../features/restaurant/menu_management/data/datasources/category_remote_datasource.dart';
import '../../features/restaurant/menu_management/data/datasources/menu_remote_datasource.dart';
import '../../features/restaurant/menu_management/data/repositories/category_repository_impl.dart';
import '../../features/restaurant/menu_management/data/repositories/menu_repository_impl.dart';
import '../../features/restaurant/menu_management/domain/repositories/category_repository.dart';
import '../../features/restaurant/menu_management/domain/repositories/menu_repository.dart';
import '../../features/restaurant/menu_management/domain/usecases/category_usecases.dart';
import '../../features/restaurant/menu_management/domain/usecases/menu_usecases.dart';
import '../../features/restaurant/menu_management/presentation/cubits/category_cubit.dart';
import '../../features/restaurant/menu_management/presentation/cubits/menu_cubit.dart';
import '../../features/customer/cart/presentation/cubits/cart_cubit.dart';

// Orders Feature
import '../../features/customer/orders/data/datasources/order_remote_datasource.dart';
import '../../features/customer/orders/data/repositories/order_repository_impl.dart';
import '../../features/customer/orders/domain/repositories/order_repository.dart';
import '../../features/customer/orders/domain/usecases/order_usecases.dart';
import '../../features/customer/orders/presentation/cubits/orders_cubit.dart';

// Admin Feature
import '../../features/admin/presentation/cubits/admin_cubit.dart';

// Phase 2 & 3 Features
import '../../features/customer/payment/presentation/cubits/wallet_cubit.dart';
import '../../features/customer/loyalty/presentation/cubits/loyalty_cubit.dart';
import '../../features/customer/notifications/presentation/cubits/notifications_cubit.dart';
import '../../features/restaurant/promotions/presentation/cubits/promotions_cubit.dart';
import '../../features/restaurant/reports/presentation/cubits/reports_cubit.dart';
import '../../features/customer/reviews/presentation/cubits/reviews_cubit.dart';

final getIt = GetIt.instance;

/// إعداد حقن الاعتماديات
Future<void> configureDependencies() async {
  // ─── Core Services ───
  getIt.registerLazySingleton<DioClient>(() => DioClient());
  getIt.registerLazySingleton<NetworkInfo>(() => NetworkInfo());
  getIt.registerLazySingleton<SecureStorageService>(
    () => SecureStorageService(),
  );

  // ─── Shared Cubits ───
  getIt.registerLazySingleton<LocaleCubit>(() => LocaleCubit());
  getIt.registerLazySingleton<ThemeCubit>(() => ThemeCubit());
  getIt.registerLazySingleton<CartCubit>(() => CartCubit());

  // ─── Auth Feature ───
  // Data Sources
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(),
  );

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: getIt<AuthRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  // Use Cases
  getIt.registerLazySingleton(() => LoginUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => RegisterUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => LogoutUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton(
    () => GetCurrentUserUseCase(getIt<AuthRepository>()),
  );
  getIt.registerLazySingleton(() => SendOtpUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => VerifyOtpUseCase(getIt<AuthRepository>()));

  // Cubits
  getIt.registerFactory(
    () => AuthCubit(
      loginUseCase: getIt<LoginUseCase>(),
      registerUseCase: getIt<RegisterUseCase>(),
      logoutUseCase: getIt<LogoutUseCase>(),
      getCurrentUserUseCase: getIt<GetCurrentUserUseCase>(),
      sendOtpUseCase: getIt<SendOtpUseCase>(),
      verifyOtpUseCase: getIt<VerifyOtpUseCase>(),
    ),
  );

  // ─── Menu Management Feature ───
  // Data Sources
  getIt.registerLazySingleton<CategoryRemoteDataSource>(
    () => CategoryRemoteDataSourceImpl(),
  );
  getIt.registerLazySingleton<MenuRemoteDataSource>(
    () => MenuRemoteDataSourceImpl(),
  );

  // Repositories
  getIt.registerLazySingleton<CategoryRepository>(
    () => CategoryRepositoryImpl(
      remoteDataSource: getIt<CategoryRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<MenuRepository>(
    () => MenuRepositoryImpl(
      remoteDataSource: getIt<MenuRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  // Use Cases
  getIt.registerLazySingleton(() => GetCategoriesUseCase(getIt<CategoryRepository>()));
  getIt.registerLazySingleton(() => AddCategoryUseCase(getIt<CategoryRepository>()));
  getIt.registerLazySingleton(() => UpdateCategoryUseCase(getIt<CategoryRepository>()));
  getIt.registerLazySingleton(() => DeleteCategoryUseCase(getIt<CategoryRepository>()));

  getIt.registerLazySingleton(() => GetMenuItemsUseCase(getIt<MenuRepository>()));
  getIt.registerLazySingleton(() => AddMenuItemUseCase(getIt<MenuRepository>()));
  getIt.registerLazySingleton(() => UpdateMenuItemUseCase(getIt<MenuRepository>()));
  getIt.registerLazySingleton(() => DeleteMenuItemUseCase(getIt<MenuRepository>()));
  getIt.registerLazySingleton(
    () => ToggleItemAvailabilityUseCase(getIt<MenuRepository>()),
  );

  // Cubits
  getIt.registerFactory(
    () => CategoryCubit(
      getCategoriesUseCase: getIt<GetCategoriesUseCase>(),
      addCategoryUseCase: getIt<AddCategoryUseCase>(),
      updateCategoryUseCase: getIt<UpdateCategoryUseCase>(),
      deleteCategoryUseCase: getIt<DeleteCategoryUseCase>(),
    ),
  );
  getIt.registerFactory(
    () => MenuCubit(
      getMenuItemsUseCase: getIt<GetMenuItemsUseCase>(),
      addMenuItemUseCase: getIt<AddMenuItemUseCase>(),
      updateMenuItemUseCase: getIt<UpdateMenuItemUseCase>(),
      deleteMenuItemUseCase: getIt<DeleteMenuItemUseCase>(),
      toggleItemAvailabilityUseCase: getIt<ToggleItemAvailabilityUseCase>(),
    ),
  );

  // ─── Orders Feature ───
  getIt.registerLazySingleton<OrderRemoteDataSource>(
    () => OrderRemoteDataSourceImpl(),
  );
  getIt.registerLazySingleton<OrderRepository>(
    () => OrderRepositoryImpl(
      remoteDataSource: getIt<OrderRemoteDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton(() => GetOrdersUseCase(getIt<OrderRepository>()));
  getIt.registerLazySingleton(() => CreateOrderUseCase(getIt<OrderRepository>()));
  getIt.registerLazySingleton(() => UpdateOrderStatusUseCase(getIt<OrderRepository>()));
  getIt.registerLazySingleton(() => StreamOrdersUseCase(getIt<OrderRepository>()));

  getIt.registerFactory(
    () => OrdersCubit(
      getOrdersUseCase: getIt<GetOrdersUseCase>(),
      createOrderUseCase: getIt<CreateOrderUseCase>(),
      updateOrderStatusUseCase: getIt<UpdateOrderStatusUseCase>(),
      streamOrdersUseCase: getIt<StreamOrdersUseCase>(),
    ),
  );

  // ─── Admin Feature ───
  getIt.registerFactory(
    () => AdminCubit(),
  );

  // ─── Phase 2 & 3 Features ───
  getIt.registerLazySingleton<WalletCubit>(() => WalletCubit());
  getIt.registerLazySingleton<LoyaltyCubit>(() => LoyaltyCubit());
  getIt.registerLazySingleton<NotificationsCubit>(() => NotificationsCubit());
  getIt.registerLazySingleton<PromotionsCubit>(() => PromotionsCubit());
  getIt.registerLazySingleton<ReportsCubit>(() => ReportsCubit());
  getIt.registerLazySingleton<ReviewsCubit>(() => ReviewsCubit());
}
