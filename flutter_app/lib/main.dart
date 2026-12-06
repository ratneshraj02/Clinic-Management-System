import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/constants/theme.dart';
import 'core/network/api_client.dart';
import 'core/utils/storage_service.dart';
import 'presentation/routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await StorageService.instance.init();
  ApiClient.instance.init();

  runApp(const ProviderScope(child: ClinicApp()));
}

class ClinicApp extends StatelessWidget {
  const ClinicApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Start at dashboard when a session already exists, otherwise login.
    final initial = StorageService.instance.isLoggedIn
        ? Routes.dashboard
        : Routes.login;

    return MaterialApp.router(
      title: 'Clinic Management',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      routerConfig: AppRoutes.router(initialLocation: initial),
    );
  }
}
