import 'package:material_ui/material_ui.dart';

import 'profile_avatar.dart';

/// កាតបង្ហាញរូបភាពប្រវត្តិរូប និងភាគរយភាពពេញលេញនៃប្រវត្តិរូប។
class ProfilePhotoCard extends StatelessWidget {
  final String avatar;
  final String initials;
  final String displayName;
  final String username;
  final double progress;
  final bool isKm;
  final VoidCallback onChangePhoto;

  const ProfilePhotoCard({
    super.key,
    required this.avatar,
    required this.initials,
    required this.displayName,
    required this.username,
    required this.progress,
    required this.isKm,
    required this.onChangePhoto,
  });

  static const Color _royalBlue = Color(0xFF1D4ED8);
  static const Color _surfaceBg = Color(0xFFF8FAFC);

  @override
  Widget build(BuildContext context) {
    final pct = (progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onChangePhoto,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ProfileAvatar(
                      avatar: avatar,
                      initials: initials,
                      size: 68,
                      borderRadius: 18,
                      backgroundColor: const Color(0xFFEFF6FF),
                      textColor: _royalBlue,
                      fontSize: 28,
                    ),
                    Positioned(
                      right: -4,
                      bottom: -4,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: _royalBlue,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt_outlined,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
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
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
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
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Blue+',
                            style: TextStyle(
                              color: _royalBlue,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isKm
                          ? '@$username · សមាជិកតាំងពី 2024'
                          : '@$username · Member since 2024',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: onChangePhoto,
                      child: Text(
                        isKm
                            ? 'ប្តូររូបភាពប្រវត្តិរូប'
                            : 'Change Profile Photo',
                        style: const TextStyle(
                          color: _royalBlue,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _surfaceBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isKm ? 'ភាពពេញលេញនៃប្រវត្តិរូប' : 'Profile Completion',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$pct%',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: _royalBlue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: Colors.grey.shade200,
                    color: _royalBlue,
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
