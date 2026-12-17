import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WishlistNotifier extends Notifier<Set<int>> {
  static const _key = 'localbrand-wishlist';

  @override
  Set<int> build() {
    _load();
    return {};
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key);
    if (raw != null) {
      state = raw.map(int.tryParse).whereType<int>().toSet();
    }
  }

  Future<void> toggle(int productId) async {
    final next = Set<int>.from(state);
    if (next.contains(productId)) {
      next.remove(productId);
    } else {
      next.add(productId);
    }
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, next.map((e) => e.toString()).toList());
  }

  Future<void> clear() async {
    state = {};
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

final wishlistProvider = NotifierProvider<WishlistNotifier, Set<int>>(
  WishlistNotifier.new,
);

class WishlistGridViewNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;
}

final wishlistGridViewProvider =
    NotifierProvider<WishlistGridViewNotifier, bool>(
      WishlistGridViewNotifier.new,
    );
