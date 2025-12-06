import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'routes/app_routes.dart';
import 'services/eye_guard_controller.dart';
import 'services/settings_service.dart';
import 'services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize services
  final settingsService = SettingsService();
  final storageService = StorageService();
  final eyeGuardController = EyeGuardController();

  await settingsService.initialize();
  await storageService.initialize();
  await eyeGuardController.initialize();

  runApp(
    BlinkLockApp(
      settingsService: settingsService,
      storageService: storageService,
      eyeGuardController: eyeGuardController,
    ),
  );
}

class BlinkLockApp extends StatelessWidget {
  final SettingsService settingsService;
  final StorageService storageService;
  final EyeGuardController eyeGuardController;

  const BlinkLockApp({
    super.key,
    required this.settingsService,
    required this.storageService,
    required this.eyeGuardController,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settingsService),
        ChangeNotifierProvider.value(value: eyeGuardController),
        Provider.value(value: storageService),
      ],
      child: Consumer<SettingsService>(
        builder: (context, settings, child) {
          return MaterialApp(
            title: 'BlinkLock',
            debugShowCheckedModeBanner: false,

            // Theme Configuration
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settings.themeMode.themeMode,

            // Route Configuration
            initialRoute: settings.onboardingComplete
                ? AppRoutes.home
                : AppRoutes.onboarding,
            onGenerateRoute: AppRouter.generateRoute,

            // Builder for system UI overlay style
            builder: (context, child) {
              final isDark = Theme.of(context).brightness == Brightness.dark;

              SystemChrome.setSystemUIOverlayStyle(
                SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: isDark
                      ? Brightness.light
                      : Brightness.dark,
                  systemNavigationBarColor: isDark
                      ? const Color(0xFF0F172A)
                      : const Color(0xFFF8FAFC),
                  systemNavigationBarIconBrightness: isDark
                      ? Brightness.light
                      : Brightness.dark,
                ),
              );

              return child!;
            },
          );
        },
      ),
    );
  }
}
