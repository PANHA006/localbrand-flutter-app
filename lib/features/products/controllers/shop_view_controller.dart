import 'package:flutter_riverpod/flutter_riverpod.dart';

class ShopGridViewNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;
}

final shopGridViewProvider = NotifierProvider<ShopGridViewNotifier, bool>(
  ShopGridViewNotifier.new,
);
