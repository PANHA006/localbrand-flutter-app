import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers/app_providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';

class LocalbrandApp extends ConsumerStatefulWidget {
  final bool showSplash;

  const LocalbrandApp({super.key, this.showSplash = false});

  @override
  ConsumerState<LocalbrandApp> createState() => _LocalbrandAppState();
}

class _LocalbrandAppState extends ConsumerState<LocalbrandApp> {
  late bool _showingSplash = widget.showSplash;

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'localbrand — Considered pieces for the everyday',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) {
        if (_showingSplash) {
          return SplashScreen(
            onCompleted: () {
              if (!mounted) return;
              setState(() => _showingSplash = false);
            },
          );
        }
        return child ?? const SizedBox.shrink();
      },
    );
  }
}
