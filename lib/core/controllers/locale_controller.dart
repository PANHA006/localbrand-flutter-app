import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LangNotifier extends Notifier<String> {
  static const _key = 'localbrand-lang';

  @override
  String build() {
    _load();
    return 'km';
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved == 'km' || saved == 'en') {
      state = saved!;
    }
  }

  Future<void> toggle() async {
    final next = state == 'km' ? 'en' : 'km';
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, next);
  }
}

final langProvider = NotifierProvider<LangNotifier, String>(LangNotifier.new);
