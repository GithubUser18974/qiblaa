import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qibla/core/router/app_router.dart';
import 'package:qibla/core/theme/app_theme.dart';
import 'package:qibla/providers/notification_provider.dart';
import 'package:qibla/providers/settings_provider.dart'; // Added this import

class QiblaApp extends ConsumerStatefulWidget {
  const QiblaApp({super.key});

  @override
  ConsumerState<QiblaApp> createState() => _QiblaAppState();
}

class _QiblaAppState extends ConsumerState<QiblaApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh DND status when returning to the app
      ref.read(settingsProvider.notifier).refreshDndPermission();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Activate notification scheduler
    ref.watch(notificationSchedulerProvider);
    final router = ref.watch(routerProvider);
    final settings = ref.watch(settingsProvider);

    ThemeData activeTheme;
    switch (settings.themeMode) {
      case 'light':
        activeTheme = AppTheme.lightTheme;
        break;
      case 'emerald':
        activeTheme = AppTheme.emeraldTheme;
        break;
      case 'ocean':
        activeTheme = AppTheme.oceanTheme;
        break;
      case 'desert':
        activeTheme = AppTheme.desertTheme;
        break;
      case 'amethyst':
        activeTheme = AppTheme.amethystTheme;
        break;
      case 'crimson':
        activeTheme = AppTheme.crimsonTheme;
        break;
      case 'system':
        final brightness = View.of(context).platformDispatcher.platformBrightness;
        activeTheme = brightness == Brightness.light ? AppTheme.lightTheme : AppTheme.darkTheme;
        break;
      case 'dark':
      default:
        activeTheme = AppTheme.darkTheme;
        break;
    }

    return MaterialApp.router(
      title: 'Qibla',
      debugShowCheckedModeBanner: false,
      theme: activeTheme,
      routerConfig: router,
    );
  }
}
