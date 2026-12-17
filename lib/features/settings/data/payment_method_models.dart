import 'package:material_ui/material_ui.dart';

enum CardNetwork {
  visa('VISA'),
  mastercard('Mastercard'),
  unionPay('UnionPay');

  final String label;
  const CardNetwork(this.label);

  static CardNetwork fromString(String value) {
    return CardNetwork.values.firstWhere(
      (e) => e.label.toLowerCase() == value.trim().toLowerCase(),
      orElse: () => CardNetwork.visa,
    );
  }

  /// Auto-detect card network from leading digits.
  static CardNetwork detectFromDigits(String digits) {
    if (digits.startsWith('62')) return CardNetwork.unionPay;
    if (digits.startsWith('5') || digits.startsWith('2')) {
      return CardNetwork.mastercard;
    }
    return CardNetwork.visa;
  }
}

const kIssuingBanks = ['ABA Bank', 'ACLEDA Bank', 'Wing Bank', 'Canadia Bank'];

const kCardGradients = <List<Color>>[
  [Color(0xFF1D4ED8), Color(0xFF3B82F6)], // Royal Blue
  [Color(0xFF0EA5E9), Color(0xFF38BDF8)], // Sky Blue
  [Color(0xFF0F172A), Color(0xFF334155)], // Midnight Slate
  [Color(0xFF334155), Color(0xFF64748B)], // Steel Blue
];

/// PCI-DSS safe card record: stores only `last4` and metadata, never CVV or full PAN.
class SavedCard {
  final String id;
  final CardNetwork network;
  final String bankName;
  final String last4;
  final String holderName;
  final String expiry;
  final String nickname;
  final int styleIndex;
  final bool isDefault;

  const SavedCard({
    required this.id,
    required this.network,
    required this.bankName,
    required this.last4,
    required this.holderName,
    required this.expiry,
    this.nickname = '',
    this.styleIndex = 0,
    this.isDefault = false,
  });

  SavedCard copyWith({
    CardNetwork? network,
    String? bankName,
    String? last4,
    String? holderName,
    String? expiry,
    String? nickname,
    int? styleIndex,
    bool? isDefault,
  }) => SavedCard(
    id: id,
    network: network ?? this.network,
    bankName: bankName ?? this.bankName,
    last4: last4 ?? this.last4,
    holderName: holderName ?? this.holderName,
    expiry: expiry ?? this.expiry,
    nickname: nickname ?? this.nickname,
    styleIndex: styleIndex ?? this.styleIndex,
    isDefault: isDefault ?? this.isDefault,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'network': network.label,
    'bankName': bankName,
    'last4': last4,
    'holderName': holderName,
    'expiry': expiry,
    'nickname': nickname,
    'styleIndex': styleIndex,
    'isDefault': isDefault,
  };

  factory SavedCard.fromJson(Map<String, dynamic> json) => SavedCard(
    id: (json['id'] ?? '').toString(),
    network: CardNetwork.fromString((json['network'] ?? 'VISA').toString()),
    bankName: (json['bankName'] ?? 'ABA Bank').toString(),
    last4: (json['last4'] ?? '0000').toString(),
    holderName: (json['holderName'] ?? '').toString(),
    expiry: (json['expiry'] ?? '09/28').toString(),
    nickname: (json['nickname'] ?? '').toString(),
    styleIndex: (json['styleIndex'] as num?)?.toInt() ?? 0,
    isDefault: json['isDefault'] == true,
  );
}

class PaymentMethodsState {
  final List<SavedCard> cards;
  final bool abaLinked;
  final bool acledaLinked;

  const PaymentMethodsState({
    this.cards = const [],
    this.abaLinked = false,
    this.acledaLinked = false,
  });

  SavedCard? get defaultCard {
    if (cards.isEmpty) return null;
    for (final card in cards) {
      if (card.isDefault) return card;
    }
    return cards.first;
  }

  PaymentMethodsState copyWith({
    List<SavedCard>? cards,
    bool? abaLinked,
    bool? acledaLinked,
  }) => PaymentMethodsState(
    cards: cards ?? this.cards,
    abaLinked: abaLinked ?? this.abaLinked,
    acledaLinked: acledaLinked ?? this.acledaLinked,
  );
}
