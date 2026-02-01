import 'package:get_it/get_it.dart';
import 'package:field_ops/src/core/database/app_database.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:field_ops/src/core/connectivity/connectivity_service.dart';
import 'package:field_ops/src/core/sync/sync_repository.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {

  getIt.registerLazySingleton<AppDatabase>(() => AppDatabase());
  

  getIt.registerLazySingleton<SyncRepository>(() => SyncRepository(
    database: getIt<AppDatabase>(),
    connectivity: getIt<ConnectivityCubit>(),
    supabase: Supabase.instance.client,
  ));
  

  getIt.registerLazySingleton<ConnectivityCubit>(() => ConnectivityCubit());
}
