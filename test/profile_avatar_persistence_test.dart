import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/core/api/api_client.dart';
import 'package:localbrand/core/auth/auth_service.dart';
import 'package:localbrand/core/auth/token_storage.dart';
import 'package:localbrand/features/settings/controllers/settings_controllers.dart';
import 'package:localbrand/features/settings/data/customer_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingAuthService extends AuthService {
  String? savedAvatar;
  String? savedName;

  _RecordingAuthService()
    : super(apiClient: ApiClient(), tokenStorage: TokenStorage());

  @override
  Future<BackendUser> updateProfile({
    String? name,
    String? phone,
    String? avatarUrl,
  }) async {
    savedName = name;
    savedAvatar = avatarUrl;
    return BackendUser(
      id: 'u-avatar-1',
      email: 'panha@example.com',
      name: name ?? 'Pa Panha',
      phone: phone ?? '',
      avatarUrl: avatarUrl ?? '',
      role: 'customer',
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('CustomerProfileNotifier syncs avatar to backend on save and restores from BackendUser after refresh', () async {
    final fakeAuth = _RecordingAuthService();
    const testAvatar = 'data:image/jpeg;base64,/9j/4AAQSkZJRg==';

    final container = ProviderContainer(
      overrides: [authServiceProvider.overrideWithValue(fakeAuth)],
    );
    addTearDown(container.dispose);

    container
        .read(authStateProvider.notifier)
        .setUser(
          const BackendUser(
            id: 'u-avatar-1',
            email: 'panha@example.com',
            name: 'Pa Panha',
            role: 'customer',
          ),
        );

    await container
        .read(customerProfileProvider.notifier)
        .save(const CustomerProfile(name: 'Pa Panha', avatar: testAvatar));

    expect(fakeAuth.savedAvatar, testAvatar);
    expect(container.read(authStateProvider)?.avatarUrl, testAvatar);

    // Simulate logout + cleared local storage (fresh browser/device) + re-login
    container.read(authStateProvider.notifier).setUser(null);
    SharedPreferences.setMockInitialValues({});

    final freshContainer = ProviderContainer(
      overrides: [authServiceProvider.overrideWithValue(fakeAuth)],
    );
    addTearDown(freshContainer.dispose);

    freshContainer
        .read(authStateProvider.notifier)
        .setUser(
          const BackendUser(
            id: 'u-avatar-1',
            email: 'panha@example.com',
            name: 'Pa Panha',
            avatarUrl: testAvatar,
            role: 'customer',
          ),
        );

    // Trigger provider build & async _load()
    freshContainer.read(customerProfileProvider);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(freshContainer.read(customerProfileProvider).avatar, testAvatar);
  });
}
