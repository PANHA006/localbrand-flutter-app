import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'profile_avatar.dart';

/// កាតព័ត៌មានគណនីខាងលើក្នុងទំព័រការកំណត់ (Avatar, ឈ្មោះ, និងស្ថិតិរហ័ស)។
class SettingsProfileCard extends StatelessWidget {
  final String avatar;
  final String initials;
  final String displayName;
  final String displayEmail;
  final bool isLoggedIn;
  final bool isKm;
  final int ordersCount;
  final int vouchersCount;
  final int wishlistCount;

  const SettingsProfileCard({
    super.key,
    required this.avatar,
    required this.initials,
    required this.displayName,
    required this.displayEmail,
    required this.isLoggedIn,
    required this.isKm,
    required this.ordersCount,
    required this.vouchersCount,
    required this.wishlistCount,
  });

  static const Color _blueAccent = Color(0xFF2563EB);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF6D28D9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _blueAccent.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ProfileAvatar(
                    avatar: avatar,
                    initials: initials,
                    size: 56,
                    borderRadius: 16,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    textColor: Colors.white,
                    fontSize: 22,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.45),
                      width: 2,
                    ),
                  ),
                  Positioned(
                    bottom: -3,
                    right: -3,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        size: 13,
                        color: _blueAccent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFACC15),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'Blue+',
                            style: TextStyle(
                              color: Color(0xFF0F172A),
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      displayEmail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: _blueAccent,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  minimumSize: const Size(0, 34),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => isLoggedIn
                    ? context.push('/edit-profile')
                    : context.go('/auth'),
                child: Text(
                  isLoggedIn
                      ? (isKm ? 'កែប្រែ' : 'Edit')
                      : (isKm ? 'ចូលគណនី' : 'Login'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _ProfileStatPill(
                  value: '$ordersCount',
                  label: isKm ? 'ការកុម្ម៉ង់' : 'Orders',
                  onTap: () => context.go('/orders'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ProfileStatPill(
                  value: '$vouchersCount',
                  valueColor: const Color(0xFFFDE047),
                  label: isKm ? 'គូប៉ុង' : 'Vouchers',
                  onTap: () => context.push('/settings/vouchers'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ProfileStatPill(
                  value: '$wishlistCount',
                  label: isKm ? 'បញ្ជីចង់បាន' : 'Wishlist',
                  onTap: () => context.go('/wishlist'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileStatPill extends StatelessWidget {
  final String value;
  final Color? valueColor;
  final String label;
  final VoidCallback onTap;

  const _ProfileStatPill({
    required this.value,
    this.valueColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: valueColor ?? Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
