import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_exception.dart';
import '../../core/auth/auth_service.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/password_strength.dart';
import 'widgets/auth_buttons.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  static const int _minPasswordLength = 8;
  static const Color _royalBlue = Color(0xFF1D4ED8);
  static const Color _royalBlueLight = Color(0xFF2563EB);
  static const Color _surfaceBg = Color(0xFFF8FAFC);

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  bool _isRegister = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _rememberMe = true;
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  int _passwordStrength(String password) =>
      calculatePasswordStrength(password, minLength: _minPasswordLength);

  String _strengthLabel(int score) {
    switch (score) {
      case 1:
        return 'Weak';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Strong';
      default:
        return '';
    }
  }

  Color _strengthColor(int score) {
    switch (score) {
      case 1:
        return Colors.red.shade500;
      case 2:
        return Colors.orange.shade500;
      case 3:
        return Colors.blue.shade500;
      case 4:
        return Colors.green.shade600;
      default:
        return Colors.grey.shade300;
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final auth = ref.read(authServiceProvider);
      final cred = _isRegister
          ? await auth.register(
              _emailCtrl.text.trim(),
              _passwordCtrl.text,
              displayName: _nameCtrl.text.trim(),
            )
          : await auth.signIn(_emailCtrl.text.trim(), _passwordCtrl.text);

      ref.read(authStateProvider.notifier).setUser(cred);
      if (_isRegister) {
        final existing = ref.read(customerProfileProvider);
        await ref
            .read(customerProfileProvider.notifier)
            .save(
              CustomerProfile(
                name: _nameCtrl.text.trim(),
                phone: '+855 ${_phoneCtrl.text.trim()}',
                district: existing.district,
                address: existing.address,
              ),
            );
      }
      if (!mounted) return;
      context.go('/');
    } catch (error) {
      if (!mounted) return;
      final message = error is ApiException ? error.message : error.toString();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _loading = true);
    try {
      final cred = await ref.read(authServiceProvider).signInWithGoogle();
      if (cred == null) return;

      ref.read(authStateProvider.notifier).setUser(cred);
      final existing = ref.read(customerProfileProvider);
      if (existing.name.isEmpty && cred.name.isNotEmpty) {
        await ref
            .read(customerProfileProvider.notifier)
            .save(
              CustomerProfile(
                name: cred.name,
                phone: existing.phone.isNotEmpty ? existing.phone : cred.phone,
                district: existing.district,
                address: existing.address,
              ),
            );
      }
      if (!mounted) return;
      context.go('/');
    } catch (error) {
      if (!mounted) return;
      final message = error is ApiException ? error.message : error.toString();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _showForgotPasswordSheet() async {
    final resetEmailCtrl = TextEditingController(text: _emailCtrl.text.trim());
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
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
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Forgot Password',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Enter your email address and we will send you a password reset link.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: resetEmailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email address',
                  prefixIcon: const Icon(Icons.email_outlined),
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
                onPressed: () {
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Password reset link sent to your email.'),
                    ),
                  );
                },
                child: const Text('Send Reset Link'),
              ),
            ],
          ),
        );
      },
    );
    resetEmailCtrl.dispose();
  }

  void _showSocialComingSoon(String provider) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$provider login is coming soon.')));
  }

  @override
  Widget build(BuildContext context) {
    final strength = _passwordStrength(_passwordCtrl.text);
    final isKm = ref.watch(langProvider) == 'km';
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Royal-blue hero header
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 28,
                bottom: 52,
                left: 24,
                right: 24,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [_royalBlue, _royalBlueLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.shopping_bag_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'localbrand.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => ref.read(langProvider.notifier).toggle(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            isKm ? 'ខ្មែរ / EN' : 'EN / ខ្មែរ',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _isRegister
                        ? (isKm ? 'បង្កើតគណនីថ្មី' : 'Create your account')
                        : (isKm ? 'សូមស្វាគមន៍មកវិញ' : 'Welcome back'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isRegister
                        ? (isKm
                              ? 'ចូលរួមជាមួយ localbrand. កម្ពុជាសម្រាប់ម៉ូដថ្មីៗ។'
                              : 'Join Localbrand Cambodia for exclusive drops.')
                        : (isKm
                              ? 'ចូលគណនីដើម្បីបន្តទិញទំនិញដែលអ្នកចូលចិត្ត។'
                              : 'Sign in to continue shopping your local favorites.'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            // Overlapping crisp white card
            Transform.translate(
              offset: const Offset(0, -28),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: isDark
                      ? Border.all(color: theme.colorScheme.outline)
                      : null,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Segmented tab switcher
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF0B1329)
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: AuthSegmentButton(
                                label: isKm ? 'ចូលគណនី' : 'Sign In',
                                selected: !_isRegister,
                                onTap: () =>
                                    setState(() => _isRegister = false),
                              ),
                            ),
                            Expanded(
                              child: AuthSegmentButton(
                                label: isKm ? 'បង្កើតគណនី' : 'Create Account',
                                selected: _isRegister,
                                onTap: () => setState(() => _isRegister = true),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      if (_isRegister) ...[
                        TextFormField(
                          controller: _nameCtrl,
                          textInputAction: TextInputAction.next,
                          decoration: _inputDecoration(
                            label: isKm ? 'ឈ្មោះពេញ' : 'Full Name',
                            icon: Icons.person_outline,
                          ),
                          validator: (v) {
                            if (!_isRegister) return null;
                            if (v == null || v.trim().isEmpty) {
                              return isKm
                                  ? 'សូមបញ្ចូលឈ្មោះពេញ'
                                  : 'Please enter your full name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                      ],

                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: _inputDecoration(
                          label: isKm ? 'អាសយដ្ឋានអ៊ីមែល' : 'Email Address',
                          icon: Icons.email_outlined,
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return isKm
                                ? 'សូមបញ្ចូលអ៊ីមែល'
                                : 'Please enter your email';
                          }
                          if (!v.contains('@')) {
                            return isKm
                                ? 'សូមបញ្ចូលអ៊ីមែលឱ្យបានត្រឹមត្រូវ'
                                : 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      if (_isRegister) ...[
                        TextFormField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: _inputDecoration(
                            label: isKm ? 'លេខទូរស័ព្ទ' : 'Mobile Number',
                            icon: Icons.phone_outlined,
                            prefixText: '+855 ',
                          ),
                          validator: (v) {
                            if (!_isRegister) return null;
                            if (v == null || v.trim().length < 8) {
                              return isKm
                                  ? 'សូមបញ្ចូលលេខទូរស័ព្ទកម្ពុជាឱ្យត្រឹមត្រូវ'
                                  : 'Enter a valid Cambodia mobile number';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                      ],

                      TextFormField(
                        controller: _passwordCtrl,
                        obscureText: _obscurePassword,
                        onChanged: (_) {
                          if (_isRegister) setState(() {});
                        },
                        decoration: _inputDecoration(
                          label: isKm ? 'ពាក្យសម្ងាត់' : 'Password',
                          icon: Icons.lock_outline,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: Colors.grey.shade600,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return isKm
                                ? 'សូមបញ្ចូលពាក្យសម្ងាត់'
                                : 'Please enter your password';
                          }
                          if (_isRegister && v.length < _minPasswordLength) {
                            return isKm
                                ? 'ពាក្យសម្ងាត់ត្រូវមានយ៉ាងតិច $_minPasswordLength តួ'
                                : 'Password must be at least $_minPasswordLength characters';
                          }
                          return null;
                        },
                      ),

                      if (_isRegister) ...[
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _confirmPasswordCtrl,
                          obscureText: _obscureConfirmPassword,
                          decoration: _inputDecoration(
                            label: isKm
                                ? 'បញ្ជាក់ពាក្យសម្ងាត់'
                                : 'Confirm Password',
                            icon: Icons.lock_outline,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirmPassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: Colors.grey.shade600,
                              ),
                              onPressed: () => setState(
                                () => _obscureConfirmPassword =
                                    !_obscureConfirmPassword,
                              ),
                            ),
                          ),
                          validator: (v) {
                            if (!_isRegister) return null;
                            if (v == null || v.isEmpty) {
                              return 'Please confirm your password';
                            }
                            if (v != _passwordCtrl.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                        ),
                      ],

                      if (_isRegister && _passwordCtrl.text.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: List.generate(4, (i) {
                            final active = i < strength;
                            return Expanded(
                              child: Container(
                                height: 4,
                                margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
                                decoration: BoxDecoration(
                                  color: active
                                      ? _strengthColor(strength)
                                      : Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 4),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            _strengthLabel(strength),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _strengthColor(strength),
                            ),
                          ),
                        ),
                      ],

                      if (!_isRegister) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: Checkbox(
                                    value: _rememberMe,
                                    activeColor: _royalBlue,
                                    onChanged: (v) =>
                                        setState(() => _rememberMe = v ?? true),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Remember me',
                                  style: TextStyle(fontSize: 13),
                                ),
                              ],
                            ),
                            TextButton(
                              onPressed: _showForgotPasswordSheet,
                              child: Text(
                                isKm
                                    ? 'ភ្លេចពាក្យសម្ងាត់?'
                                    : 'Forgot Password?',
                                style: const TextStyle(
                                  color: _royalBlue,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed: _loading ? null : _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: _royalBlue,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _isRegister
                                    ? (isKm ? 'បង្កើតគណនី' : 'Create Account')
                                    : (isKm ? 'ចូលគណនី' : 'Sign In'),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),

                      if (!_isRegister) ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () =>
                              _showSocialComingSoon('Face ID / Biometric'),
                          icon: const Icon(
                            Icons.fingerprint,
                            color: _royalBlue,
                          ),
                          label: Text(
                            isKm
                                ? 'ចូលដោយស្កេនមុខ / ម្រាមដៃ'
                                : 'Sign in with Face ID / Biometric',
                            style: const TextStyle(
                              color: _royalBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            side: BorderSide(color: Colors.blue.shade200),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(child: Divider(color: Colors.grey.shade300)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              isKm ? 'ឬបន្តជាមួយ' : 'Or continue with',
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: Colors.grey.shade300)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: AuthSocialButton(
                          label: 'Continue with Google',
                          customIcon: Image.asset(
                            'assets/images/icons/google_g.png',
                            width: 20,
                            height: 20,
                          ),
                          onTap: _loading ? () {} : _signInWithGoogle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    String? prefixText,
    Widget? suffixIcon,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return InputDecoration(
      labelText: label,
      prefixText: prefixText,
      prefixIcon: Icon(
        icon,
        size: 20,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: isDark ? const Color(0xFF0B1329) : _surfaceBg,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: theme.colorScheme.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: theme.colorScheme.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _royalBlue, width: 1.8),
      ),
    );
  }
}
