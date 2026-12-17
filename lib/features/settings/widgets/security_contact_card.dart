import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/auth_service.dart';
import '../../../core/providers/app_providers.dart';
import 'profile_form_widgets.dart';

/// កាតទំនាក់ទំនង និងការផ្ទៀងផ្ទាត់អ៊ីមែល/លេខទូរស័ព្ទក្នុងទំព័រសុវត្ថិភាព។
class SecurityContactVerificationCard extends ConsumerStatefulWidget {
  const SecurityContactVerificationCard({super.key});

  @override
  ConsumerState<SecurityContactVerificationCard> createState() =>
      _SecurityContactVerificationCardState();
}

class _SecurityContactVerificationCardState
    extends ConsumerState<SecurityContactVerificationCard> {
  static const Color _royalBlue = Color(0xFF2563EB);
  static const Color _surfaceBg = Color(0xFFF8FAFC);

  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;

  String _verifiedEmail = '';
  String _verifiedPhone = '';

  @override
  void initState() {
    super.initState();
    final profile = ref.read(customerProfileProvider);
    final user = ref.read(authStateProvider);
    final email = profile.email.isNotEmpty
        ? profile.email
        : (user?.email ?? '');
    _emailCtrl = TextEditingController(text: email);
    _phoneCtrl = TextEditingController(text: profile.phone);
    _verifiedEmail = email.trim().toLowerCase();
    _verifiedPhone = profile.phone.trim();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  bool get _isEmailVerified =>
      _emailCtrl.text.trim().isNotEmpty &&
      _emailCtrl.text.trim().toLowerCase() == _verifiedEmail;

  bool get _isPhoneVerified =>
      _phoneCtrl.text.trim().isNotEmpty &&
      _phoneCtrl.text.trim() == _verifiedPhone;

  Future<void> _openVerifyModal({required bool isEmail}) async {
    final isKm = ref.read(langProvider) == 'km';
    final target = isEmail ? _emailCtrl.text.trim() : _phoneCtrl.text.trim();
    if (target.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEmail
                ? (isKm
                      ? 'សូមបញ្ចូលអ៊ីមែលជាមុន។'
                      : 'Please enter an email address first.')
                : (isKm
                      ? 'សូមបញ្ចូលលេខទូរស័ព្ទជាមុន។'
                      : 'Please enter a mobile number first.'),
          ),
        ),
      );
      return;
    }

    var codeInput = '';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          20,
          24,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isEmail
                  ? (isKm ? 'ផ្ទៀងផ្ទាត់អ៊ីមែល' : 'Verify Email Address')
                  : (isKm ? 'ផ្ទៀងផ្ទាត់លេខទូរស័ព្ទ' : 'Verify Mobile Number'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              isKm
                  ? 'បញ្ជាក់ការផ្ទៀងផ្ទាត់សម្រាប់ $target'
                  : 'Confirm verification for $target',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 14),
            TextFormField(
              initialValue: codeInput,
              keyboardType: TextInputType.number,
              onChanged: (v) => codeInput = v,
              decoration: InputDecoration(
                labelText: isKm
                    ? 'លេខកូដផ្ទៀងផ្ទាត់ (ឧ. 1234)'
                    : 'Verification Code (e.g. 1234)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _royalBlue,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                final existing = ref.read(customerProfileProvider);
                await ref
                    .read(customerProfileProvider.notifier)
                    .save(
                      existing.copyWith(
                        email: isEmail ? target : existing.email,
                        phone: isEmail ? existing.phone : target,
                      ),
                    );
                if (!mounted) return;
                setState(() {
                  if (isEmail) {
                    _verifiedEmail = target.toLowerCase();
                  } else {
                    _verifiedPhone = target;
                  }
                });
                if (ctx.mounted) {
                  Navigator.of(ctx).pop();
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isEmail
                          ? (isKm ? 'បានផ្ទៀងផ្ទាត់អ៊ីមែល!' : 'Email verified!')
                          : (isKm
                                ? 'បានផ្ទៀងផ្ទាត់លេខទូរស័ព្ទ!'
                                : 'Mobile number verified!'),
                    ),
                  ),
                );
              },
              child: Text(isKm ? 'ផ្ទៀងផ្ទាត់ឥឡូវ' : 'Verify Now'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isKm = ref.watch(langProvider) == 'km';

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isKm ? 'អាសយដ្ឋានអ៊ីមែល' : 'Email Address',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: _surfaceBg,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _isEmailVerified
                    ? VerifiedBadge(isKm: isKm)
                    : SizedBox(
                        height: 48,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: _royalBlue,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => _openVerifyModal(isEmail: true),
                          child: Text(
                            isKm ? 'ផ្ទៀងផ្ទាត់' : 'Verify',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              isKm ? 'លេខទូរស័ព្ទ' : 'Mobile Number',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: '012 345 678',
                        filled: true,
                        fillColor: _surfaceBg,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _isPhoneVerified
                    ? VerifiedBadge(isKm: isKm)
                    : SizedBox(
                        height: 48,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: _royalBlue,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => _openVerifyModal(isEmail: false),
                          child: Text(
                            isKm ? 'ផ្ទៀងផ្ទាត់' : 'Verify',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
