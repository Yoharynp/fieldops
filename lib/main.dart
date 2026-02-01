import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:field_ops/src/core/theme/app_theme.dart';
import 'package:field_ops/src/features/inspections/presentation/screens/home_screen.dart';
import 'package:field_ops/src/core/di/service_locator.dart';
import 'package:field_ops/src/core/connectivity/connectivity_service.dart';
import 'package:field_ops/src/features/inspections/presentation/blocs/inspections_cubit.dart';
import 'package:field_ops/src/core/database/app_database.dart';
import 'package:field_ops/src/core/sync/sync_repository.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  

  await Supabase.initialize(
    url: const String.fromEnvironment('urlSupabase'),
    anonKey: const String.fromEnvironment('anonKey'),
  );
  

  await setupServiceLocator();


  getIt<SyncRepository>().startSyncMonitor();
  
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<ConnectivityCubit>()),
        BlocProvider(create: (_) => InspectionsCubit(
          getIt<AppDatabase>(),
        )),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Field Ops',
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
