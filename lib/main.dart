import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/coffee_supply_provider.dart';
import 'screens/auth_screen.dart';
import 'services/device_feature_service.dart';
import 'services/local_storage_service.dart';
import 'services/rest_api_service.dart';
import 'services/secure_token_storage.dart';
import 'theme/app_theme.dart';
import 'widgets/responsive_shell.dart';

void main() {
  runApp(const CoffeeSupplyApp());
}

class CoffeeSupplyApp extends StatelessWidget {
  const CoffeeSupplyApp({
    super.key,
    this.deviceFeatureService,
  });

  final DeviceFeatureService? deviceFeatureService;

  @override
  Widget build(BuildContext context) {
    final apiService = RestApiService();
    final localStorage = LocalStorageService();
    final tokenStorage = SecureTokenStorage();
    final deviceService = deviceFeatureService ?? DeviceFeatureService();

    return MultiProvider(
      providers: [
        Provider<DeviceFeatureService>.value(value: deviceService),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            apiService: apiService,
            tokenStorage: tokenStorage,
            localStorage: localStorage,
          )..initialize(),
        ),
        ChangeNotifierProxyProvider<AuthProvider, CoffeeSupplyProvider>(
          create: (_) => CoffeeSupplyProvider(
            apiService: apiService,
            localStorage: localStorage,
          ),
          update: (_, auth, previous) {
            final supply = previous ??
                CoffeeSupplyProvider(
                  apiService: apiService,
                  localStorage: localStorage,
                );
            supply.initializeForSession(auth.session?.token);
            return supply;
          },
        ),
      ],
      child: MaterialApp(
        title: 'Coffee Supply Platform',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.isInitializing) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (!auth.isAuthenticated) {
      return const AuthScreen();
    }
    return const ResponsiveShell();
  }
}
