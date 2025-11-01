// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/providers/theme_provider.dart';

import 'core/utils/performance_utils.dart';
import 'presentation/screens/splash/splash_screen.dart';

class HighPerformanceScrollBehavior extends MaterialScrollBehavior {
  const HighPerformanceScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const ClampingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    );
  }

  @override
  Widget buildScrollbar(
      BuildContext context, Widget child, ScrollableDetails details) {
    return child;
  }

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  PerformanceUtils.configureImageCache();
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.edgeToEdge,
    overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
  );

  // Set initial system UI colors based on saved theme preference
  await _setInitialSystemUI();

  runApp(const ProviderScope(child: StudentApp()));
}

Future<void> _setInitialSystemUI() async {
  // Load the saved theme mode
  final prefs = await SharedPreferences.getInstance();
  final themeIndex = prefs.getInt('theme_mode');

  ThemeMode themeMode = ThemeMode.system;
  if (themeIndex != null && themeIndex < ThemeMode.values.length) {
    themeMode = ThemeMode.values[themeIndex];
  }

  // Determine if dark mode based on theme mode and system setting
  final platformBrightness =
      WidgetsBinding.instance.platformDispatcher.platformBrightness;
  final isDark = themeMode == ThemeMode.dark ||
      (themeMode == ThemeMode.system && platformBrightness == Brightness.dark);

  final navBarColor =
      isDark ? const Color(0xFF1E1F21) : const Color(0xFFF0F3F8);
  final iconBrightness = isDark ? Brightness.light : Brightness.dark;

  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: iconBrightness,
      statusBarBrightness: iconBrightness == Brightness.light
          ? Brightness.dark
          : Brightness.light,
      systemNavigationBarColor: navBarColor,
      systemNavigationBarIconBrightness: iconBrightness,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );
}

class StudentApp extends ConsumerWidget {
  const StudentApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Student App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      themeAnimationDuration: const Duration(milliseconds: 300),
      themeAnimationCurve: Curves.easeInOut,
      home: const SplashScreen(),
      onGenerateRoute: AppRouter.generateRoute,
      scrollBehavior: const HighPerformanceScrollBehavior(),
      builder: (context, child) {
        // Listen to theme changes and update system UI accordingly
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _updateSystemUIForTheme(context, themeMode);
        });
        return child!;
      },
    );
  }

  void _updateSystemUIForTheme(BuildContext context, ThemeMode themeMode) {
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    final navBarColor =
        isDark ? const Color(0xFF1E1F21) : const Color(0xFFF0F3F8);
    final iconBrightness = isDark ? Brightness.light : Brightness.dark;

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: iconBrightness,
        statusBarBrightness: iconBrightness == Brightness.light
            ? Brightness.dark
            : Brightness.light,
        systemNavigationBarColor: navBarColor,
        systemNavigationBarIconBrightness: iconBrightness,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
    );
  }
}
