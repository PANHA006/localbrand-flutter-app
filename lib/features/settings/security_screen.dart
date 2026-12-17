import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/auth_service.dart';
import '../../core/providers/app_providers.dart';
import '../../core/widgets/sub_page_app_bar.dart';
import 'controllers/security_controller.dart';
import 'data/security_models.dart';
import 'widgets/security_cards.dart';
import 'widgets/security_contact_card.dart';
import 'widgets/security_sheets.dart';

class SecurityScreen extends ConsumerWidget {
  const SecurityScreen({super.key});

  static const Color _royalBlue = Color(0xFF2563EB);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isKm = ref.watch(langProvider) == 'km';
    final state = ref.watch(securityProvider);
    final notifier = ref.read(securityProvider.notifier);
    final score = state.securityScore;
    final theme = Theme.of(context);
    final cardColor = theme.colorScheme.surface;
    final borderColor = theme.colorScheme.outline;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: SubPageAppBar(
        title: isKm ? 'ពាក្យសម្ងាត់ & សុវត្ថិភាព' : 'Password & Security',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.verified_user_outlined,
                color: _royalBlue,
                size: 20,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
        children: [
          // Hero Security Score Banner
          SecurityScoreBanner(
            score: score,
            twoFactorEnabled: state.twoFactorEnabled,
            faceIdEnabled: state.faceIdEnabled,
          ),
          const SizedBox(height: 20),

          // Section 1: 2FA
          _SectionHeader(
            title: 'ការផ្ទៀងផ្ទាត់ ២ ជំហាន (2FA)',
            badgeText: state.twoFactorEnabled ? 'កំពុងបើក' : 'កំពុងបិទ',
            badgeBg: state.twoFactorEnabled
                ? const Color(0xFFDCFCE7)
                : const Color(0xFFE2E8F0),
            badgeFg: state.twoFactorEnabled
                ? const Color(0xFF15803D)
                : const Color(0xFF475569),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    _IconBox(
                      icon: Icons.smartphone_rounded,
                      bg: const Color(0xFFEFF6FF),
                      fg: _royalBlue,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'បើកដំណើរការ 2FA',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            'ទាមទារលេខកូដ OTP ពេលចូលគណនីថ្មី',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: state.twoFactorEnabled,
                      activeThumbColor: _royalBlue,
                      onChanged: notifier.toggleTwoFactor,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _TwoFactorOptionTile(
                  title: 'SMS / Telegram OTP',
                  subtitle: state.otpPhone,
                  recommended: true,
                  selected:
                      state.twoFactorMethod == TwoFactorMethod.smsTelegram,
                  trailingActionLabel: 'សាកល្បង',
                  onTrailingAction: () =>
                      showOtpTestSheet(context, destination: state.otpPhone),
                  onTap: () =>
                      notifier.setTwoFactorMethod(TwoFactorMethod.smsTelegram),
                ),
                const SizedBox(height: 10),
                _TwoFactorOptionTile(
                  title: 'Authenticator App',
                  subtitle: 'Google Authenticator / Authy',
                  selected:
                      state.twoFactorMethod == TwoFactorMethod.authenticator,
                  onTap: () => notifier.setTwoFactorMethod(
                    TwoFactorMethod.authenticator,
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => showRecoveryCodesSheet(
                    context,
                    codes: state.recoveryCodes,
                    onRegenerate: notifier.regenerateRecoveryCodes,
                  ),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      'មើលលេខកូដសង្គ្រោះបន្ទាន់ (Backup Recovery Codes) →',
                      style: TextStyle(
                        color: _royalBlue,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Section 2: Password & Biometrics
          _SectionHeader(
            title: isKm ? 'ពាក្យសម្ងាត់ & ជីវមាត្រ' : 'PASSWORD & BIOMETRICS',
          ),
          const SizedBox(height: 10),
          Material(
            color: cardColor,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: borderColor),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const _IconBox(
                    icon: Icons.key_outlined,
                    bg: Color(0xFFEFF6FF),
                    fg: _royalBlue,
                  ),
                  title: const Text(
                    'ផ្លាស់ប្ដូរពាក្យសម្ងាត់',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                  subtitle: Text(
                    state.lastPasswordUpdatedDays == 0
                        ? 'បានធ្វើបច្ចុប្បន្នភាពថ្ងៃនេះ'
                        : 'បានធ្វើបច្ចុប្បន្នភាព ${state.lastPasswordUpdatedDays} ថ្ងៃមុន',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFF94A3B8),
                  ),
                  onTap: () async {
                    final changed = await showChangePasswordSheet(context);
                    if (changed && context.mounted) {
                      await notifier.markPasswordUpdated();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'បានផ្លាស់ប្ដូរពាក្យសម្ងាត់ដោយជោគជ័យ',
                            ),
                          ),
                        );
                      }
                    }
                  },
                ),
                const Divider(height: 1, indent: 68),
                SwitchListTile(
                  secondary: const _IconBox(
                    icon: Icons.fingerprint_rounded,
                    bg: Color(0xFFEFF6FF),
                    fg: _royalBlue,
                  ),
                  title: const Text(
                    'Face ID / ស្កេនម្រាមដៃ',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                  subtitle: const Text(
                    'ចូលគណនី និងបញ្ជាក់ការទូទាត់រហ័ស',
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                  value: state.faceIdEnabled,
                  activeThumbColor: _royalBlue,
                  onChanged: notifier.toggleFaceId,
                ),
                const Divider(height: 1, indent: 68),
                SwitchListTile(
                  secondary: const _IconBox(
                    icon: Icons.lock_outline_rounded,
                    bg: Color(0xFFEFF6FF),
                    fg: _royalBlue,
                  ),
                  title: const Text(
                    'ផ្ទៀងផ្ទាត់មុនពេលទូទាត់ប្រាក់',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                  subtitle: const Text(
                    'ការពារការប្រើកាត Visa ដោយគ្មានការអនុញ្ញាត',
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                  value: state.checkoutVerificationEnabled,
                  activeThumbColor: _royalBlue,
                  onChanged: notifier.toggleCheckoutVerification,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Section 2.5: Contact & Verification
          const _SectionHeader(title: 'ទំនាក់ទំនង និងការផ្ទៀងផ្ទាត់'),
          const SizedBox(height: 10),
          const SecurityContactVerificationCard(),
          const SizedBox(height: 20),

          // Section 3: Active Sessions
          _SectionHeader(
            title: isKm
                ? 'គណនីសកម្ម & ឧបករណ៍ (ACTIVE SESSIONS)'
                : 'ACTIVE SESSIONS & DEVICES',
            trailingText: isKm
                ? '${state.sessions.length} ឧបករណ៍'
                : '${state.sessions.length} devices',
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                for (var i = 0; i < state.sessions.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 68),
                  _SessionRow(
                    session: state.sessions[i],
                    onSignOut: () =>
                        notifier.signOutSession(state.sessions[i].id),
                  ),
                ],
              ],
            ),
          ),
          if (state.sessions.any((s) => !s.isCurrent)) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor: cardColor,
                  foregroundColor: _royalBlue,
                  side: BorderSide(color: borderColor),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () async {
                  final ok = await showConfirmSecurityActionSheet(
                    context,
                    title: 'ចាកចេញពីឧបករណ៍ផ្សេងទាំងអស់?',
                    message: 'ឧបករណ៍ផ្សេងទៀតទាំងអស់នឹងត្រូវផ្ដាច់ចេញពីគណនីរបស់អ្នកភ្លាមៗ។',
                    confirmLabel: 'ចាកចេញទាំងអស់',
                  );
                  if (ok) {
                    await notifier.signOutAllOtherSessions();
                  }
                },
                child: Text(
                  isKm
                      ? 'ចាកចេញពីឧបករណ៍ផ្សេងទាំងអស់'
                      : 'Sign out of all other devices',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),

          // Section 4: Danger Zone (Delete Account)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFECACA)),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'លុបគណនីជាអចិន្ត្រៃយ៍',
                        style: TextStyle(
                          color: Color(0xFFDC2626),
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'លុបទិន្នន័យ ពិន្ទុ និងប្រវត្តិកុម្ម៉ង់ទាំងអស់',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFFEE2E2),
                    foregroundColor: const Color(0xFFDC2626),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    final ok = await showConfirmSecurityActionSheet(
                      context,
                      title: 'លុបគណនីជាអចិន្ត្រៃយ៍?',
                      message: 'សកម្មភាពនេះមិនអាចត្រឡប់ក្រោយវិញបានទេ។ គណនីរបស់អ្នកនឹងត្រូវចាកចេញភ្លាមៗ។',
                      confirmLabel: 'លុបគណនី',
                      destructive: true,
                    );
                    if (ok && context.mounted) {
                      await ref.read(authStateProvider.notifier).signOut();
                      if (context.mounted) context.go('/auth');
                    }
                  },
                  child: const Text(
                    'លុបគណនី',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? badgeText;
  final Color? badgeBg;
  final Color? badgeFg;
  final String? trailingText;

  const _SectionHeader({
    required this.title,
    this.badgeText,
    this.badgeBg,
    this.badgeFg,
    this.trailingText,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF64748B),
            ),
          ),
        ),
        if (badgeText != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              badgeText!,
              style: TextStyle(
                color: badgeFg,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        if (trailingText != null)
          Text(
            trailingText!,
            style: const TextStyle(
              color: Color(0xFF2563EB),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
      ],
    );
  }
}

class _IconBox extends StatelessWidget {
  final IconData icon;
  final Color bg;
  final Color fg;

  const _IconBox({required this.icon, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: fg, size: 20),
    );
  }
}

class _TwoFactorOptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool recommended;
  final bool selected;
  final String? trailingActionLabel;
  final VoidCallback? onTrailingAction;
  final VoidCallback onTap;

  const _TwoFactorOptionTile({
    required this.title,
    required this.subtitle,
    this.recommended = false,
    required this.selected,
    this.trailingActionLabel,
    this.onTrailingAction,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? (isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFF))
              : (isDark ? const Color(0xFF0B1329) : const Color(0xFFF8FAFC)),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? const Color(0xFF2563EB)
                : theme.colorScheme.outline,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                      if (recommended) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: const Text(
                            'ណែនាំ',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            if (trailingActionLabel != null && onTrailingAction != null) ...[
              TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFFEFF6FF),
                  foregroundColor: const Color(0xFF2563EB),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  minimumSize: const Size(0, 32),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                onPressed: onTrailingAction,
                child: Text(
                  trailingActionLabel!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected
                  ? const Color(0xFF2563EB)
                  : const Color(0xFFCBD5E1),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  final ActiveSession session;
  final VoidCallback onSignOut;

  const _SessionRow({required this.session, required this.onSignOut});

  @override
  Widget build(BuildContext context) {
    final isDesktop = session.deviceType == SessionDeviceType.desktop;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          _IconBox(
            icon: isDesktop
                ? Icons.laptop_mac_rounded
                : Icons.smartphone_rounded,
            bg: session.isCurrent
                ? const Color(0xFF2563EB)
                : const Color(0xFFF1F5F9),
            fg: session.isCurrent ? Colors.white : const Color(0xFF2563EB),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        session.deviceName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    if (session.isCurrent) ...[
                      const SizedBox(width: 6),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFF22C55E),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  session.location,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
                Text(
                  session.lastActiveLabel,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: session.isCurrent
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: session.isCurrent
                        ? const Color(0xFF16A34A)
                        : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          if (session.isCurrent)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'សកម្ម',
                style: TextStyle(
                  color: Color(0xFF15803D),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          else
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF334155),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: const Size(0, 32),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: onSignOut,
              child: const Text(
                'ចាកចេញ',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }
}
