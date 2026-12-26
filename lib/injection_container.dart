import 'package:expenses_app/core/app_settings.dart';
import 'package:expenses_app/core/config/app_config.dart';
import 'package:expenses_app/data/api/api_client.dart';
import 'package:expenses_app/data/data_sources/local_data_sources/authentication_local_data_source.dart';
import 'package:expenses_app/data/data_sources/local_data_sources/employee_local_data_source.dart';
import 'package:expenses_app/data/data_sources/remotely_data_sources/authentication_remotely_data_source.dart';
import 'package:expenses_app/data/data_sources/remotely_data_sources/employee_remotely_data_source.dart';
import 'package:expenses_app/data/mock/mock_backend_client.dart';
import 'package:expenses_app/data/mock/mock_engine.dart';
import 'package:expenses_app/data/repositories/authentication_repository_impl.dart';
import 'package:expenses_app/data/repositories/employee_repository_impl.dart';
import 'package:expenses_app/domain/repositories/authentication_repository.dart';
import 'package:expenses_app/domain/repositories/receipt_repository.dart';
import 'package:expenses_app/domain/usecases/authentication/get_user_data.dart';
import 'package:expenses_app/domain/usecases/authentication/log_out.dart';
import 'package:expenses_app/domain/usecases/authentication/login_by_email.dart';
import 'package:expenses_app/domain/usecases/authentication/save_user_data.dart';
import 'package:expenses_app/domain/usecases/receipts/add_receipt.dart';
import 'package:expenses_app/domain/usecases/receipts/delete_receipt.dart';
import 'package:expenses_app/domain/usecases/receipts/get_month_data.dart';
import 'package:expenses_app/presenter/blocs/auth/authentication_bloc.dart';
import 'package:expenses_app/presenter/blocs/month/month_bloc.dart';
import 'package:expenses_app/presenter/blocs/upload/upload_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import 'core/network/network_info.dart';

final sl = GetIt.instance;

/// Wires the app. [useMock] defaults to the `USE_MOCK_API` build switch;
/// [mockLatency] lets tests skip the demo delay.
Future<void> init({bool? useMock, Duration? mockLatency, DateTime Function()? clock}) async {
  await sl.reset();
  final mock = useMock ?? AppConfig.useMockApi;

  // Blocs
  sl.registerFactory(() => AuthenticationBloc(sl(), sl(), sl()));
  sl.registerFactory(() => MonthBloc(sl(), sl(), now: clock?.call()));
  sl.registerFactory(() => UploadCubit(sl()));

  // Use cases
  sl.registerLazySingleton(() => LoginByEmail(sl()));
  sl.registerLazySingleton(() => LogOut(sl()));
  sl.registerLazySingleton(() => GetUserData(sl()));
  sl.registerLazySingleton(() => SaveUserData(sl()));
  sl.registerLazySingleton(() => GetMonthData(sl()));
  sl.registerLazySingleton(() => AddReceipt(sl()));
  sl.registerLazySingleton(() => DeleteReceipt(sl()));

  // Core
  sl.registerLazySingleton(() => AppSettings());
  if (mock) {
    sl.registerLazySingleton(() => MockEngine(publicBase: AppConfig.mockImageBase, clock: clock));
    sl.registerLazySingleton<http.Client>(
        () => MockBackendClient(sl(), latency: mockLatency ?? const Duration(milliseconds: 520)));
    sl.registerLazySingleton<NetworkInfo>(() => AlwaysOnline());
  } else {
    sl.registerLazySingleton<http.Client>(() => http.Client());
    sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl());
  }
  sl.registerLazySingleton(() => ApiClient(sl()));

  // Repositories
  sl.registerLazySingleton<AuthenticationRepository>(() => AuthenticationRepositoryImpl(
        networkInfo: sl(),
        employeeLocalDataSource: sl(),
        authenticationRemotelyDataSource: sl(),
        authenticationLocalDataSource: sl(),
      ));
  sl.registerLazySingleton<EmployeeRepository>(() => EmployeeRepositoryImpl(
        employeeLocalDataSource: sl(),
        receiptRemotelyDataSource: sl(),
        networkInfo: sl(),
      ));

  // Data sources
  sl.registerLazySingleton<AuthenticationRemotelyDataSource>(() => AuthenticationRemotelyDataSourceImpl(client: sl()));
  sl.registerLazySingleton<AuthenticationLocalDataSource>(() => AuthenticationLocalDataSourceImpl());
  sl.registerLazySingleton<EmployeeRemotelyDataSource>(() => EmployeeRemotelyDataSourceImpl(client: sl()));
  sl.registerLazySingleton<EmployeeLocalDataSource>(() => EmployeeLocalDataSourceImpl());
}
