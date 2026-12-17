enum TwoFactorMethod { smsTelegram, authenticator }

enum SessionDeviceType { mobile, desktop }

class ActiveSession {
  final String id;
  final String deviceName;
  final String location;
  final String lastActiveLabel;
  final bool isCurrent;
  final SessionDeviceType deviceType;

  const ActiveSession({
    required this.id,
    required this.deviceName,
    required this.location,
    required this.lastActiveLabel,
    this.isCurrent = false,
    this.deviceType = SessionDeviceType.mobile,
  });

  factory ActiveSession.fromJson(Map<String, dynamic> json) {
    return ActiveSession(
      id: (json['id'] ?? '').toString(),
      deviceName: (json['deviceName'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      lastActiveLabel: (json['lastActiveLabel'] ?? '').toString(),
      isCurrent: json['isCurrent'] == true,
      deviceType: (json['deviceType'] ?? '') == 'desktop'
          ? SessionDeviceType.desktop
          : SessionDeviceType.mobile,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'deviceName': deviceName,
    'location': location,
    'lastActiveLabel': lastActiveLabel,
    'isCurrent': isCurrent,
    'deviceType': deviceType.name,
  };
}

class SecurityState {
  final bool twoFactorEnabled;
  final TwoFactorMethod twoFactorMethod;
  final String otpPhone;
  final List<String> recoveryCodes;
  final bool faceIdEnabled;
  final bool checkoutVerificationEnabled;
  final int lastPasswordUpdatedDays;
  final List<ActiveSession> sessions;

  const SecurityState({
    this.twoFactorEnabled = true,
    this.twoFactorMethod = TwoFactorMethod.smsTelegram,
    this.otpPhone = '+855 96 985 9006',
    this.recoveryCodes = defaultRecoveryCodes,
    this.faceIdEnabled = true,
    this.checkoutVerificationEnabled = true,
    this.lastPasswordUpdatedDays = 30,
    this.sessions = defaultSessions,
  });

  static const List<String> defaultRecoveryCodes = [
    'BC94-8210',
    'BC37-4491',
    'BC61-0934',
    'BC15-7728',
    'BC82-5106',
    'BC49-6382',
  ];

  static const List<ActiveSession> defaultSessions = [
    ActiveSession(
      id: 'sess-current',
      deviceName: 'iPhone 15 Pro Max',
      location: 'Phnom Penh, Cambodia',
      lastActiveLabel: 'ឧបករណ៍បច្ចុប្បន្ន (This Device)',
      isCurrent: true,
      deviceType: SessionDeviceType.mobile,
    ),
    ActiveSession(
      id: 'sess-mac',
      deviceName: 'MacBook Air M3 • Chrome',
      location: 'Phnom Penh, Cambodia',
      lastActiveLabel: 'សកម្ម ២ ម៉ោងមុន',
      isCurrent: false,
      deviceType: SessionDeviceType.desktop,
    ),
    ActiveSession(
      id: 'sess-samsung',
      deviceName: 'Samsung Galaxy S24',
      location: 'Siem Reap, Cambodia',
      lastActiveLabel: 'សកម្ម ៣ ថ្ងៃមុន',
      isCurrent: false,
      deviceType: SessionDeviceType.mobile,
    ),
  ];

  int get securityScore {
    var score = 45;
    if (twoFactorEnabled) score += 25;
    if (faceIdEnabled) score += 15;
    if (checkoutVerificationEnabled) score += 10;
    return score.clamp(0, 100);
  }

  SecurityState copyWith({
    bool? twoFactorEnabled,
    TwoFactorMethod? twoFactorMethod,
    String? otpPhone,
    List<String>? recoveryCodes,
    bool? faceIdEnabled,
    bool? checkoutVerificationEnabled,
    int? lastPasswordUpdatedDays,
    List<ActiveSession>? sessions,
  }) {
    return SecurityState(
      twoFactorEnabled: twoFactorEnabled ?? this.twoFactorEnabled,
      twoFactorMethod: twoFactorMethod ?? this.twoFactorMethod,
      otpPhone: otpPhone ?? this.otpPhone,
      recoveryCodes: recoveryCodes ?? this.recoveryCodes,
      faceIdEnabled: faceIdEnabled ?? this.faceIdEnabled,
      checkoutVerificationEnabled:
          checkoutVerificationEnabled ?? this.checkoutVerificationEnabled,
      lastPasswordUpdatedDays:
          lastPasswordUpdatedDays ?? this.lastPasswordUpdatedDays,
      sessions: sessions ?? this.sessions,
    );
  }

  factory SecurityState.fromJson(Map<String, dynamic> json) {
    final rawMethod = (json['twoFactorMethod'] ?? 'smsTelegram').toString();
    final method = rawMethod == TwoFactorMethod.authenticator.name
        ? TwoFactorMethod.authenticator
        : TwoFactorMethod.smsTelegram;

    final rawCodes = json['recoveryCodes'];
    final codes = rawCodes is List && rawCodes.isNotEmpty
        ? rawCodes.map((e) => e.toString()).toList()
        : defaultRecoveryCodes;

    final rawSessions = json['sessions'];
    final parsedSessions = rawSessions is List && rawSessions.isNotEmpty
        ? rawSessions
              .whereType<Map>()
              .map((e) => ActiveSession.fromJson(Map<String, dynamic>.from(e)))
              .toList()
        : defaultSessions;

    return SecurityState(
      twoFactorEnabled: json['twoFactorEnabled'] != false,
      twoFactorMethod: method,
      otpPhone: (json['otpPhone'] ?? '+855 96 985 9006').toString(),
      recoveryCodes: codes,
      faceIdEnabled: json['faceIdEnabled'] != false,
      checkoutVerificationEnabled: json['checkoutVerificationEnabled'] != false,
      lastPasswordUpdatedDays:
          (json['lastPasswordUpdatedDays'] as num?)?.toInt() ?? 30,
      sessions: parsedSessions,
    );
  }

  Map<String, dynamic> toJson() => {
    'twoFactorEnabled': twoFactorEnabled,
    'twoFactorMethod': twoFactorMethod.name,
    'otpPhone': otpPhone,
    'recoveryCodes': recoveryCodes,
    'faceIdEnabled': faceIdEnabled,
    'checkoutVerificationEnabled': checkoutVerificationEnabled,
    'lastPasswordUpdatedDays': lastPasswordUpdatedDays,
    'sessions': sessions.map((e) => e.toJson()).toList(),
  };
}
