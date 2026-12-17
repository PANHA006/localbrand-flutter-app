import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:localbrand/core/providers/app_providers.dart';
import 'package:localbrand/features/settings/edit_profile_screen.dart';
import 'package:localbrand/features/settings/widgets/profile_avatar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  // 1x1 transparent PNG Base64
  const sampleBase64 =
      'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';

  testWidgets('EditProfileScreen opens photo sheet, updates URL, and saves', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('Settings Home')),
        ),
        GoRoute(path: '/edit', builder: (_, _) => const EditProfileScreen()),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    router.push('/edit');
    await tester.pumpAndSettle();

    expect(find.byType(ProfileAvatar), findsOneWidget);
    expect(find.text('ប្តូររូបភាពប្រវត្តិរូប'), findsOneWidget);
    expect(find.text('ទំនាក់ទំនង និងការផ្ទៀងផ្ទាត់'), findsNothing);

    await tester.tap(find.text('ប្តូររូបភាពប្រវត្តិរូប'));
    await tester.pumpAndSettle();

    expect(find.text('ជ្រើសរើសពីវិចិត្រសាល'), findsOneWidget);
    expect(find.text('ថតរូបថ្មី'), findsOneWidget);
    expect(find.text('បញ្ចូលតំណភ្ជាប់ URL រូបភាព'), findsOneWidget);

    await tester.tap(find.text('បញ្ចូលតំណភ្ជាប់ URL រូបភាព'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).last,
      'https://example.com/avatar.png',
    );
    await tester.tap(find.text('យល់ព្រម'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('រក្សាទុក'));
    await tester.pumpAndSettle();

    expect(
      container.read(customerProfileProvider).avatar,
      'https://example.com/avatar.png',
    );
  });

  testWidgets('ProfileAvatar renders Base64 memory image without error', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ProfileAvatar(
            avatar: sampleBase64,
            initials: 'P',
            size: 68,
            backgroundColor: Color(0xFFEFF6FF),
            textColor: Color(0xFF1D4ED8),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('P'), findsNothing);
  });
}
