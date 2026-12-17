enum NotificationCategory { orders, promos, wishlist, security, rewards }

enum NotificationPeriod { today, earlier }

class AppNotificationModel {
  final String id;
  final NotificationCategory category;
  final NotificationPeriod period;
  final String badgeKm;
  final String badgeEn;
  final String titleKm;
  final String titleEn;
  final String bodyKm;
  final String bodyEn;
  final String timeLabelKm;
  final String timeLabelEn;
  final String ctaLabelKm;
  final String ctaLabelEn;
  final String? routeTarget;
  final String? copyCode;
  final String? thumbnailUrl;
  final int colorHex;
  final bool isRead;
  final String? createdAtIso;

  const AppNotificationModel({
    required this.id,
    required this.category,
    required this.period,
    required this.badgeKm,
    required this.badgeEn,
    required this.titleKm,
    required this.titleEn,
    required this.bodyKm,
    required this.bodyEn,
    required this.timeLabelKm,
    required this.timeLabelEn,
    required this.ctaLabelKm,
    required this.ctaLabelEn,
    this.routeTarget,
    this.copyCode,
    this.thumbnailUrl,
    required this.colorHex,
    this.isRead = false,
    this.createdAtIso,
  });

  AppNotificationModel copyWith({bool? isRead}) => AppNotificationModel(
    id: id,
    category: category,
    period: period,
    badgeKm: badgeKm,
    badgeEn: badgeEn,
    titleKm: titleKm,
    titleEn: titleEn,
    bodyKm: bodyKm,
    bodyEn: bodyEn,
    timeLabelKm: timeLabelKm,
    timeLabelEn: timeLabelEn,
    ctaLabelKm: ctaLabelKm,
    ctaLabelEn: ctaLabelEn,
    routeTarget: routeTarget,
    copyCode: copyCode,
    thumbnailUrl: thumbnailUrl,
    colorHex: colorHex,
    isRead: isRead ?? this.isRead,
    createdAtIso: createdAtIso,
  );

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    final categoryName = (json['category'] ?? 'orders').toString();
    final periodName = (json['period'] ?? 'today').toString();
    return AppNotificationModel(
      id: (json['id'] ?? '').toString(),
      category: NotificationCategory.values.firstWhere(
        (e) => e.name == categoryName,
        orElse: () => NotificationCategory.orders,
      ),
      period: NotificationPeriod.values.firstWhere(
        (e) => e.name == periodName,
        orElse: () => NotificationPeriod.today,
      ),
      badgeKm: (json['badgeKm'] ?? '').toString(),
      badgeEn: (json['badgeEn'] ?? '').toString(),
      titleKm: (json['titleKm'] ?? '').toString(),
      titleEn: (json['titleEn'] ?? '').toString(),
      bodyKm: (json['bodyKm'] ?? '').toString(),
      bodyEn: (json['bodyEn'] ?? '').toString(),
      timeLabelKm: (json['timeLabelKm'] ?? '').toString(),
      timeLabelEn: (json['timeLabelEn'] ?? '').toString(),
      ctaLabelKm: (json['ctaLabelKm'] ?? '').toString(),
      ctaLabelEn: (json['ctaLabelEn'] ?? '').toString(),
      routeTarget: json['routeTarget'] as String?,
      copyCode: json['copyCode'] as String?,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      colorHex: (json['colorHex'] as num?)?.toInt() ?? 0xFF2563EB,
      isRead: (json['isRead'] as bool?) ?? false,
      createdAtIso: json['createdAtIso'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'category': category.name,
    'period': period.name,
    'badgeKm': badgeKm,
    'badgeEn': badgeEn,
    'titleKm': titleKm,
    'titleEn': titleEn,
    'bodyKm': bodyKm,
    'bodyEn': bodyEn,
    'timeLabelKm': timeLabelKm,
    'timeLabelEn': timeLabelEn,
    'ctaLabelKm': ctaLabelKm,
    'ctaLabelEn': ctaLabelEn,
    'routeTarget': routeTarget,
    'copyCode': copyCode,
    'thumbnailUrl': thumbnailUrl,
    'colorHex': colorHex,
    'isRead': isRead,
    'createdAtIso': createdAtIso,
  };

  static const List<AppNotificationModel> defaultNotifications = [
    AppNotificationModel(
      id: 'notif-order-849201',
      category: NotificationCategory.orders,
      period: NotificationPeriod.today,
      badgeKm: 'ដឹកជញ្ជូន',
      badgeEn: 'Delivery',
      titleKm: 'ការកុម្ម៉ង់ #BC-849201 កំពុងដឹកជញ្ជូន',
      titleEn: 'Order #BC-849201 Out for Delivery',
      bodyKm:
          'អ្នកដឹកជញ្ជូន VET Express នឹងទៅដល់ទីតាំងរបស់អ្នកនៅម៉ោង 4:30 ល្ងាច។',
      bodyEn: 'VET Express courier will arrive at your address around 4:30 PM.',
      timeLabelKm: '១០ នាទីមុន',
      timeLabelEn: '10m ago',
      ctaLabelKm: 'តាមដានការកុម្ម៉ង់ →',
      ctaLabelEn: 'Track Order →',
      routeTarget: '/orders',
      colorHex: 0xFF2563EB,
      isRead: false,
    ),
    AppNotificationModel(
      id: 'notif-promo-local20',
      category: NotificationCategory.promos,
      period: NotificationPeriod.today,
      badgeKm: 'គូប៉ុងថ្មី',
      badgeEn: 'New Voucher',
      titleKm: 'គូប៉ុងពិសេស LOCAL20 បញ្ចុះតម្លៃ 20%!',
      titleEn: 'Special Voucher LOCAL20 — 20% Off!',
      bodyKm: 'ប្រើកូដ LOCAL20 ដើម្បីទទួលបានការបញ្ចុះតម្លៃ 20% លើឈុត Streetwear ថ្មី។',
      bodyEn: 'Use code LOCAL20 for 20% off new Streetwear arrivals.',
      timeLabelKm: '១ ម៉ោងមុន',
      timeLabelEn: '1h ago',
      ctaLabelKm: 'ចម្លងកូដ LOCAL20',
      ctaLabelEn: 'Copy LOCAL20',
      copyCode: 'LOCAL20',
      colorHex: 0xFFD97706,
      isRead: false,
    ),
    AppNotificationModel(
      id: 'notif-wishlist-drop',
      category: NotificationCategory.wishlist,
      period: NotificationPeriod.today,
      badgeKm: 'បញ្ចុះតម្លៃ',
      badgeEn: 'Price Drop',
      titleKm: 'ទំនិញក្នុងបញ្ជីចង់បានចុះថ្លៃហើយ! 🔥',
      titleEn: 'Wishlist Item Price Dropped! 🔥',
      bodyKm: 'Short-Sleeve Faux Leather Shirt បានបញ្ចុះតម្លៃមកត្រឹម \$19.31 (-25%)។',
      bodyEn: 'Short-Sleeve Faux Leather Shirt is now \$19.31 (-25%).',
      timeLabelKm: '៣ ម៉ោងមុន',
      timeLabelEn: '3h ago',
      ctaLabelKm: 'មើលក្នុងបញ្ជីចង់បាន →',
      ctaLabelEn: 'View in Wishlist →',
      routeTarget: '/wishlist',
      colorHex: 0xFFDB2777,
      isRead: false,
    ),
    AppNotificationModel(
      id: 'notif-security-2fa',
      category: NotificationCategory.security,
      period: NotificationPeriod.today,
      badgeKm: 'សុវត្ថិភាព',
      badgeEn: 'Security',
      titleKm: 'ការចូលគណនីថ្មីត្រូវបានផ្ទៀងផ្ទាត់ 2FA',
      titleEn: 'New Sign-in Verified with 2FA',
      bodyKm: 'គណនី localbrand. របស់អ្នកបានចូលប្រើប្រាស់លើ MacBook Air M3 នៅភ្នំពេញ។',
      bodyEn:
          'Your localbrand. account signed in on MacBook Air M3 in Phnom Penh.',
      timeLabelKm: '៥ ម៉ោងមុន',
      timeLabelEn: '5h ago',
      ctaLabelKm: 'ពិនិត្យឧបករណ៍សកម្ម →',
      ctaLabelEn: 'Check Active Devices →',
      routeTarget: '/settings/security',
      colorHex: 0xFF10B981,
      isRead: false,
    ),
    AppNotificationModel(
      id: 'notif-khqr-paid',
      category: NotificationCategory.orders,
      period: NotificationPeriod.earlier,
      badgeKm: 'KHQR',
      badgeEn: 'KHQR',
      titleKm: 'ការទូទាត់ប្រាក់តាម KHQR ជោគជ័យ',
      titleEn: 'KHQR Payment Confirmed',
      bodyKm:
          'វិក្កយបត្រ \$45.76 សម្រាប់ការកុម្ម៉ង់ #BC-849154 ត្រូវបានបញ្ជាក់។',
      bodyEn: 'Payment of \$45.76 for order #BC-849154 has been confirmed.',
      timeLabelKm: 'ម្សិលមិញ • 10:50 AM',
      timeLabelEn: 'Yesterday • 10:50 AM',
      ctaLabelKm: 'មើលព័ត៌មានកុម្ម៉ង់ →',
      ctaLabelEn: 'View Order Details →',
      routeTarget: '/orders',
      colorHex: 0xFF2563EB,
      isRead: true,
    ),
    AppNotificationModel(
      id: 'notif-bluepoints-50',
      category: NotificationCategory.rewards,
      period: NotificationPeriod.earlier,
      badgeKm: 'BluePoints',
      badgeEn: 'BluePoints',
      titleKm: 'អ្នកទទួលបាន +50 BluePoints ★',
      titleEn: 'You Earned +50 BluePoints ★',
      bodyKm: 'អរគុណសម្រាប់ការវាយតម្លៃផ្កាយ 5.0 លើការកុម្ម៉ង់ #BC-845322។',
      bodyEn: 'Thanks for rating 5.0 stars on order #BC-845322.',
      timeLabelKm: '២ ថ្ងៃមុន',
      timeLabelEn: '2 days ago',
      ctaLabelKm: 'មើលគូប៉ុងរបស់ខ្ញុំ →',
      ctaLabelEn: 'View My Vouchers →',
      routeTarget: '/settings/vouchers',
      colorHex: 0xFF7C3AED,
      isRead: true,
    ),
  ];
}
