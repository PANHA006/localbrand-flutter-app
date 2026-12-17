import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/cambodia_data.dart';
import '../../core/auth/auth_service.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/providers/app_providers.dart';
import '../orders/order_repository.dart';
import 'controllers/vouchers_controller.dart';
import 'widgets/settings_profile_card.dart';
import 'widgets/settings_tiles.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final String _search = '';

  bool _matchesSearch(String title, [String? subtitle]) {
    final q = _search.trim().toLowerCase();
    if (q.isEmpty) return true;
    return title.toLowerCase().contains(q) ||
        (subtitle != null && subtitle.toLowerCase().contains(q));
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(langProvider);
    final isKm = lang == 'km';
    final themeMode = ref.watch(themeModeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final province = ref.watch(defaultProvinceProvider);
    final carrier = ref.watch(defaultCarrierProvider);
    final promoAlerts = ref.watch(promoAlertsProvider);
    final orderUpdates = ref.watch(orderUpdatesProvider);
    final smsAlerts = ref.watch(smsAlertsProvider);
    final biometricEnabled = ref.watch(biometricEnabledProvider);
    final currencyMode = ref.watch(currencyModeProvider);
    final profile = ref.watch(customerProfileProvider);
    final user = ref.watch(authStateProvider);
    final ordersCount = ref.watch(myOrdersProvider).value?.length ?? 0;
    final wishlistCount = ref.watch(wishlistProvider).length;
    final vouchersCount = ref.watch(vouchersProvider).length;
    final strings = AppStrings(lang);

    final pageBg = isDark ? const Color(0xFF070D19) : const Color(0xFFF4F7FC);
    final cardBg = isDark ? const Color(0xFF0F1C38) : Colors.white;
    final cardBorder = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFF1F5F9);
    final bluePillBg = isDark
        ? const Color(0xFF1E3A8A).withValues(alpha: 0.45)
        : const Color(0xFFEFF6FF);
    const blueAccent = Color(0xFF2563EB);

    final displayName = profile.name.isNotEmpty
        ? profile.name
        : (user?.displayName ?? (isKm ? 'អតិថិជន localbrand' : 'Alex Lin'));
    final displayEmail =
        user?.email ??
        (isKm ? 'guest@localbrand.com.kh' : 'alex.lin@example.com');
    final initials = displayName.trim().isNotEmpty
        ? displayName.trim()[0].toUpperCase()
        : 'L';

    return Container(
      color: pageBg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Profile Card (Cobalt-to-Violet Gradient)
                SettingsProfileCard(
                  avatar: profile.avatar,
                  initials: initials,
                  displayName: displayName,
                  displayEmail: displayEmail,
                  isLoggedIn: user != null,
                  isKm: isKm,
                  ordersCount: ordersCount,
                  vouchersCount: vouchersCount,
                  wishlistCount: wishlistCount,
                ),
                const SizedBox(height: 20),

                // GROUP 1: ACCOUNT & SHOPPING
                SettingsSectionLabel(
                  isKm ? 'គណនី & ការទិញទំនិញ' : 'ACCOUNT & SHOPPING',
                ),
                SettingsGroupedCard(
                  cardBg: cardBg,
                  borderColor: cardBorder,
                  children: [
                    if (_matchesSearch(
                      isKm ? 'អាសយដ្ឋានដឹកជញ្ជូន' : 'Shipping Addresses',
                      province,
                    ))
                      SettingsTile(
                        icon: Icons.location_on_outlined,
                        iconColor: const Color(0xFF2563EB),
                        iconBg: const Color(0xFFEFF6FF),
                        title: isKm
                            ? 'អាសយដ្ឋានដឹកជញ្ជូន'
                            : 'Shipping Addresses',
                        subtitle:
                            '$province · ${carrier == ShippingCarrier.vet ? 'VET Express' : 'J&T Express'}',
                        onTap: () => context.push('/addresses'),
                      ),
                    if (_matchesSearch(
                      isKm ? 'វិធីទូទាត់ប្រាក់' : 'Payment Methods',
                      'KHQR ABA ACLEDA Visa',
                    ))
                      SettingsTile(
                        icon: Icons.credit_card_outlined,
                        iconColor: const Color(0xFF4F46E5),
                        iconBg: const Color(0xFFEEF2FF),
                        title: isKm ? 'វិធីទូទាត់ប្រាក់' : 'Payment Methods',
                        subtitle: 'KHQR · ABA · ACLEDA · Visa / Cards',
                        onTap: () => context.push('/payment-methods'),
                      ),
                    if (_matchesSearch(
                      isKm
                          ? 'ប្រវត្តិកុម្ម៉ង់ (Orders CRUD)'
                          : 'Orders History (CRUD)',
                    ))
                      SettingsTile(
                        icon: Icons.receipt_long_outlined,
                        iconColor: const Color(0xFF7C3AED),
                        iconBg: const Color(0xFFF5F3FF),
                        title: isKm
                            ? 'ប្រវត្តិកុម្ម៉ង់ (Orders CRUD)'
                            : 'Orders History (CRUD)',
                        subtitle: isKm
                            ? '$ordersCount ការកុម្ម៉ង់'
                            : '$ordersCount orders',
                        onTap: () => context.go('/orders'),
                      ),
                    if (_matchesSearch(
                      isKm ? 'គូប៉ុងបញ្ចុះតម្លៃ (My Vouchers)' : 'My Vouchers',
                      'WELCOME10',
                    ))
                      SettingsTile(
                        icon: Icons.confirmation_num_outlined,
                        iconColor: const Color(0xFFD97706),
                        iconBg: const Color(0xFFFFFBEB),
                        title: isKm
                            ? 'គូប៉ុងបញ្ចុះតម្លៃ (My Vouchers)'
                            : 'My Vouchers',
                        subtitle: isKm
                            ? 'WELCOME10 • ដឹកជញ្ជូនឥតគិតថ្លៃ'
                            : 'WELCOME10 • Free Shipping',
                        trailingWidget: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                isKm
                                    ? '$vouchersCount សន្លឹក'
                                    : '$vouchersCount',
                                style: const TextStyle(
                                  color: Color(0xFF92400E),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.chevron_right,
                              size: 20,
                              color: Color(0xFF94A3B8),
                            ),
                          ],
                        ),
                        onTap: () => context.push('/settings/vouchers'),
                      ),
                  ],
                ),
                const SizedBox(height: 18),

                // GROUP 2: NOTIFICATIONS
                SettingsSectionLabel(isKm ? 'ការជូនដំណឹង' : 'NOTIFICATIONS'),
                SettingsGroupedCard(
                  cardBg: cardBg,
                  borderColor: cardBorder,
                  children: [
                    if (_matchesSearch(
                      isKm
                          ? 'ដំណឹងស្ថានភាពកុម្ម៉ង់'
                          : 'Order & Delivery Alerts',
                    ))
                      SettingsSwitchTile(
                        icon: Icons.notifications_none,
                        iconColor: const Color(0xFFD97706),
                        iconBg: const Color(0xFFFFFBEB),
                        title: isKm
                            ? 'ដំណឹងស្ថានភាពកុម្ម៉ង់'
                            : 'Order & Delivery Alerts',
                        subtitle: isKm
                            ? 'ជូនដំណឹងពេលដឹកជញ្ជូនភ្លាមៗ'
                            : 'Real-time shipping updates',
                        value: orderUpdates,
                        onChanged: (v) =>
                            ref.read(orderUpdatesProvider.notifier).setValue(v),
                      ),
                    if (_matchesSearch(
                      isKm
                          ? 'ប្រូម៉ូសិន & គូប៉ុងពិសេស'
                          : 'Flash Sales & Vouchers',
                    ))
                      SettingsSwitchTile(
                        icon: Icons.local_offer_outlined,
                        iconColor: const Color(0xFFE11D48),
                        iconBg: const Color(0xFFFFF1F2),
                        title: isKm
                            ? 'ប្រូម៉ូសិន & គូប៉ុងពិសេស'
                            : 'Flash Sales & Vouchers',
                        subtitle: isKm
                            ? 'បញ្ចុះតម្លៃផ្តាច់មុខ'
                            : 'Exclusive deals & price drops',
                        value: promoAlerts,
                        onChanged: (v) =>
                            ref.read(promoAlertsProvider.notifier).setValue(v),
                      ),
                    if (_matchesSearch(
                      isKm ? 'ការជូនដំណឹងតាម SMS' : 'SMS Delivery Updates',
                    ))
                      SettingsSwitchTile(
                        icon: Icons.sms_outlined,
                        iconColor: const Color(0xFF0284C7),
                        iconBg: const Color(0xFFF0F9FF),
                        title: isKm
                            ? 'ការជូនដំណឹងតាម SMS'
                            : 'SMS Delivery Updates',
                        subtitle: isKm
                            ? 'លេខកូដទទួលទំនិញតាមសារ'
                            : 'Courier PINs via text message',
                        value: smsAlerts,
                        onChanged: (v) =>
                            ref.read(smsAlertsProvider.notifier).setValue(v),
                      ),
                  ],
                ),
                const SizedBox(height: 18),

                // GROUP 3: SECURITY & PRIVACY
                SettingsSectionLabel(
                  isKm ? 'សុវត្ថិភាព & ឯកជនភាព' : 'SECURITY & PRIVACY',
                ),
                SettingsGroupedCard(
                  cardBg: cardBg,
                  borderColor: cardBorder,
                  children: [
                    if (_matchesSearch(
                      isKm
                          ? 'ពាក្យសម្ងាត់ & សុវត្ថិភាព'
                          : 'Password & Security',
                      '2FA',
                    ))
                      SettingsTile(
                        icon: Icons.verified_user_outlined,
                        iconColor: const Color(0xFF059669),
                        iconBg: const Color(0xFFECFDF5),
                        title: isKm
                            ? 'ពាក្យសម្ងាត់ & សុវត្ថិភាព'
                            : 'Password & Security',
                        subtitle: isKm
                            ? '2FA · គណនីសកម្ម'
                            : '2FA enabled · Active sessions',
                        onTap: () => context.push('/settings/security'),
                      ),
                    if (_matchesSearch(
                      isKm
                          ? 'Face ID / ស្កេនម្រាមដៃ'
                          : 'Face ID / Biometric Login',
                    ))
                      SettingsSwitchTile(
                        icon: Icons.fingerprint,
                        iconColor: const Color(0xFF0D9488),
                        iconBg: const Color(0xFFF0FDFA),
                        title: isKm
                            ? 'Face ID / ស្កេនម្រាមដៃ'
                            : 'Face ID / Biometric Login',
                        subtitle: isKm
                            ? 'ចូលប្រព័ន្ធ និងទូទាត់រហ័ស'
                            : 'Fast sign-in & checkout',
                        value: biometricEnabled,
                        onChanged: (v) => ref
                            .read(biometricEnabledProvider.notifier)
                            .setValue(v),
                      ),
                  ],
                ),
                const SizedBox(height: 18),

                // GROUP 4: APP PREFERENCES
                SettingsSectionLabel(
                  isKm ? 'ការកំណត់កម្មវិធី' : 'APP PREFERENCES',
                ),
                SettingsGroupedCard(
                  cardBg: cardBg,
                  borderColor: cardBorder,
                  children: [
                    if (_matchesSearch(strings.language, 'ខ្មែរ English'))
                      SettingsTile(
                        icon: Icons.translate,
                        iconColor: const Color(0xFF4F46E5),
                        iconBg: const Color(0xFFEEF2FF),
                        title: strings.language,
                        trailingWidget: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: bluePillBg,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                isKm ? 'ខ្មែរ' : 'English',
                                style: const TextStyle(
                                  color: blueAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.chevron_right,
                              size: 20,
                              color: Color(0xFF94A3B8),
                            ),
                          ],
                        ),
                        onTap: () => _openLanguageSheet(context, lang),
                      ),
                    if (_matchesSearch(
                      isKm ? 'រូបិយប័ណ្ណ' : 'Currency',
                      'USD KHR',
                    ))
                      SettingsTile(
                        icon: Icons.monetization_on_outlined,
                        iconColor: const Color(0xFF059669),
                        iconBg: const Color(0xFFECFDF5),
                        title: isKm ? 'រូបិយប័ណ្ណ' : 'Currency',
                        trailingWidget: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: bluePillBg,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                currencyMode == CurrencyDisplayMode.khr
                                    ? 'KHR (៛)'
                                    : 'USD (\$)',
                                style: const TextStyle(
                                  color: blueAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.chevron_right,
                              size: 20,
                              color: Color(0xFF94A3B8),
                            ),
                          ],
                        ),
                        onTap: () =>
                            _openCurrencySheet(context, isKm, currencyMode),
                      ),
                    if (_matchesSearch(strings.darkMode, 'Dark Light'))
                      SettingsSwitchTile(
                        icon: themeMode == ThemeMode.dark
                            ? Icons.dark_mode
                            : Icons.light_mode,
                        iconColor: const Color(0xFF7C3AED),
                        iconBg: const Color(0xFFF5F3FF),
                        title: strings.darkMode,
                        subtitle: themeMode == ThemeMode.dark
                            ? 'Dark'
                            : 'Light',
                        value: themeMode == ThemeMode.dark,
                        onChanged: (_) =>
                            ref.read(themeModeProvider.notifier).toggle(),
                      ),
                    if (_matchesSearch(
                      isKm ? 'សម្អាតទិន្នន័យ Cache' : 'Clear App Cache',
                    ))
                      SettingsTile(
                        icon: Icons.delete_outline,
                        iconColor: const Color(0xFFEA580C),
                        iconBg: const Color(0xFFFFF7ED),
                        title: isKm
                            ? 'សម្អាតទិន្នន័យ Cache'
                            : 'Clear App Cache',
                        trailingWidget: Text(
                          isKm ? 'សម្អាត' : '42.8 MB',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF94A3B8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        onTap: () => _confirmAction(
                          context: context,
                          title: isKm
                              ? 'សម្អាតទិន្នន័យ Cache'
                              : 'Clear App Cache',
                          message: isKm
                              ? 'តើអ្នកប្រាកដថាចង់សម្អាតទិន្នន័យកន្ត្រក និងបញ្ជីចង់បានមែនទេ?'
                              : 'Clear saved bag and wishlist cache?',
                          confirmLabel: isKm ? 'សម្អាត' : 'Clear',
                          onConfirm: () {
                            ref.read(cartProvider.notifier).clear();
                            ref.read(wishlistProvider.notifier).clear();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(strings.clearDataSuccess)),
                            );
                          },
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),

                // GROUP 5: SUPPORT & ABOUT
                SettingsSectionLabel(
                  isKm ? 'ជំនួយ & អំពីហាង' : 'SUPPORT & ABOUT',
                ),
                SettingsGroupedCard(
                  cardBg: cardBg,
                  borderColor: cardBorder,
                  children: [
                    if (_matchesSearch(
                      isKm
                          ? 'មជ្ឈមណ្ឌលជំនួយ & Telegram'
                          : 'Help Center & Live Chat',
                    ))
                      SettingsTile(
                        icon: Icons.support_outlined,
                        iconColor: const Color(0xFF0284C7),
                        iconBg: const Color(0xFFF0F9FF),
                        title: isKm
                            ? 'មជ្ឈមណ្ឌលជំនួយ & Telegram'
                            : 'Help Center & Live Chat',
                        onTap: () {
                          Clipboard.setData(
                            const ClipboardData(text: '@localbrand_kh'),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Copied @localbrand_kh'),
                            ),
                          );
                        },
                      ),
                    if (_matchesSearch(
                      isKm
                          ? 'លក្ខខណ្ឌ & គោលការណ៍ឯកជនភាព'
                          : 'Terms & Privacy Policy',
                    ))
                      SettingsTile(
                        icon: Icons.info_outline,
                        iconColor: const Color(0xFF475569),
                        iconBg: const Color(0xFFF1F5F9),
                        title: isKm
                            ? 'លក្ខខណ្ឌ & គោលការណ៍ឯកជនភាព'
                            : 'Terms & Privacy Policy',
                        trailingWidget: const Text(
                          'v1.0.0',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF94A3B8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        onTap: () {},
                      ),
                  ],
                ),
                const SizedBox(height: 20),

                // Sign Out / Sign In Action
                SizedBox(
                  width: double.infinity,
                  child: user != null
                      ? OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            foregroundColor: Colors.redAccent,
                            backgroundColor: cardBg,
                            side: BorderSide(
                              color: Colors.redAccent.withValues(alpha: 0.25),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () => _confirmAction(
                            context: context,
                            title: isKm ? 'ចាកចេញ' : 'Sign Out',
                            message: isKm ? 'តើអ្នកចង់ចាកចេញពីគណនីមែនទេ?' : 'You will need to sign in again to track orders.',
                            confirmLabel: isKm ? 'ចាកចេញ' : 'Sign Out',
                            onConfirm: () =>
                                ref.read(authStateProvider.notifier).signOut(),
                          ),
                          icon: const Icon(Icons.logout, size: 18),
                          label: Text(
                            isKm ? 'ចាកចេញ' : 'Sign Out',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        )
                      : OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            foregroundColor: blueAccent,
                            backgroundColor: cardBg,
                            side: BorderSide(
                              color: blueAccent.withValues(alpha: 0.25),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () => context.go('/auth'),
                          icon: const Icon(Icons.login, size: 18),
                          label: Text(
                            isKm ? 'ចូលគណនី / ចុះឈ្មោះ' : 'Sign In / Register',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                ),
                const SizedBox(height: 14),
                const Center(
                  child: Text(
                    'localbrand E-Commerce • Secure & Encrypted',
                    style: TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openLanguageSheet(BuildContext context, String currentLang) {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              currentLang == 'km' ? 'ជ្រើសរើសភាសា' : 'Choose Language',
              style: Theme.of(ctx).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            ListTile(
              title: const Text('ភាសាខ្មែរ (Khmer)'),
              trailing: currentLang == 'km'
                  ? const Icon(Icons.check_circle, color: Color(0xFF2563EB))
                  : null,
              onTap: () {
                if (currentLang != 'km') {
                  ref.read(langProvider.notifier).toggle();
                }
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: const Text('English'),
              trailing: currentLang == 'en'
                  ? const Icon(Icons.check_circle, color: Color(0xFF2563EB))
                  : null,
              onTap: () {
                if (currentLang != 'en') {
                  ref.read(langProvider.notifier).toggle();
                }
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmAction({
    required BuildContext context,
    required String title,
    required String message,
    required String confirmLabel,
    required VoidCallback onConfirm,
  }) async {
    await showModalBottomSheet(
      context: context,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(ctx).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(message),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      onConfirm();
                    },
                    child: Text(confirmLabel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openCurrencySheet(
    BuildContext context,
    bool isKm,
    CurrencyDisplayMode current,
  ) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isKm ? 'ជ្រើសរើសរូបិយប័ណ្ណបង្ហាញតម្លៃ' : 'Select Price Currency',
              style: Theme.of(ctx).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFEFF6FF),
                child: Text(
                  '\$',
                  style: TextStyle(
                    color: Color(0xFF2563EB),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              title: const Text(
                'USD (\$)',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                isKm
                    ? 'បង្ហាញតម្លៃជាដុល្លារ (\$128.00)'
                    : 'Show prices in US Dollar (\$128.00)',
              ),
              trailing: current == CurrencyDisplayMode.usd
                  ? const Icon(Icons.check_circle, color: Color(0xFF2563EB))
                  : null,
              onTap: () {
                ref
                    .read(currencyModeProvider.notifier)
                    .setMode(CurrencyDisplayMode.usd);
                Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 6),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFEFF6FF),
                child: Text(
                  '៛',
                  style: TextStyle(
                    color: Color(0xFF2563EB),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              title: const Text(
                'KHR (៛)',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                isKm
                    ? 'បង្ហាញតម្លៃជាប្រាក់រៀល (៛524,800)'
                    : 'Show prices in Khmer Riel (៛524,800)',
              ),
              trailing: current == CurrencyDisplayMode.khr
                  ? const Icon(Icons.check_circle, color: Color(0xFF2563EB))
                  : null,
              onTap: () {
                ref
                    .read(currencyModeProvider.notifier)
                    .setMode(CurrencyDisplayMode.khr);
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }
}
