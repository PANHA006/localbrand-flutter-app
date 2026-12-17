import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/auth_service.dart';
import '../../../core/auth/user_scope.dart';
import '../data/payment_method_models.dart';

final paymentMethodsProvider =
    NotifierProvider<PaymentMethodsNotifier, PaymentMethodsState>(
      PaymentMethodsNotifier.new,
    );

class PaymentMethodsNotifier extends Notifier<PaymentMethodsState> {
  static const _legacyCardsKey = 'saved_cards_v1';
  static const _legacyAccountsKey = 'linked_accounts_v1';
  static const _cardsKeyPrefix = 'saved_cards_v1_';
  static const _accountsKeyPrefix = 'linked_accounts_v1_';

  String _activeScope = 'guest';
  Future<void>? _pendingLoad;

  @override
  PaymentMethodsState build() {
    ref.keepAlive();
    final user = ref.watch(authStateProvider);
    final scope = resolveUserScope(user);
    _activeScope = scope;
    _pendingLoad = _load(scope, user);
    return const PaymentMethodsState();
  }

  Future<void> _load(String scope, BackendUser? user) async {
    final prefs = await SharedPreferences.getInstance();
    if (_activeScope != scope) return;

    final cardsRaw = await ScopedPersistence.readWithFallback(
      prefs: prefs,
      prefix: _cardsKeyPrefix,
      primaryScope: scope,
      legacyKey: _legacyCardsKey,
      user: user,
    );
    final accountsRaw = await ScopedPersistence.readWithFallback(
      prefs: prefs,
      prefix: _accountsKeyPrefix,
      primaryScope: scope,
      legacyKey: _legacyAccountsKey,
      user: user,
    );
    if (_activeScope != scope) return;

    var cards = <SavedCard>[];
    if (cardsRaw != null && cardsRaw.isNotEmpty) {
      try {
        cards = (jsonDecode(cardsRaw) as List)
            .whereType<Map>()
            .map((e) => SavedCard.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      } catch (_) {}
    }

    var abaLinked = false;
    var acledaLinked = false;
    if (accountsRaw != null && accountsRaw.isNotEmpty) {
      try {
        final map = jsonDecode(accountsRaw) as Map<String, dynamic>;
        abaLinked = map['abaLinked'] == true;
        acledaLinked = map['acledaLinked'] == true;
      } catch (_) {}
    }

    state = PaymentMethodsState(
      cards: cards,
      abaLinked: abaLinked,
      acledaLinked: acledaLinked,
    );
  }

  Future<void> _persistCards() async {
    final prefs = await SharedPreferences.getInstance();
    await ScopedPersistence.writeWithBackup(
      prefs: prefs,
      prefix: _cardsKeyPrefix,
      primaryScope: _activeScope,
      value: jsonEncode(state.cards.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _persistAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    await ScopedPersistence.writeWithBackup(
      prefs: prefs,
      prefix: _accountsKeyPrefix,
      primaryScope: _activeScope,
      value: jsonEncode({
        'abaLinked': state.abaLinked,
        'acledaLinked': state.acledaLinked,
      }),
    );
  }

  Future<void> saveCard(SavedCard card) async {
    await _pendingLoad;
    final exists = state.cards.any((e) => e.id == card.id);
    var updated = exists
        ? state.cards.map((e) => e.id == card.id ? card : e).toList()
        : [...state.cards, card];

    if (card.isDefault || updated.length == 1) {
      updated = updated
          .map((e) => e.copyWith(isDefault: e.id == card.id))
          .toList();
    }
    state = state.copyWith(cards: updated);
    await _persistCards();
  }

  Future<void> setDefaultCard(String id) async {
    await _pendingLoad;
    final updated = state.cards
        .map((e) => e.copyWith(isDefault: e.id == id))
        .toList();
    state = state.copyWith(cards: updated);
    await _persistCards();
  }

  Future<void> deleteCard(String id) async {
    await _pendingLoad;
    var updated = state.cards.where((e) => e.id != id).toList();
    if (updated.isNotEmpty && !updated.any((e) => e.isDefault)) {
      updated = [updated.first.copyWith(isDefault: true), ...updated.skip(1)];
    }
    state = state.copyWith(cards: updated);
    await _persistCards();
  }

  Future<void> toggleAbaLinked() async {
    await _pendingLoad;
    state = state.copyWith(abaLinked: !state.abaLinked);
    await _persistAccounts();
  }

  Future<void> toggleAcledaLinked() async {
    await _pendingLoad;
    state = state.copyWith(acledaLinked: !state.acledaLinked);
    await _persistAccounts();
  }
}
