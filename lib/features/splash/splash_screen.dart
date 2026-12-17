import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/health_service.dart';
import '../../core/auth/auth_service.dart';
import '../../core/providers/app_providers.dart';
import 'widgets/splash_brand_hero.dart';
import 'widgets/splash_loading_footer.dart';

/// អេក្រង់ Splash (`localbrand.`) ដែលធ្វើ Render Cold-Start Warmup និង Restore Session។
class SplashScreen extends ConsumerStatefulWidget {
  /// ហៅនៅពេលដំណើរការផ្ទុកចប់ ឬអ្នកប្រើចុច `រំលង →`។
  /// ប្រសិនបើ `null` នឹងបញ្ជូនទៅ `/` ឬ `/auth` តាម `GoRouter`។
  final VoidCallback? onCompleted;

  /// រយៈពេលអប្បបរមាដែលបង្ហាញអេក្រង់ Splash ទោះបី Server ឆ្លើយតបលឿនក៏ដោយ។
  final Duration minDisplayDuration;

  const SplashScreen({
    super.key,
    this.onCompleted,
    this.minDisplayDuration = const Duration(milliseconds: 1600),
  });

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  static const int _maxAttempts = 3;

  Timer? _crawlTimer;
  Timer? _completeTimer;
  DateTime _startedAt = DateTime.now();

  double _progress = 0.08;
  bool _hasError = false;
  bool _finished = false;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startWarmup());
  }

  @override
  void dispose() {
    _disposed = true;
    _crawlTimer?.cancel();
    _completeTimer?.cancel();
    super.dispose();
  }

  void _startCrawlTimer() {
    _crawlTimer?.cancel();
    _crawlTimer = Timer.periodic(const Duration(milliseconds: 120), (_) {
      if (_disposed || !mounted || _hasError || _finished) return;
      setState(() {
        if (_progress < 0.35) {
          _progress = (_progress + 0.035).clamp(0.0, 0.85);
        } else if (_progress < 0.65) {
          _progress = (_progress + 0.02).clamp(0.0, 0.85);
        } else if (_progress < 0.85) {
          _progress = (_progress + 0.008).clamp(0.0, 0.85);
        }
      });
    });
  }

  Future<void> _startWarmup() async {
    if (_disposed || !mounted || _finished) return;
    _startedAt = DateTime.now();
    setState(() {
      _hasError = false;
      _progress = 0.10;
    });
    _startCrawlTimer();

    final healthService = ref.read(healthServiceProvider);
    var reachable = false;

    for (var attempt = 1; attempt <= _maxAttempts; attempt++) {
      if (_disposed || !mounted || _finished) return;
      final health = await healthService.check();
      if (_disposed || !mounted || _finished) return;

      if (health.reachable) {
        reachable = true;
        break;
      }
      if (attempt < _maxAttempts) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    }

    // រង់ចាំការ Restore Session ពី SecureStorage ចប់សិន
    while (!_disposed &&
        mounted &&
        !_finished &&
        ref.read(authStateProvider.notifier).isRestoring) {
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }

    // បើ Server ឆ្លើយតបលឿន សូមរក្សាអេក្រង់ Splash យ៉ាងតិច minDisplayDuration ដើម្បីឱ្យអ្នកប្រើមើលឃើញច្បាស់
    if (reachable && !_disposed && mounted && !_finished) {
      final elapsed = DateTime.now().difference(_startedAt);
      final remaining = widget.minDisplayDuration - elapsed;
      if (remaining > Duration.zero) {
        await Future<void>.delayed(remaining);
      }
    }

    if (_disposed || !mounted || _finished) return;

    _crawlTimer?.cancel();

    if (!reachable) {
      setState(() {
        _hasError = true;
        _progress = _progress.clamp(0.25, 0.85);
      });
      return;
    }

    setState(() {
      _hasError = false;
      _progress = 1.0;
    });

    _completeTimer?.cancel();
    _completeTimer = Timer(const Duration(milliseconds: 280), _finish);
  }

  void _finish() {
    if (_disposed || !mounted || _finished) return;
    if (ref.read(authStateProvider.notifier).isRestoring) return;
    _finished = true;
    _crawlTimer?.cancel();
    _completeTimer?.cancel();

    final callback = widget.onCompleted;
    if (callback != null) {
      callback();
      return;
    }
    final isLoggedIn = ref.read(authStateProvider) != null;
    context.go(isLoggedIn ? '/' : '/auth');
  }

  (String, String) _statusMessages(bool isKm) {
    if (_hasError) {
      return isKm
          ? (
              'មិនអាចភ្ជាប់ទៅ Server បានទេ',
              'Unable to reach Render server. Check internet or retry.',
            )
          : (
              'Unable to reach server',
              'Check your connection and retry or continue.',
            );
    }

    if (_progress >= 1.0) {
      return isKm
          ? ('រួចរាល់! សូមស្វាគមន៍', 'Welcome to localbrand.')
          : ('Ready! Welcome back', 'Welcome to localbrand.');
    }

    final elapsed = DateTime.now().difference(_startedAt).inSeconds;
    if (elapsed >= 4 || _progress >= 0.66) {
      return isKm
          ? (
              'Server កំពុងដំណើរការឡើងវិញ...',
              'Render cold start in progress, please wait...',
            )
          : (
              'Waking up Render server...',
              'Render cold start in progress, please wait...',
            );
    }

    if (_progress >= 0.26) {
      return isKm
          ? (
              'កំពុងរៀបចំកន្ត្រក & KHQR',
              'Syncing cart, vouchers & KHQR wallet...',
            )
          : (
              'Connecting to backend...',
              'Syncing cart, vouchers & KHQR wallet...',
            );
    }

    return isKm
        ? (
            'កំពុងដាស់ Server លើ Render...',
            'Waking up Render backend server...',
          )
        : ('Starting localbrand.', 'Waking up Render backend server...');
  }

  @override
  Widget build(BuildContext context) {
    final isKm = ref.watch(langProvider) == 'km';
    final isRestoring =
        ref.watch(authRestoringProvider) >= 0 &&
        ref.read(authStateProvider.notifier).isRestoring;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final (statusTitle, statusSubtitle) = _statusMessages(isKm);

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF070D19)
          : const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          // --- Subtle Pastel Radial Glows ---
          Positioned(
            top: -80,
            right: -60,
            child: _RadialGlow(
              size: 280,
              color: const Color(0xFF2563EB)
                  .withValues(alpha: isDark ? 0.14 : 0.10),
            ),
          ),
          Positioned(
            top: 220,
            right: -90,
            child: _RadialGlow(
              size: 240,
              color: const Color(0xFFF59E0B)
                  .withValues(alpha: isDark ? 0.10 : 0.08),
            ),
          ),
          Positioned(
            bottom: -70,
            left: -60,
            child: _RadialGlow(
              size: 280,
              color: const Color(0xFF7C3AED)
                  .withValues(alpha: isDark ? 0.14 : 0.08),
            ),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: Column(
                          children: [
                            const Spacer(flex: 3),
                            SplashBrandHero(isKm: isKm, isDark: isDark),
                            const Spacer(flex: 4),
                            SplashLoadingFooter(
                              progress: _progress,
                              statusTitle: statusTitle,
                              statusSubtitle: statusSubtitle,
                              isKm: isKm,
                              isDark: isDark,
                              hasError: _hasError,
                              canSkip: !isRestoring,
                              onSkip: _finish,
                              onRetry: _startWarmup,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RadialGlow extends StatelessWidget {
  final double size;
  final Color color;

  const _RadialGlow({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0.0)],
          ),
        ),
      ),
    );
  }
}
