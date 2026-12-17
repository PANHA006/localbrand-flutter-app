import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/core/api/api_client.dart';
import 'package:localbrand/core/api/health_service.dart';
import 'package:localbrand/features/splash/splash_screen.dart';
import 'package:localbrand/features/splash/widgets/splash_brand_hero.dart';
import 'package:localbrand/features/splash/widgets/splash_loading_footer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _DelayedHealthService extends HealthService {
  final Completer<ApiHealth> completer;

  _DelayedHealthService(this.completer) : super(ApiClient());

  @override
  Future<ApiHealth> check() => completer.future;
}

class _UnreachableHealthService extends HealthService {
  int calls = 0;

  _UnreachableHealthService() : super(ApiClient());

  @override
  Future<ApiHealth> check() async {
    calls++;
    return const ApiHealth.unreachable();
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'SplashScreen displays brand hero, waits for Render warmup, then completes',
    (tester) async {
      final completer = Completer<ApiHealth>();
      var completed = false;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            healthServiceProvider.overrideWithValue(
              _DelayedHealthService(completer),
            ),
          ],
          child: MaterialApp(
            home: SplashScreen(
              minDisplayDuration: Duration.zero,
              onCompleted: () => completed = true,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(SplashBrandHero), findsOneWidget);
      expect(find.byType(SplashLoadingFooter), findsOneWidget);
      expect(find.text('Khmer Streetwear • ភ្នំពេញ'), findsOneWidget);
      expect(find.text('KHQR Instant'), findsOneWidget);
      expect(find.text('VET & J&T'), findsOneWidget);
      expect(find.text('Blue+ Rewards'), findsOneWidget);
      expect(find.text('Secure Shopping • 256-bit SSL'), findsOneWidget);
      expect(completed, isFalse);

      // Simulate Render cold-start taking ~5 seconds
      await tester.pump(const Duration(seconds: 5));
      expect(completed, isFalse);
      expect(find.textContaining('Server កំពុងដំណើរការឡើងវិញ'), findsOneWidget);

      // Server responds healthy -> reaches 100% and completes
      completer.complete(const ApiHealth(reachable: true, dbConnected: true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(completed, isTrue);
    },
  );

  testWidgets(
    'SplashScreen shows Retry & Continue when Render backend is unreachable',
    (tester) async {
      final unreachable = _UnreachableHealthService();
      var completed = false;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [healthServiceProvider.overrideWithValue(unreachable)],
          child: MaterialApp(
            home: SplashScreen(
              minDisplayDuration: Duration.zero,
              onCompleted: () => completed = true,
            ),
          ),
        ),
      );

      // Advance past 3 retry attempts (2 x 500ms delays)
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();

      expect(unreachable.calls, 3);
      expect(find.text('ព្យាយាមម្តងទៀត'), findsOneWidget);
      expect(find.text('បន្តចូលកម្មវិធី →'), findsOneWidget);
      expect(completed, isFalse);

      await tester.tap(find.text('បន្តចូលកម្មវិធី →'));
      await tester.pump();
      expect(completed, isTrue);
    },
  );
}
