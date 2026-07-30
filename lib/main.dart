import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/config/constants.dart';
import 'core/security/app_lock_provider.dart';
import 'core/services/notification_service.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'features/authentication/screens/pin_lock_screen.dart';
import 'features/home/screens/home_dashboard_screen.dart';
import 'providers/journal_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Local Notifications
  await NotificationService.init();

  // Initialize Hive Local Database Storage Service
  final storageService = StorageService();
  await storageService.init();

  runApp(
    ProviderScope(
      overrides: [
        storageServiceProvider.overrideWithValue(storageService),
      ],
      child: const ChronicleApp(),
    ),
  );
}

class ChronicleApp extends ConsumerWidget {
  const ChronicleApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);
    final lockState = ref.watch(appLockProvider);

    Brightness brightness;
    switch (themeState.themeMode) {
      case AppThemeMode.light:
        brightness = Brightness.light;
        break;
      case AppThemeMode.dark:
        brightness = Brightness.dark;
        break;
      case AppThemeMode.system:
        brightness = MediaQuery.platformBrightnessOf(context);
        break;
    }

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.getTheme(
        brightness: brightness,
        accentColor: themeState.accentColor,
      ),
      home: lockState.isLocked ? const PinLockScreen() : const HomeDashboardScreen(),
    );
  }
}
