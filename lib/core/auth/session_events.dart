/// ព្រឹត្តិការណ៍ session សម្រាប់ភ្ជាប់ ApiClient ទៅ auth state
/// ដោយមិនបង្កើត circular import។
class SessionEvents {
  SessionEvents._();

  static final SessionEvents instance = SessionEvents._();

  final List<void Function()> _unauthorizedListeners = [];

  /// ចុះឈ្មោះ listener ពេល server ឆ្លើយតប 401 ជាមួយ token។
  void addUnauthorizedListener(void Function() listener) {
    _unauthorizedListeners.add(listener);
  }

  void removeUnauthorizedListener(void Function() listener) {
    _unauthorizedListeners.remove(listener);
  }

  /// ApiClient ហៅពេល token ត្រូវបានច្រានចោល (401)។
  void notifyUnauthorized() {
    for (final listener in List<void Function()>.from(_unauthorizedListeners)) {
      listener();
    }
  }
}
